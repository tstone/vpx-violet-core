' Rolls a ball through every lane and over every ramp, and checks that its switch counts exactly once. Weak and plunged balls must not count.
Dim PTs, PTt, PTn, PTb, PTx, PTwant, PTp, PTlog, PTbad, PTseen
PTs = 0 : PTt = 1500 : PTn = 0 : PTx = "" : PTwant = "" : PTp = "" : PTlog = 0 : PTbad = 0 : PTseen = False
Sub PTGo(want, x, y, z, vx, vy)
	PTwant = want
	PTb.X = x : PTb.Y = y : PTb.Z = z : PTb.VelX = vx : PTb.VelY = vy : PTb.VelZ = 0
	PTb.AngMomX = 0 : PTb.AngMomY = 0 : PTb.AngMomZ = 0
End Sub
Sub PTFind      'the loose ball; a drained one has been replaced by a new one
	Set PTb = PTLive : PTs = 1
End Sub
Sub PT
	Dim n, want
	If Not PTReady Then Exit Sub
	PTFind
	If PTs = 0 Then Exit Sub
	If BallAtPlunger Then PTseen = True
	If PTn > 0 And GameTime > PTlog Then PTlog = GameTime + 100 : PTp = PTp & " " & Round(PTb.X) & "," & Round(PTb.Y) & "," & Round(PTb.Z)
	If GateWanted Then GateForget : Debug.Print "PT ball " & PTn & " hit the target of the diverter: its flag stays down here"
	If LastShot <> "" Then PTx = PTx & " " & LastShot : LastShot = ""
	If GameTime < PTt Then Exit Sub
	If PTn > 0 Then
		If Left(PTwant, 1) = "-" Then n = InStr(PTx, Mid(PTwant, 2)) Else n = UBound(Split(PTx, PTwant)) - 1
		If n = 0 Then Debug.Print "PT ok " & PTn & " " & PTwant & ":" & PTx Else Debug.Print "PT FAIL " & PTn & " wanted " & PTwant & " got" & PTx & " path" & PTp
	End If
	If PTn = 0 Then If PTseen Then Debug.Print "PT ok ball seen at the plunger" Else Debug.Print "PT FAIL ball not seen at the plunger at " & Round(PTb.X) & "," & Round(PTb.Y)
	PTn = PTn + 1 : PTx = "" : PTp = "" : PTlog = 0 : PTt = GameTime + 3500 : LastShot = ""
	Select Case PTn
		Case 1 : PTGo "LeftInlane", 130, 1440, 25, 0, 2
		Case 2 : PTGo "LeftInlane", 130, 1400, 90, 0, 6         'off the wireform
		Case 3 : PTGo "LeftInlane", 130, 1400, 90, 0, 14
		Case 4 : PTGo "RightInlane", 742, 1440, 25, 0, 2
		Case 5 : PTGo "LeftOutlane", 30, 1480, 25, 0, 2
		Case 6 : PTGo "LeftOutlane", 54, 1500, 25, 0, 12
		Case 7 : PTGo "RightOutlane", 826, 1480, 25, 0, 2
		Case 8 : PTGo "RightOutlane", 816, 1500, 25, 0, 12
		Case 9 : PTGo "LeftOrbit", 148, 985, 25, -5, -40
		Case 10 : PTGo "UpperLoop", 360, 560, 25, -26, -13
		Case 11 : PTGo "CenterOrbit", 600, 420, 25, -4, -30
		Case 12 : PTGo "LeftRamp", 350, 462, 25, -32, -32
		Case 13 : PTGo "-LeftRamp", 350, 462, 25, -10, -10      'too weak, rolls back
		Case 14 : PTGo "RightLane", 795, 620, 25, 10, -34
		Case 15 : PTGo "RightInlane", 690, 848, 25, 22, 10      'over the clear ramp
		Case 16 : PTGo "RightInlane", 690, 848, 25, 26, 12
		Case 17 : PTGo "-RightLane", 902, 1765, 25, 0, -50      'plunged
		Case 18 : PTGo "-RightLane", 902, 1765, 25, 0, -38
		Case Else : Debug.Print "PT DONE" : PTt = 1E9
	End Select
End Sub
