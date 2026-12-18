
' Fires a spread of shots, some of them hopping, at the two places where a ball once got through the parts and stayed.
' PT FAIL means a ball came to rest inside one of them.
Dim PTs, PTt, PTn, PTb, PTi, PTbad, PTx, PTq, PTz
PTs = 0 : PTt = 1500 : PTn = 0 : PTi = 0 : PTbad = 0 : PTx = "" : PTq = 0 : PTz = 0
Const PTshots = 144
Sub PTAim(x, y, tx, ty, speed, hop)
	Dim d : d = Sqr((tx - x) ^ 2 + (ty - y) ^ 2)
	PTb.X = x : PTb.Y = y : PTb.Z = 25 : PTb.VelX = speed * (tx - x) / d : PTb.VelY = speed * (ty - y) / d : PTb.VelZ = hop
	PTb.AngMomX = 0 : PTb.AngMomY = 0 : PTb.AngMomZ = 0
End Sub
Function PTInside(x, y)
	PTInside = ""
	If x > 28 And x < 115 And y > 1195 And y < 1372 Then PTInside = "lower left band"
	If x > 95 And x < 300 And y > 505 And y < 757 Then PTInside = "hoist island"
	If Sqr((x - LiftKicker.X) ^ 2 + (y - LiftKicker.Y) ^ 2) < 20 Then PTInside = ""	'the lift, where a ball belongs
End Function
Sub PT
	Dim a, b, k, s, h, w
	If GameTime < 1200 Then Exit Sub
	If PTs = 0 Then
		a = GetBalls
		For Each b In a
			If b.ID <> NewtonBall.ID And b.ID <> CaptiveBall.ID Then Set PTb = b : PTs = 1
		Next
		If PTs = 0 Then Set PTb = Kicker001.CreateBall : Kicker001.Kick 0, 0 : PTs = 1
	End If
	If PTn > 0 And PTi = 0 Then
		If PTb.Z > PTz Then PTz = PTb.Z
		If GameTime > PTq Then PTq = GameTime + 40 : PTx = Right(PTx & " (" & Round(PTb.X) & "," & Round(PTb.Y) & "," & Round(PTb.Z) & ")", 420)
		If PTb.Y > 1700 Then PTi = 1 : PTt = GameTime
	End If
	If GameTime < PTt Then Exit Sub
	If PTn > 0 And PTi = 0 Then
		w = PTInside(PTb.X, PTb.Y)
		If w <> "" And Abs(PTb.VelX) + Abs(PTb.VelY) < 3 Then PTbad = PTbad + 1 : Debug.Print "PT FAIL shot " & PTn & " rests in the " & w & " at " & Round(PTb.X) & "," & Round(PTb.Y) & "," & Round(PTb.Z) & " maxZ " & Round(PTz) & " path" & PTx
	End If
	If PTn = PTshots Then Debug.Print "PT stuck " & PTbad & " of " & PTshots & " shots" : Debug.Print "PT DONE" : PTt = 1E9 : PTi = 1 : Exit Sub
	PTn = PTn + 1 : k = PTn - 1 : PTi = 0 : PTx = "" : PTz = 0 : PTt = GameTime + 1300
	s = Array(14, 24, 36, 48)(k Mod 4) : h = Array(0, 10, 14)((k \ 4) Mod 3)
	Select Case k \ 12
		Case 0 : PTAim 131, 1450, 54, 1321, s, h
		Case 1 : PTAim 105, 1470, 60, 1340, s, h
		Case 2 : PTAim 70, 1470, 55, 1340, s, h
		Case 3 : PTAim 190, 1430, 65, 1350, s, h
		Case 4 : PTAim 150, 1420, 105, 1310, s, h
		Case 5 : PTAim 350, 540, 270, 640, s, h
		Case 6 : PTAim 340, 600, 250, 600, s, h
		Case 7 : PTAim 308, 471, 230, 601, s, h
		Case 8 : PTAim 138, 932, 140, 732, s, h
		Case 9 : PTAim 145, 1010, 165, 755, s, h
		Case 10 : PTAim 125, 900, 130, 690, s, h
		Case 11 : PTAim 160, 1000, 120, 700, s, h
	End Select
End Sub
