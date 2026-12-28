' Tilts at different moments after the miner's multiball starts, also while its extra balls are still in the trough. Every time the tilt has to end,
' the next ball has to come, and only one ball may be gone. A tilt with a ball in the plunger lane must not keep the next
' multiball from sending its extra balls.
Dim PTlane, PTs, PTt, i, PTi, PTbad, PTnudges, PTball, PTwait, PTb
PTs = "ball" : PTt = 0 : PTi = 0 : PTbad = 0 : PTnudges = 0 : PTlane = 0
PTwait = Array(100, 1500, 4000, 2200, 4000)      'the first extra ball comes out after about 1.2 seconds, and leaves the plunger lane after 2.5
Sub PTCheck(ok, what)
	If ok Then Debug.Print "PT ok " & what Else PTbad = PTbad + 1 : Debug.Print "PT FAIL " & what
End Sub
Sub PTNudge : RunAutoFireDispatchPinEvent "s_tilt_warning_active", Null : End Sub       'one warning: a nudge with the keys only counts when it is quick
Function PTTrough : PTTrough = swTrough1.BallCntOver + swTrough2.BallCntOver + swTrough3.BallCntOver : End Function
Sub PTDrop(down)        'holds the balls on the playfield above the flippers, or sends them down the middle
	Dim n : n = 0
	For Each PTb In GetBalls
		If PTb.ID <> NewtonBall.ID And PTb.ID <> CaptiveBall.ID And PTb.X < 872 And PTb.Y < 1800 And (PTb.Y > 1000 Or down) Then
			PTb.X = 380 + 70 * n : PTb.Y = 1250 : PTb.Z = 25 : PTb.VelX = 0 : PTb.VelY = 0 : PTb.VelZ = 0 : n = n + 1
			If down Then PTb.X = 437 : PTb.Y = 1780 : PTb.VelY = 15 : Exit Sub
		End If
	Next
End Sub
Sub PT
	If PTs = "end" Then Exit Sub
	If PTs = "ball" Then
		If Not PTReady Or PowerOff Then Exit Sub
		If glf_gameTilted Or Not BallLive Then Exit Sub
		PTball = GetPlayerState(GLF_CURRENT_BALL) : PTnudges = 0 : PTs = "plunge" : PTt = GameTime + 1200
	ElseIf PTs = "plunge" Then              'a real plunge: GLF has to see the ball leave the lane, or it never sends the extra ones
		If GameTime < PTt Then Exit Sub
		If BallAtPlunger Then PTLive.VelY = -60 : PTt = GameTime + 3000 : Exit Sub
		PTs = "nudge" : PTt = GameTime
	ElseIf PTs = "nudge" Then
		PTDrop False
		If GameTime < PTt Then Exit Sub
		If PTnudges < TILT_WARNINGS Then PTnudges = PTnudges + 1 : PTNudge : PTt = GameTime + 700 : Exit Sub
		DispatchPinEvent "vc_miner", Null : PTs = "tilt" : PTt = GameTime + PTwait(PTi)
	ElseIf PTs = "tilt" Then
		If GameTime < PTt Then PTDrop False : Exit Sub
		i = glf_BIP & " in play and " & PTTrough & " in the trough" : PTNudge : PTs = "tilting" : PTt = GameTime + 500
	ElseIf PTs = "tilting" Then             'a nudge takes a moment to count
		If Not glf_gameTilted And GameTime < PTt Then PTDrop False : Exit Sub
		PTCheck glf_gameTilted, "tilted " & PTwait(PTi) & " ms after the start, with " & i
		If PTwait(PTi) > 1400 Then PTCheck PTTrough < tnob - 1, "an extra ball had come out"
		PTs = "wait" : PTt = GameTime : If Not glf_gameTilted Then PTs = "done"
	ElseIf PTs = "wait" Then
		If GameTime > PTt + 1000 And glf_gameTilted Then If GameTime Mod 500 < 20 Then PTDrop True
		If BallAtPlunger And glf_gameTilted Then
			If PTlane = 0 Then PTlane = GameTime + 4000
			If GameTime > PTlane Then Debug.Print "PT note: a ball waits at the plunger during the tilt" : PTLive.VelY = -60 : PTlane = GameTime + 4000
		Else
			PTlane = 0
		End If
		If glf_gameTilted And GameTime < PTt + 25000 Then Exit Sub
		PTCheck Not glf_gameTilted, "the tilt is over after " & (GameTime - PTt) & " ms, in the trough " & PTTrough
		If glf_gameTilted Then PTs = "done" Else PTs = "next" : PTt = GameTime + 5000
	ElseIf PTs = "next" Then
		If GameTime < PTt Then Exit Sub
		PTCheck BallLive And glf_BIP = 1 And PTTrough = tnob - 1 And GetPlayerState(GLF_CURRENT_BALL) = PTball + 1, "the next ball is there: ball " & PTball & ", then " & GetPlayerState(GLF_CURRENT_BALL) & ", in play " & glf_BIP & ", in the trough " & PTTrough
		PTi = PTi + 1 : PTs = "ball" : If PTi > UBound(PTwait) Then PTs = "done"
	End If
	If PTs = "done" Then Debug.Print "PT problems " & PTbad : Debug.Print "PT DONE" : PTs = "end"
End Sub
