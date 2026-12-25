' The ball lock of the center crystal: shots of all speeds that the fork has to catch behind the target; then the crystal's mode with real balls: the
' lock, the next ball, hits on the held ball, a drain that lets it go, the finish with two balls in play, a ball that jumps in with the
' held one, and a tilt.
Dim PTshine : PTshine = False
Dim PTpulse : PTpulse = 0       'which bands of the crystal were bright while the other two were dark
Dim PTs, PTt, PTbad, PTn, PTok, PTa, PTh, PTall, PTfrom, PTball, PTpts, PTdead, PTpark, PTnudge, PTgo : PTgo = -1
PTs = "start" : PTt = 0 : PTbad = 0 : PTn = 0 : PTok = 0 : PTfrom = 0 : PTdead = 150000 : PTpark = 0 : PTnudge = 0
Sub PTCheck(ok, what)
	If ok Then Debug.Print "PT ok " & what Else PTbad = PTbad + 1 : Debug.Print "PT FAIL " & what
End Sub
Sub PTTo(s, ms) : PTs = s : PTt = GameTime + ms : End Sub
Sub PTPut(b, x, y, vx, vy)
	b.X = x : b.Y = y : b.Z = 25 : b.VelX = vx : b.VelY = vy : b.VelZ = 0 : b.AngMomX = 0 : b.AngMomY = 0 : b.AngMomZ = 0
End Sub
Sub PTFind               'PTh: the ball behind the fork, PTa: the one in play, PTall: how many are out
	Dim b : Set PTa = Nothing : Set PTh = Nothing : PTall = 0
	For Each b In GetBalls
		If b.ID <> NewtonBall.ID And b.ID <> CaptiveBall.ID And b.Y < 1800 Then
			PTall = PTall + 1
			If b.Y < 340 And b.Y > 200 And b.X > 350 And b.X < 445 Then
				Set PTh = b
			ElseIf b.X < 872 And b.Y > 340 Then
				Set PTa = b
			End If
		End If
	Next
End Sub
Function PTWhere
	Dim b : PTWhere = ", balls"
	For Each b In GetBalls : PTWhere = PTWhere & " " & Round(b.X) & "," & Round(b.Y) & "," & Round(b.Z) : Next
End Function
Sub PTHold               'balls in play wait in the middle and cannot drain, but not the one that has to (PTgo)
	Dim b, k : k = 0
	For Each b In GetBalls
		If b.ID <> NewtonBall.ID And b.ID <> CaptiveBall.ID And b.ID <> PTgo And b.Y > 420 And b.Y < 1800 And b.X < 872 Then PTPut b, 400 + 90 * k, 1250, 0, 0 : k = k + 1
	Next
End Sub
Sub PTDrain : PTgo = PTa.ID : PTPut PTa, 527, 1780, 0, 8 : PTpark = GameTime : End Sub
Sub PTReadyMode          'the center crystal can start
	SetPlayerState "tier0", 1 : SetPlayerState "tier2", 0 : SetPlayerState "prog2", 0 : SetPlayerState "mode_ready", 1 : ForkHitAt = 0
End Sub
Sub PTKnock : PTgo = -1 : PTPut PTa, 391, 480, 0, -26 : PTpark = GameTime + 900 : End Sub      'a ball from the flippers
Sub PT
	Dim v, i
	If PTs = "done" Then Exit Sub
	If SfxName = "SFX_Crystal1" Then PTshine = True
	If PulseAt >= 0 Then
		If SpireC_B.State > 0.6 And SpireC_T.State < 0.1 Then PTpulse = PTpulse Or 1
		If SpireC_M.State > 0.6 And SpireC_B.State < 0.5 And SpireC_T.State < 0.5 Then PTpulse = PTpulse Or 2
		If SpireC_T.State > 0.6 And SpireC_B.State < 0.1 Then PTpulse = PTpulse Or 4
	End If
	If GameTime > PTdead Then PTCheck False, "stuck at " & PTs & ", in play " & glf_BIP & ", fork " & ForkState & PTWhere : PTs = "end" : PTt = 0
	If PTs <> "tilt" And PTs <> "tilt2" And PTs <> "tilted" And PTs <> "end" Then If Not PTReady Then Exit Sub
	If glf_gameStarted And PTs <> "tilted" Then If BallLive Then SetPlayerState "lamp", 0.8 : SetPlayerState "gems_game", 9 : SetPlayerState "miner_hits", 0 : For i = 0 To 2 : SetPlayerState "cart" & i, 0 : Next
	If PTs = "catch" Then ForkSent = True       'no other ball yet
	PTFind
	If PTpark > 0 And GameTime > PTpark Then PTHold
	If GameTime < PTt Then Exit Sub
	Select Case PTs
		Case "start" : PTTo "plunge", 1200
		Case "plunge" : PTLive.VelY = -60 : PTpark = GameTime + 3500 : PTTo "catch", 4000          'a real plunge: GLF has to see it leave the lane, or it never sends a second ball
		Case "catch"
			If PTn > 0 Then
				If ForkState = 2 And Not (PTh Is Nothing) Then PTok = PTok + 1 Else Debug.Print "PT shot " & PTn & " got away"
				ForkDrop
				If PTh Is Nothing Then Set PTh = PTa
			Else
				Set PTh = PTa
			End If
			If PTn = 25 Then PTCheck PTok >= 24, PTok & " of 25 shots are caught" : ForkWant = False : PTpark = GameTime + 600 : PTTo "plain", 1200 : Exit Sub
			PTpark = 0 : v = Array(14, 25, 38, 46, 54)(PTn Mod 5) : i = (PTn \ 5) - 2
			PTPut PTh, 395 + 5 * i, 470, -0.01 * i * v, -v : ForkWant = True : ForkHitAt = 0 : ForkSent = True : PTn = PTn + 1 : PTTo "catch", 900
		Case "plain"
			PTpts = GetPlayerState("score") : ForkHitAt = 0 : PTKnock : PTTo "back", 1100
		Case "back"
			PTCheck ForkState = 0 And PTh Is Nothing And GetPlayerState("score") = PTpts + PTS_SHOT, "with nothing to start it is a plain target, and the ball comes back: " & (GetPlayerState("score") - PTpts)
			ModesOn = True : ShowMs = 2400 : PTReadyMode : ArrowsShow
			PTCheck ShotScoop.State = 2, "its insert flashes" : PTKnock : PTTo "show", 700 : PTfrom = GameTime
		Case "show"
			PTCheck ModeNow = 2 And ShowAt > 0 And ForkState = 2 And Not (PTh Is Nothing) And ForkWaits, "the shot starts the mode, the fork holds the ball, and the lantern waits"
			PTpark = 0 : PTTo "served", 0
		Case "served"
			If PTa Is Nothing Then Exit Sub
			PTCheck GameTime - PTfrom < 7000 And glf_BIP = 2 And ForkOn, "the next ball is in play after " & (GameTime - PTfrom) & " ms"
			PTpark = GameTime + 1500 : PTTo "first", 3500      'only then: it has to drop out of the helix
		Case "first"
			PTCheck ShowAt = 0 And Progress(2) = 0 And Not ForkWaits And ShotScoop.State = 2, "nothing is counted yet, and the lantern burns again: " & Progress(2) & " " & ForkWaits & " " & ShowAt
			PTCheck Not HoistOpen And Not ModeMayStart And Not LodeMayStart, "nothing else can start"
			PTpts = GetPlayerState("score") : PTKnock : PTTo "second", 1500
		Case "second"
			PTCheck Progress(2) = 1 And ForkState = 2 And GetPlayerState("score") >= PTpts + PTS_SHOT + PTS_MODE, "the ball in play knocks the held one into the target: one hit"
			PTCheck SpireC_B.State = 1 And SpireC_T.State = 0, "and the crystal fills up"
			PTball = CLng(GetPlayerState("ball")) : PTDrain : PTTo "let go", 200
		Case "let go"
			If ForkState = 2 Then Exit Sub
			PTpark = GameTime : PTTo "single", 1500
		Case "single"
			PTCheck glf_BIP = 1 And PTall = 1 And CLng(GetPlayerState("ball")) = PTball And ModeNow = 2 And Not ForkOn, "a drain lets the held ball go: the same ball and the mode go on: in play " & glf_BIP & ", out " & PTall
			PTKnock : PTTo "direct", 1500
		Case "direct"
			PTCheck Progress(2) = 2 And ForkState = 0 And glf_BIP = 1, "now it hits the target itself, and is not held again: " & Progress(2)
			PTKnock : PTTo "done1", 1500
		Case "done1"
			PTCheck Tier(2) = 1 And ModeNow = -1 And ForkState = 0, "the third hit activates the crystal"
			PTReadyMode : PTKnock : PTTo "again", 3000 : PTpark = GameTime + 900
		Case "again"
			If PTa Is Nothing Or ShowAt > 0 Then Exit Sub
			PTCheck ForkState = 2 And glf_BIP = 2, "a new start holds a ball again" : PTpark = GameTime : PTn = 0 : PTTo "three", 800
		Case "three"
			If PTn = 3 Then
				PTpark = GameTime : PTCheck Tier(2) = 1 And ForkState = 0 And PTall = 2 And glf_BIP = 2 And ForkOn, "three hits on the held ball: done, and both are in play: " & PTall & " " & Tier(2)
				PTTo "one", 1500 : Exit Sub
			End If
			PTn = PTn + 1 : PTKnock : PTTo "three", 1300
		Case "one"
			PTDrain : PTTo "one left", 2000
		Case "one left"
			PTCheck Not ForkOn And glf_BIP = 1 And HoistOpen And CLng(GetPlayerState("ball")) = PTball, "one drains: everything can start again"
			PTpark = GameTime : PTTo "one more", 300
		Case "one more"
			If PTa Is Nothing Then Exit Sub
			PTReadyMode : PTKnock : PTpark = GameTime + 900 : PTTo "jump", 3000
		Case "jump"
			If PTa Is Nothing Or ShowAt > 0 Then Exit Sub
			PTpark = 0 : PTa.X = 391 : PTa.Y = 268 : PTa.Z = 60 : PTa.VelX = 0 : PTa.VelY = 0 : PTTo "jumped", 250
		Case "jumped"
			PTCheck ForkState = 0 And ModeNow = 2, "two balls behind the fork: it lets both go" : PTpark = GameTime : PTTo "both", 1500
		Case "both" : PTCheck PTall = 2, "and both come out: " & PTall : PTDrain : PTTo "last", 2500
		Case "last"
			PTpark = GameTime : If PTa Is Nothing Then Exit Sub
			ModeStop : PTReadyMode : PTKnock : PTpark = GameTime + 900 : PTTo "tilt", 3500
		Case "tilt"
			If Not glf_gameTilted Then
				PTpark = 0 : If GameTime > PTnudge Then PTnudge = GameTime + 700 : Glf_KeyDown LeftTiltKey : Glf_KeyUp LeftTiltKey
				Exit Sub
			End If
			PTball = GameTime : PTTo "tilt2", 200
		Case "tilt2" : PTCheck ForkState = 0 And ModeNow = -1 And Not ForkOn, "a tilt lets the held ball go" : PTTo "tilted", 1000
		Case "tilted"
			If GameTime - PTball > 25000 Then PTCheck False, "the game does not go on after the tilt, in play " & glf_BIP : PTs = "end" : Exit Sub
			If glf_gameTilted Or Not BallAtPlunger Then Exit Sub
			PTCheck glf_BIP = 1 And Not ForkOn And Not ForkWant, "both drain, and the next ball is served" : PTTo "end", 0
		Case "end" : PTCheck PTshine, "and with its sound" : PTCheck PTpulse = 7 And PulseAt < 0, "hits on the target sent the pulse up through the crystal, band by band, and it is over: " & PTpulse : Debug.Print "PT problems " & PTbad : Debug.Print "PT DONE" : PTs = "done"
	End Select
End Sub
