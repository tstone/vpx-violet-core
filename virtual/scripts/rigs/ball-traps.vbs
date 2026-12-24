
' Fires a spread of shots, some of them hopping, at the two places where a ball once got through the parts and stayed,
' and drops some onto the ledge along the left wall, where one got wedged between the wall and the lower band,
' and sends hopping left orbit shots into the bend, where they jumped the guide,
' and sends balls down the wireform behind the crystals, where one stopped at the end instead of rolling over into the clear ramp.
' and drops some behind the clear ramp around the right crystal, where two got stuck on the floor below the end of that wireform.
' PT FAIL means a ball came to rest inside one of them: slow when its time is up, and still in the same spot a second later.
Dim PTs, PTt, PTn, PTb, PTi, PTbad, PTx, PTq, PTz, PTslow, PTwasX, PTwasY : PTslow = False
PTs = 0 : PTt = 1500 : PTn = 0 : PTi = 0 : PTbad = 0 : PTx = "" : PTq = 0 : PTz = 0
Const PTshots = 244
Sub PTAim(x, y, tx, ty, speed, hop)
	Dim d : d = Sqr((tx - x) ^ 2 + (ty - y) ^ 2)
	PTb.X = x : PTb.Y = y : PTb.Z = 25 : PTb.VelX = speed * (tx - x) / d : PTb.VelY = speed * (ty - y) / d : PTb.VelZ = hop
	PTb.AngMomX = 0 : PTb.AngMomY = 0 : PTb.AngMomZ = 0
End Sub
Function PTInside(x, y)
	PTInside = ""
	If x > 28 And x < 115 And y > 1195 And y < 1372 Then PTInside = "lower left band"
	If x > 95 And x < 300 And y > 505 And y < 757 Then PTInside = "hoist island"
	If x < 60 And y > 850 And y < 1740 And PTInside = "" Then PTInside = "left ledge"
	If x < 230 And y > 230 And y < 470 Then PTInside = "left orbit bend"
	If x > 560 And x < 690 And y > 140 And y < 260 Then PTInside = "end of the wireform"
	If Sqr((x - LiftKicker.X) ^ 2 + (y - LiftKicker.Y) ^ 2) < 20 Then PTInside = ""	'the lift, where a ball belongs
End Function
Sub PT
	Dim a, b, k, s, h, w
	If Not PTReady Then Exit Sub
	If PTs = 0 Then
		Set PTb = PTLive : PTs = 1
	End If
	If PTn > 0 And PTi = 0 Then
		If PTb.Z > PTz Then PTz = PTb.Z
		If GameTime > PTq Then PTq = GameTime + 40 : PTx = Right(PTx & " (" & Round(PTb.X) & "," & Round(PTb.Y) & "," & Round(PTb.Z) & ")", 420)
		If PTb.Y > 1700 Then PTi = 1 : PTt = GameTime
	End If
	If GameTime < PTt Then Exit Sub
	If PTn > 0 And PTi = 0 Then
		w = PTInside(PTb.X, PTb.Y)
		If w <> "" And Not PTslow And Abs(PTb.VelX) + Abs(PTb.VelY) < 3 Then PTslow = True : PTwasX = PTb.X : PTwasY = PTb.Y : PTt = GameTime + 1000 : Exit Sub
		If w <> "" And PTslow And Abs(PTb.X - PTwasX) + Abs(PTb.Y - PTwasY) < 6 Then PTbad = PTbad + 1 : Debug.Print "PT FAIL shot " & PTn & " rests in the " & w & " at " & Round(PTb.X) & "," & Round(PTb.Y) & "," & Round(PTb.Z) & " maxZ " & Round(PTz) & " path" & PTx
	End If
	If PTn = PTshots Then Debug.Print "PT stuck " & PTbad & " of " & PTshots & " shots" : Debug.Print "PT DONE" : PTt = 1E9 : PTi = 1 : Exit Sub
	PTn = PTn + 1 : k = PTn - 1 : PTi = 0 : PTx = "" : PTz = 0 : PTslow = False : PTt = GameTime + 1300 - 700 * (k >= 144) - 600 * (k >= 168)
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
		Case 12, 13 : PTb.X = 64 + (k Mod 6) * 12 : PTb.Y = 1030 + (k - 144) * 14 : PTb.Z = 190 : PTb.VelX = -14 : PTb.VelY = 4 : PTb.VelZ = 0
		Case 14, 15, 16 : PTb.X = 62 + (k Mod 3) * 9 : PTb.Y = 640 : PTb.Z = 25 + (k Mod 4) * 4 : PTb.VelX = -2 : PTb.VelY = -Array(30, 42, 55)((k \ 3) Mod 3) : PTb.VelZ = Array(4, 7, 11, 15)((k - 168) \ 9)
		Case 17, 18 : a = Array(1, 4, 7, 10, 14, 18, 24, 30)(k Mod 8) : PTb.X = 440 : PTb.Y = 134 : PTb.Z = 98 : PTb.VelX = a * .87 : PTb.VelY = a * .49 : PTb.VelZ = 0
		Case Else : PTb.X = 640 + (k Mod 8) * 10 : PTb.Y = Array(164, 184, 204)((k - 228) \ 8 Mod 3) : PTb.Z = 165 : PTb.VelX = 0 : PTb.VelY = 0 : PTb.VelZ = 0
	End Select
End Sub
