' Throws hopping balls at both slanted edges of the apron and straight over the drain. PT FAIL means a ball got onto the apron or into it,
' or did not roll down to the drain.
Dim PTs, PTt, PTn, PTb, PTi, PTbad, PTz, PThigh
PTs = 0 : PTt = 0 : PTn = 0 : PTi = 1 : PTbad = 0 : PTz = 0 : PThigh = 0
Const PTshots = 48
Function PTOver(x, y)           'how far a point is past the edge of the apron
	If x < 309 Then
		PTOver = (y - 1739) * 0.8017 - (x - 22) * 0.5978
	ElseIf x > 598 Then
		PTOver = (y - 1931) * 0.8086 + (x - 598) * 0.5884
	Else
		PTOver = y - 2004
	End If
End Function
Sub PTFail(why)
	PTbad = PTbad + 1 : PTi = 1 : PTt = GameTime
	Debug.Print "PT FAIL shot " & PTn & " " & why & " at " & Round(PTb.X) & "," & Round(PTb.Y) & "," & Round(PTb.Z) & " speed " & Round(Sqr(PTb.VelX ^ 2 + PTb.VelY ^ 2), 1) & " highest " & Round(PTz)
End Sub
Sub PT
	Dim k, x, y, tx, ty, d, s
	If PTs = 2 Or Not PTReady And PTs = 0 Then Exit Sub
	If PTs = 0 Then Set PTb = PTLive : PTs = 1
	If PTi = 0 Then
		If PTb.Z > PTz Then PTz = PTb.Z
		If PTb.Z > 60 And PTOver(PTb.X, PTb.Y) > 5 Then
			PTFail "is over the apron"
		ElseIf PTb.Y > 1900 And PTb.Z < 45 Then
			PTi = 1 : PTt = GameTime
		ElseIf GameTime > PTt Then
			PTFail "never came down"
		End If
	End If
	If PTi = 0 Or GameTime < PTt Then Exit Sub
	If PTz > PThigh Then PThigh = PTz
	If PTn = PTshots Then Debug.Print "PT problems " & PTbad & ", highest ball " & Round(PThigh) : Debug.Print "PT DONE" : PTs = 2 : Exit Sub
	k = PTn : PTn = PTn + 1 : PTi = 0 : PTz = 0 : PTt = GameTime + 15000
	Select Case k Mod 3
		Case 0 : x = 330 : y = 1450 : tx = 60 + (k \ 12) * 65 : ty = 1739 + (tx - 22) * 0.7456
		Case 1 : x = 540 : y = 1450 : tx = 820 - (k \ 12) * 65 : ty = 1931 - (tx - 598) * 0.7276
		Case 2 : x = 437 : y = 1400 : tx = 350 + (k \ 12) * 60 : ty = 2004
	End Select
	s = Array(12, 20, 30, 42)((k \ 3) Mod 4) : d = Sqr((tx - x) ^ 2 + (ty - y) ^ 2)
	PTb.X = x : PTb.Y = y : PTb.Z = 90 : PTb.VelX = s * (tx - x) / d : PTb.VelY = s * (ty - y) / d : PTb.VelZ = Array(12, 20, 28)((k \ 4) Mod 3)
	PTb.AngMomX = 0 : PTb.AngMomY = 0 : PTb.AngMomZ = 0
End Sub
