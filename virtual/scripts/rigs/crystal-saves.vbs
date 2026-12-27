' The ball save when the center crystal lets go of the only ball. A crystal mode starts with a real shot, and the ball goes straight down the middle afterwards:
' it comes back and the mode goes on, once with this save alone and once while the save of a new ball is on too. Then Resonance: the ball in play drains, and
' so does the held one that is let go. At last a drain after the save is over, which ends the ball.
BallSaveSeconds = 10
Dim PTs, PTt, PTbad, PTdead, PTb, PTball, PTn, PTback, PTpark
PTs = "start" : PTt = 0 : PTbad = 0 : PTdead = 110000 : PTball = 0 : PTback = 0 : PTpark = True
Sub PTCheck(ok, what)
	If ok Then Debug.Print "PT ok " & what Else PTbad = PTbad + 1 : Debug.Print "PT FAIL " & what
End Sub
Sub PTTo(s, ms) : PTs = s : PTt = GameTime + ms : End Sub
Function PTNum(key) : PTNum = CLng(GetPlayerState(key)) : End Function
Sub PTPut(b, x, y, vx, vy)
	b.X = x : b.Y = y : b.Z = 25 : b.VelX = vx : b.VelY = vy : b.VelZ = 0 : b.AngMomX = 0 : b.AngMomY = 0 : b.AngMomZ = 0
End Sub
Function PTFind          'PTb: the ball on the playfield that the crystal does not hold. The number of balls out, with the held one
	Dim b : PTFind = 0 : Set PTb = Nothing
	For Each b In GetBalls
		If b.ID <> NewtonBall.ID And b.ID <> CaptiveBall.ID And b.Y < 1800 And (b.X < 872 Or b.Y < 300) Then
			PTFind = PTFind + 1
			If Not (b.Y < 340 And b.X > 350 And b.X < 445) Then Set PTb = b
		End If
	Next
End Function
Sub PTShoot : ForkHitAt = 0 : PTPut PTb, 391, 480, 0, -26 : End Sub
Sub PTReadyMode : SetPlayerState "tier0", 0 : SetPlayerState "prog0", 0 : SetPlayerState "mode_ready", 1 : ModesOn = True : ShowMs = 700 : End Sub
Function PTSays : PTSays = "on the playfield " & PTn & ", in play " & glf_BIP & ", ball " & PTNum("ball") & ", mode " & ModeNow & ", came back " & PTback & ", count put right " & DrainFixes : End Function
Sub PT
	Dim i
	If PTs = "done" Then Exit Sub
	If PTs <> "over" And Not PTReady Then Exit Sub
	If GameTime > PTdead Then PTCheck False, "stuck at " & PTs & ": " & PTSays : PTs = "end" : PTt = 0
	PTn = PTFind
	If BallLive Then
		SetPlayerState "lamp", 0.8 : SetPlayerState "miner_hits", 0 : SetPlayerState "kick_saves", KICK_SAVES : SetPlayerState "save_striker", -1000
		For i = 0 To 2 : SetPlayerState "cart" & i, 0 : Next
	End If
	If PTpark And Not (PTb Is Nothing) Then If PTb.Y > 1350 And PTb.Y < 1600 Then PTPut PTb, 440, 1120, 0, 0
	If GameTime < PTt Then Exit Sub
	Select Case PTs
		Case "start" : PTTo "plunge", 1200
		Case "plunge" : PTLive.VelY = -60 : PTTo "plunged", 0
		Case "plunged"
			If PTb Is Nothing Then Exit Sub
			If PTb.Y < 1100 Then Exit Sub
			PTball = PTNum("ball") : PTTo "old", 13500           'the save of the new ball is over
		Case "old"
			If PTb Is Nothing Then Exit Sub
			PTCheck ShootAgain.State = 0 And GameTime > SaveUntil + 2000, "no ball save is on"
			PTReadyMode : PTShoot : PTTo "held", 400
		Case "held"
			PTCheck ModeNow = 0 And ForkState = 2 And ShootAgain.State = 0, "a mode starts and the ball is held, still without a ball save: " & ModeNow & " " & ForkState & " " & ShootAgain.State & " " & ModeCalls & " " & ModeReady & " " & NextCrystal & " " & ModeMayStart & " " & glf_BIP : PTpark = False : PTTo "out", 0
		Case "out"
			If ForkState > 0 Then Exit Sub
			PTTo "lit", 200
		Case "lit"
			PTCheck ShootAgain.State = 2 And SaveUntil > GameTime + FORK_SAVE_MS - 400, "the crystal lets it go, and Shoot Again flashes" : PTTo "drain", 1800
		Case "drain" : If PTb Is Nothing Then Exit Sub
			PTPut PTb, 437, 1780, 0, 15 : PTpark = True : PTTo "back", 1500
		Case "back"
			If PTb Is Nothing Then Exit Sub
			If PTb.Y > 1300 Then Exit Sub
			PTback = PTback + 1 : PTTo "back2", 3500
		Case "back2"
			PTCheck PTn = 1 And glf_BIP = 1 And PTNum("ball") = PTball And ModeNow = 0 And ModeRunning And ShootAgain.State = 0, "the ball drains and comes back, and the mode goes on: " & PTSays
			If PTback = 2 Then PTTo "res", 100 : Exit Sub
			' and now with the save of a new ball that has 3 seconds left when the ball is let go
			ModeStop : PTReadyMode : PTShoot : PTTo "both", 400
		Case "both"
			If ForkState <> 2 Then Exit Sub
			PTpark = False : DispatchPinEvent "vc_served", Null : SaveUntil = GameTime + 3000 : PTTo "both2", 0
		Case "both2"
			If ForkState > 0 Then Exit Sub
			PTTo "drain", 1200
		Case "res"
			ModeStop : ModesOn = True : ShowMs = 0 : SetPlayerState "mode_ready", 0 : SetPlayerState "qual", 0 : SetPlayerState "tier0", 1 : SetPlayerState "tier1", 1 : SetPlayerState "res_done", 0 : SetPlayerState "res_hits", RES_HITS
			PTShoot : PTTo "two", 2500
		Case "two"
			If PTb Is Nothing Then Exit Sub
			If PTb.Y < 1100 Then Exit Sub
			PTCheck ResOn And PTn = 2 And glf_BIP = 2, "Resonance with a held ball and one in play: " & PTSays : PTTo "two2", 11500
		Case "two2"
			PTCheck ShootAgain.State = 0, "its ball save is over" : PTPut PTb, 437, 1780, 0, 15 : PTTo "let go", 300
		Case "let go"
			If ForkState > 0 Then Exit Sub
			PTTo "let go2", 400
		Case "let go2"
			PTCheck ShootAgain.State = 2 And Not ResOn, "the ball in play drains, the held one is let go, and saved" : PTTo "gone", 1000
		Case "gone" : If PTb Is Nothing Then Exit Sub
			PTPut PTb, 437, 1780, 0, 15 : PTTo "again", 1500
		Case "again"
			If PTb Is Nothing Then Exit Sub
			If PTb.Y > 1300 Then Exit Sub
			PTTo "again2", 5500
		Case "again2"
			PTCheck PTn = 1 And glf_BIP = 1 And PTNum("ball") = PTball And ShootAgain.State = 0, "it goes down the middle and comes back, once: " & PTSays
			PTPut PTb, 437, 1780, 0, 15 : PTTo "over", 3000
		Case "over"
			If Not BallAtPlunger And PTNum("ball") = PTball Then Exit Sub
			PTCheck PTNum("ball") = PTball + 1 And DrainFixes = 0, "without a ball save the next drain ends the ball: " & PTSays : PTTo "end", 0
		Case "end" : Debug.Print "PT problems " & PTbad : Debug.Print "PT DONE" : PTs = "done"
	End Select
End Sub
