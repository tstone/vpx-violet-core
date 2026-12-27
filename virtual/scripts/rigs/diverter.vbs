' The diverter in the clear ramp: balls of every speed with the flag down, all to the right inlane, and with it up, all out to the left. Then what the target does:
' the flag goes up for GATE_MS, waits for a ball in its way, creaks twice, and goes down when the ball is over. And soft shots at the target.
Dim PTn, PTphase, PTt, PTb, PTbad, PTx, PTlog, PTpath, PTcross, PTleft, PTs
PTn = 0 : PTphase = "balls" : PTt = 0 : PTbad = 0 : PTleft = 0 : PTs = Array(0.4, 1, 2, 3, 5, 9, 14, 19)
Sub PTCheck(ok, what)
	If ok Then Debug.Print "PT ok " & what Else PTbad = PTbad + 1 : Debug.Print "PT FAIL " & what
End Sub
Sub PTTo(s, ms) : PTphase = s : PTt = GameTime + ms : End Sub
Sub PTPut(x, y, z, vx, vy)
	PTb.X = x : PTb.Y = y : PTb.Z = z : PTb.VelX = vx : PTb.VelY = vy : PTb.VelZ = 0 : PTb.AngMomX = 0 : PTb.AngMomY = 0 : PTb.AngMomZ = 0
End Sub
Sub PTHold : If Not PTb Is Nothing Then PTPut 450, 700, 25, 0, 0
End Sub
Sub PT
	If PTphase = "done" Or Not PTReady Then Exit Sub
	SetPlayerState "lamp", 0.7 : AnvilMagnetTimer.Enabled = False
	Set PTb = PTLive : If PTb Is Nothing Then Exit Sub
	If GameTime > 150000 Then PTCheck False, "stuck at " & PTphase : PTphase = "end" : PTt = 0
	If PTphase = "rolls" Then
		If GameTime > PTlog Then PTlog = GameTime + 200 : PTpath = PTpath & " " & Round(PTb.X) & "," & Round(PTb.Y) & "," & Round(PTb.Z)
		If PTb.Z < 32 And PTb.Y > 1150 And PTcross = "" And PTb.X > 600 Then PTcross = "lands " & Round(PTb.X) & "," & Round(PTb.Y)
		If LastShot = "RightInlane" Or PTb.Y > 1640 Or GameTime > PTt Then
			If PTn < 8 Then PTCheck LastShot = "RightInlane", "down, speed " & PTs(PTn) & ": to the right inlane" & PTpath Else PTCheck LastShot <> "RightInlane" And PTb.Y > 1600 And PTb.X < 560, "up, speed " & PTs(PTn - 8) & ": " & PTcross & ", at the flippers x " & Round(PTb.X) & PTpath
			PTn = PTn + 1 : PTHold : PTTo "balls", 200
		End If
		Exit Sub
	End If
	If PTphase <> "balls" And PTphase <> "wait" And PTphase <> "soft2" Then PTHold
	If GameTime < PTt Then Exit Sub
	Select Case PTphase
		Case "balls"
			If PTn = 16 Then GateWanted = False : PTTo "down", 400 : Exit Sub
			If PTn = 8 And GateV <> 1 Then GateEnd = GameTime + 90000 : GateWanted = True : GateTarget.TimerEnabled = True : PTTo "balls", 300 : Exit Sub
			LastShot = "" : PTpath = "" : PTcross = "" : PTlog = 0
			PTPut 819, 1100, 68, 0, PTs(PTn Mod 8) : PTTo "rolls", 6000
		Case "down"
			PTCheck GateV = 0 And Not GateTarget.TimerEnabled And GateDown.Collidable And Not GateUp.Collidable, "down again"
			PTx = GetPlayerState("score") : GateTarget_Hit : PTTo "up", 300
		Case "up"
			PTCheck GateV = 1 And GateUp.Collidable And Not GateDown.Collidable And SfxName = "SFX_Creak1" And GetPlayerState("score") > PTx, "the target swings it up, with a creak: " & SfxName
			PTTo "still", GATE_MS - 600
		Case "still" : PTCheck GateV = 1, "still up just before its time is over" : PTTo "over", 600
		Case "over"
			PTCheck GateV = 0 And SfxName = "SFX_Creak2", "then it swings back, with a deeper creak: " & SfxName
			GateTarget_Hit : GateEnd = GameTime + 500 : PTTo "again", 300
		Case "again" : GateTarget_Hit : PTTo "again2", 600
		Case "again2" : PTCheck GateV = 1 And GateEnd > GameTime + GATE_MS - 1500, "another hit starts the time again" : GateEnd = 0 : PTTo "busy", 300
		Case "busy" : PTPut 819, 1110, 68, 0, 1 : GateTarget_Hit : PTTo "wait", 60
		Case "wait" : PTCheck GateV = 0, "it waits for a ball that is in its way" : PTTo "ballend", 400
		Case "ballend" : PTCheck GateV = 1, "and moves when that one is gone" : GateForget : PTTo "ended", 300
		Case "ended" : PTCheck GateV = 0, "when the ball is over it goes back" : PTn = 0 : PTTo "soft", 0
		Case "soft"                    'soft balls, as they come from the two orbits
			If PTn = 5 Then PTphase = "end" : Exit Sub
			GateEnd = 0 : GateWanted = False : PTx = GetPlayerState("score")
			PTPut 640, 905, 25, Array(3, 5, 9, 14, 20)(PTn), Array(2.4, 4, 7.5, 12, 17)(PTn) : PTTo "soft2", 900
		Case "soft2"
			PTCheck GateWanted, "a ball of speed " & Array(4, 6, 12, 18, 26)(PTn) & " counts on the target" : PTn = PTn + 1 : GateWanted = False : PTHold : PTTo "soft", 300
		Case "end" : Debug.Print "PT problems " & PTbad : Debug.Print "PT DONE" : PTphase = "done"
	End Select
End Sub
