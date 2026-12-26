
' Fires a spread of shots, some of them hopping, at the two places where a ball once got through the parts and stayed,
' and drops some onto the ledge along the left wall, where one got wedged between the wall and the lower band,
' and sends hopping left orbit shots into the bend, where they jumped the guide,
' and sends balls down the wireform behind the crystals, where one stopped at the end instead of rolling over into the clear ramp.
' and drops some behind the clear ramp around the right crystal, where two got stuck on the floor below the end of that wireform.
' and fires at the star post below the Mana Well, and at the gaps above and below it.
' and fires past both sides of the captive ball, which has no posts beside it, and at the posts that guard the outlanes.
' and lobs balls over the hood in the mine's entrance, and drops some right behind it.
' and fires hopping balls at the target of the center crystal, with the pins of its fork down and then up.
' and fires hopping balls over the kicking target and at the end of the guide beside it, and into the lane past the side of the ore cart.
' PT FAIL means a ball came to rest inside one of them: slow when its time is up, and still in the same spot a second later.
Dim PTs, PTt, PTn, PTb, PTi, PTbad, PTx, PTq, PTz, PTslow, PTwasX, PTwasY : PTslow = False
Const PTskip = 0, PTshots = 420                  'to run parts of it at the same time: skip the first shots, and stop after this one
PTs = 0 : PTt = 1500 : PTn = PTskip : PTi = 0 : PTbad = 0 : PTx = "" : PTq = 0 : PTz = 0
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
	If x > 755 And x < 860 And y > 1160 And y < 1245 Then PTInside = "gap at the star post"
	If x > 560 And x < 690 And y > 140 And y < 260 Then PTInside = "end of the wireform"
	If x > 195 And x < 315 And y > 870 And y < 1000 Then PTInside = "sides of the captive ball"
	If (x < 75 Or (x > 800 And x < 862)) And y > 1385 And y < 1450 Then PTInside = "outlane post"
	If x > 230 And x < 345 And y > 700 And y < 785 Then PTInside = "behind the hood of the mine"
	If x > 345 And x < 450 And y > 195 And y < 430 And (y > 335 Or Not Fork1.Collidable) Then PTInside = "lane of the center crystal"      'behind raised pins a ball belongs
	If x > 425 And x < 545 And y > 265 And y < 405 Then PTInside = "sides of the kicking target"
	If x > 730 And x < 800 And y > 420 And y < 600 Then PTInside = "side of the ore cart"
	If LiftState > 0 Then PTInside = ""	'in the mine or the shaft, where a ball belongs
End Function
Sub PT
	Dim a, b, k, s, h, w
	If Not PTReady Then Exit Sub
	If PTs = 0 Then
		Set PTb = PTLive : PTs = 1
	End If
	If PTn > PTskip And PTi = 0 Then
		If PTb.Z > PTz Then PTz = PTb.Z
		If GameTime > PTq Then PTq = GameTime + 40 : PTx = Right(PTx & " (" & Round(PTb.X) & "," & Round(PTb.Y) & "," & Round(PTb.Z) & ")", 420)
		If PTb.Y > 1700 Then PTi = 1 : PTt = GameTime
	End If
	If GameTime < PTt Then Exit Sub
	If PTn > PTskip And PTi = 0 Then
		w = PTInside(PTb.X, PTb.Y)
		If w <> "" And Not PTslow And Abs(PTb.VelX) + Abs(PTb.VelY) < 3 Then PTslow = True : PTwasX = PTb.X : PTwasY = PTb.Y : PTt = GameTime + 1000 : Exit Sub
		If w <> "" And PTslow And Abs(PTb.X - PTwasX) + Abs(PTb.Y - PTwasY) < 6 Then PTbad = PTbad + 1 : Debug.Print "PT FAIL shot " & PTn & " rests in the " & w & " at " & Round(PTb.X) & "," & Round(PTb.Y) & "," & Round(PTb.Z) & " maxZ " & Round(PTz) & " path" & PTx
	End If
	If PTn = PTshots Then Debug.Print "PT stuck " & PTbad & " of " & PTshots - PTskip & " shots" : Debug.Print "PT DONE" : PTt = 1E9 : PTi = 1 : Exit Sub
	PTn = PTn + 1 : k = PTn - 1 : PTi = 0 : PTx = "" : PTz = 0 : PTslow = False : PTt = GameTime + 1300 - 700 * (k >= 144) - 600 * (k >= 168) + 1300 * (k >= 244)
	s = Array(14, 24, 36, 48)(k Mod 4) : h = Array(0, 10, 14)((k \ 4) Mod 3)
	If k = 352 Then Fork1.Collidable = False : Fork2.Collidable = False
	If k = 368 Then Fork1.Collidable = True : Fork2.Collidable = True
	If k >= 408 Then PTAim 700 + 12 * (k Mod 4), 700, 752 + 9 * ((k - 408) \ 4), 545, s, h : Exit Sub
	If k >= 396 Then PTAim 520, 620, 452 + 6 * (k Mod 3), 385, s, h : Exit Sub
	If k >= 384 Then PTAim 495, 600, 440 + 90 * (k Mod 2), 320, Array(20, 30, 40)((k \ 4) Mod 3), Array(14, 18, 22, 26)(k Mod 4) : Exit Sub
	If k >= 352 Then PTAim 372 + 10 * (k Mod 4), 480, 377 + 9 * ((k \ 2) Mod 4), 300, Array(8, 18, 30, 45)((k \ 4) Mod 4), Array(0, 6, 12, 18)(k Mod 4) : Exit Sub
	If k >= 340 Then PTb.X = 262 + (k Mod 4) * 14 : PTb.Y = 770 - ((k - 340) \ 4) * 22 : PTb.Z = 150 : PTb.VelX = 0 : PTb.VelY = 0 : PTb.VelZ = 0 : Exit Sub
	If k >= 328 Then PTAim 330, 930, 270 + (k Mod 4) * 12, 760, 30, Array(12, 16, 20)((k - 328) \ 4) : Exit Sub
	If k >= 304 Then PTAim Array(250, 640)(k Mod 2), Array(1300, 1180, 1390)((k \ 2) Mod 3), Array(39, 839)(k Mod 2) + Array(-8, 0, 10, 20)((k \ 6) Mod 4) * (1 - 2 * (k Mod 2)), 1410, Array(10, 25)((k \ 3) Mod 2), 0 : Exit Sub
	If k >= 280 Then PTAim Array(200, 330, 280)(k Mod 3), 1180, 254 + Array(-48, -30, 30, 48)((k \ 3) Mod 4), 935, Array(20, 40)((k - 280) \ 12), 0 : Exit Sub
	If k >= 244 Then PTAim Array(700, 560, 640, 745)((k \ 3) Mod 4), Array(1240, 1330, 1120, 1190)((k \ 3) Mod 4), 791, Array(1184, 1208, 1231)(k Mod 3), Array(10, 22, 40)((k - 244) \ 12), 0 : Exit Sub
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
