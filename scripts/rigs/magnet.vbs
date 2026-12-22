' Throws a ball from around the Flux Well straight at the gap between the flippers, as a magnet throw might. The first throw is made with
' the magnet idle and must head for the gap (or the test aims wrong). Every other throw is made just as the magnet lets go, and must
' reach a flipper instead: PT FAIL when a ball first comes down to the flippers in the gap between them, or goes into the right outlane.
Dim PTs, PTt, PTn, PTb, PTi, PTbad, PTx, PTpath, PTq
PTs = 0 : PTt = 1500 : PTn = 0 : PTi = 0 : PTbad = 0 : PTx = "" : PTpath = "" : PTq = 0
Const PTshots = 19
Sub PTThrow(x, y, tx, speed)
	Dim d : d = Sqr((tx - x) ^ 2 + (DRAIN_Y - y) ^ 2)
	PTb.X = x : PTb.Y = y : PTb.Z = 25 : PTb.VelX = speed * (tx - x) / d : PTb.VelY = speed * (DRAIN_Y - y) / d : PTb.VelZ = 0
	PTb.AngMomX = 0 : PTb.AngMomY = 0 : PTb.AngMomZ = 0
End Sub
Sub PT
	Dim k, x, y, gap
	If Not PTReady Then Exit Sub
	If PTs = 0 Then Set PTb = PTLive : PTs = 1
	If PTn > 0 And PTi = 0 And GameTime > PTq Then PTq = GameTime + 60 : PTpath = PTpath & " " & Round(PTb.X) & "," & Round(PTb.Y)
	If PTn > 0 And PTi = 0 And (PTb.Y >= 1745 Or (PTb.X > 795 And PTb.Y > 1550)) Then      'it came down to the flippers, or the outlane: where?
		PTi = 1 : gap = (PTb.X > DRAIN_LEFT + 30 And PTb.X < DRAIN_RIGHT - 30) Or PTb.X > 795
		If PTn = 1 Then
			If Not gap Then PTbad = PTbad + 1 : Debug.Print "PT FAIL the throw without the magnet should go through the gap, it crossed at " & Round(PTb.X)
		ElseIf gap Then
			PTbad = PTbad + 1 : Debug.Print "PT FAIL throw " & PTn & " " & PTx & " went down the middle at " & Round(PTb.X) & ", path" & PTpath
		Else
			Debug.Print "PT ok throw " & PTn & " " & PTx & " crossed at " & Round(PTb.X) & ", path" & PTpath
		End If
		PTt = GameTime                     'at once, before it drains
	End If
	If GameTime < PTt Then Exit Sub
	If PTn = PTshots Then Debug.Print "PT problems " & PTbad : Debug.Print "PT DONE" : PTt = 1E9 : PTi = 1 : Exit Sub
	PTn = PTn + 1 : k = PTn - 2 : PTi = 0 : PTt = GameTime + 3000
	x = AnvilMagnet.X + Array(-40, 0, 40)((k + 3) Mod 3) : y = AnvilMagnet.Y + Array(-30, 10, 40)(((k + 3) \ 3) Mod 3)
	PTx = "from " & Round(x) & "," & Round(y) : PTpath = ""
	If PTn = 1 Then
		AnvilMagnetTimer.Enabled = False : PTThrow AnvilMagnet.X, AnvilMagnet.Y, 400, 22
	Else
		MagnetLeft = 0 : MagnetOn = False : MagnetNext = GameTime : MagnetWatch = 0 : AnvilMagnetTimer.Enabled = True       'the magnet just let go
		PTThrow x, y, Array(400, 437, 470)(k Mod 3), Array(14, 22, 32)((k \ 9) Mod 2 + (k Mod 2))
		PTx = PTx & " at " & Array(400, 437, 470)(k Mod 3) & ", speed " & Array(14, 22, 32)((k \ 9) Mod 2 + (k Mod 2))
	End If
End Sub
