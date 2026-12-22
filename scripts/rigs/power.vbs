' The mine goes dark after a drain: the sections go out from the back wall to the flippers while the bonus counts, the last one as it
' has counted, everything stays dark until the next ball, and then comes back. Before that, a mine lamp flickers and comes back.
BallEndShow = True
Dim PTs, PTt, PTb, PTbad, PTdrain, PTdark(5), PTlen, PTi, PTflick
PTflick = False
PTs = 0 : PTt = 0 : PTbad = 0 : PTdrain = 0
For PTi = 0 To 5 : PTdark(PTi) = 0 : Next
Sub PTCheck(ok, what)
	If ok Then Debug.Print "PT ok " & what Else PTbad = PTbad + 1 : Debug.Print "PT FAIL " & what
End Sub
Sub PTStep(n, ms) : PTs = n : PTt = GameTime + ms : End Sub
Sub PTPut(x, y, vx, vy) : Set PTb = PTLive : PTb.X = x : PTb.Y = y : PTb.Z = 25 : PTb.VelX = vx : PTb.VelY = vy : PTb.VelZ = 0 : End Sub
Function PTBandDark(k)          'every light of section k is out
	Dim i : PTBandDark = True
	For i = 0 To PowerCount - 1
		If PowerBand(i) = k Then
			If PowerKind(i) = 1 Then
				If PowerItems(i).BlendDisableLighting > 0 Then PTBandDark = False
			ElseIf PowerItems(i).State <> 0 Then
				PTBandDark = False
			End If
		End If
	Next
End Function
Sub PT
	Dim k, order
	If PTs = 9 Then Exit Sub
	If GameTime > 60000 Then PTCheck False, "stuck at step " & PTs & ", end step " & EndStep & ", drained " & PTdrain : PTs = 8 : PTt = 0
	If PTdrain > 0 And PowerOff Then
		For k = 0 To 5
			If Not PTBandDark(k) Then PTdark(k) = 0 Else If PTdark(k) = 0 Then PTdark(k) = GameTime - PTdrain       'from when it stays dark
		Next
	End If
	If PTs = 1 And SpotFlick >= 0 Then If SpotLights(SpotFlick).State < SpotBase * 0.6 Then PTflick = True
	If PTs = 8 Then Debug.Print "PT problems " & PTbad : Debug.Print "PT DONE" : PTs = 9 : Exit Sub
	If (PTs < 2 Or PTs = 5) And Not PTReady Then Exit Sub
	If GameTime < PTt Then Exit Sub
	Select Case PTs
		Case 0 : PTPut 450, 500, 3, 5 : SpotFlickNext = GameTime + 200 : PTStep 1, 1500
		Case 1
			PTCheck GIWarm.State > 0.3 And GIViolet.State > 0.3 And Not PowerOff, "lit while the ball is in play"
			For PTi = 0 To 8 : If Abs(SpotLights(PTi).State - SpotBase) > 0.02 Then PTflick = False
			Next
			PTCheck PTflick And SpotFlick < 0 And SpotFlickNext > GameTime + 15000, "a mine lamp flickered, came back, and the next waits"
			SetPlayerState "gems_ball", 2 : SetPlayerState "ships_ball", 1
			PTPut 527, 1990, 0, 8 : PTs = 2 : PTt = 0
		Case 2
			If EndStep = 1 And PTdrain = 0 Then PTdrain = GameTime : PTlen = EndLength : Debug.Print "PT drained: the shutdown takes " & PTlen & " ms"
			If PTdrain > 0 And GameTime - PTdrain > 500 And GameTime - PTdrain < 520 Then
				PTCheck PTBandDark(0) = False Or PTdark(0) > 0, "the top goes first"
				PTCheck GIWarm.State > 0, "the lower table is still lit half a second in"
			End If
			If EndStep = 6 And PTt = 0 Then PTt = GameTime + END_LAST + 300 : Exit Sub      'the last lights are a moment late
			If EndStep = 6 Then
				order = True
				For k = 1 To 5 : If PTdark(k) < PTdark(k - 1) Or PTdark(k) = 0 Then order = False
				Next
				Debug.Print "PT sections dark at " & PTdark(0) & " " & PTdark(1) & " " & PTdark(2) & " " & PTdark(3) & " " & PTdark(4) & " " & PTdark(5) & " ms"
				PTCheck order And PTdark(0) > 0, "they go out from the top down"
				PTCheck Abs(PTdark(5) - PTlen) < 150, "the last one just after the bonus has counted (" & PTdark(5) & " of " & PTlen & ")"
				PTStep 3, 0
			End If
		Case 3
			If EndStep = 0 Then PTCheck ShootAgain.State = 0, "Shoot Again stays dark without an extra ball" : PTStep 4, 0
		Case 4
			If Not PowerOff Then Debug.Print "PT the light is back " & (GameTime - PTdrain) & " ms after the drain, " & (GameTime - PTdrain - PTdark(5)) & " ms after the last light went out" : PTStep 5, 600 : Exit Sub
			For k = 0 To 5 : If Not PTBandDark(k) Then PTCheck False, "section " & k & " lit before the next ball"
			Next
		Case 5
			PTCheck Not PowerOff And GIWarm.State > 0.3 And GIViolet.State > 0.3 And Spot1.State > 0.2, "the light is back with the next ball: " & Round(GIWarm.State, 2)
			PTCheck SpireC_T.State > 0.5 And Hoist_Crystal.BlendDisableLighting = CrystalRest(3), "and the spires and crystals"
			PTCheck CaveShaft_Crystal.BlendDisableLighting > 0, "the crystal in the shaft breathes again"
			PTStep 8, 0
	End Select
End Sub
