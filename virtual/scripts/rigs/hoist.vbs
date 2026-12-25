' Shoots at the mine hoist from the right flipper's side: slow to very fast, over the whole width of the lane's entrance and a bit beside it, from three
' directions. It counts how many are caught, and how many go in but come back out. Of every caught ball the coil has to bring it up onto the wireform:
' It also counts the balls that fly so high that they would touch the boards hanging from the shed (HoistShed_Wood), which let a ball through here.
' PT FAIL means it did not get there, or a ball stayed somewhere. Every eighth ball rides all the way down to the left inlane.
Dim PTn, PTt, PTb, PTstate, PTcount(3, 2), PTslowT, PTin, PTkicks, PTrides, PTlong, PTk, PTsumT, PTv, PTu, PTtouch, PTboards(1)
PTn = -1 : PTt = 0 : PTstate = 0 : PTslowT = 0 : PTkicks = 0 : PTrides = 0 : PTsumT = 0 : PTboards(0) = 0 : PTboards(1) = 0
For PTk = 0 To 3 : PTcount(PTk, 0) = 0 : PTcount(PTk, 1) = 0 : PTcount(PTk, 2) = 0 : Next
Const PTshots = 96
Const PTpart = 0                                 '0: all shots. 1, 2, 3 or 4: only that quarter, to run them at the same time
Sub PTNext
	Dim aim, from, x, tx, d, speed
	PTn = PTn + 1
	If PTpart > 0 Then
		If PTn = 0 Then PTn = PTpart - 1 Else PTn = PTn + 3
	End If
	If PTn >= PTshots Then
		For PTk = 0 To 3
			Debug.Print "PT speed " & Array(25, 35, 45, 58)(PTk) & ": caught " & PTcount(PTk, 0) & ", in and out again " & PTcount(PTk, 1) & ", missed the entrance " & PTcount(PTk, 2)
		Next
		Debug.Print "PT kicks for " & PTrides & " trips up: " & PTkicks
		Debug.Print "PT boards of the shed touched: " & PTboards(0) & " by balls that were caught, " & PTboards(1) & " by others"
		Debug.Print "PT DONE" : PTt = 1E9 : Exit Sub
	End If
	PTk = (PTn \ 8) Mod 4 : speed = Array(25, 35, 45, 58)(PTk) : aim = PTn Mod 8 : from = PTn \ 32
	x = 400 + Array(-35, 0, 35)(from) : tx = 292 + aim * 9        'the lane is between about 285 and 350 there
	Set PTb = PTLive
	d = Sqr((tx - x) ^ 2 + 250 ^ 2)
	PTb.X = x : PTb.Y = 1130 : PTb.Z = 25 : PTb.VelX = speed * (tx - x) / d : PTb.VelY = -speed * 250 / d : PTb.VelZ = 0
	PTb.AngMomX = 0 : PTb.AngMomY = 0 : PTb.AngMomZ = 0
	PTstate = 1 : PTin = False : PTtouch = False : PTslowT = GameTime : PTt = GameTime : PTlong = (PTn Mod 8 = 3)
End Sub
Sub PTFail(what)
	Debug.Print "PT FAIL shot " & PTn & " " & what & " at " & Round(PTb.X) & "," & Round(PTb.Y) & "," & Round(PTb.Z)
	PTNext
End Sub
Sub PT
	If PTt = 1E9 Or Not PTReady Then Exit Sub
	If PTn < 0 Then PTNext : Exit Sub
	Set PTb = PTLive
	If Abs(PTb.VelX) + Abs(PTb.VelY) + Abs(PTb.VelZ) > .4 Then PTslowT = GameTime
	If PTstate = 1 Then
		PTv = (PTb.X - 319) * .968 - (PTb.Y - 822) * .25 : PTu = -(PTb.X - 319) * .25 - (PTb.Y - 822) * .968       'across the lane and into it, from the front posts
		If Not PTtouch And PTu > -62 And PTu < -5 And PTv > -49 And PTv < 60 And PTb.Z > 41 Then PTtouch = True
		If PTb.Y < 830 And PTb.X > 240 And PTb.X < 345 Then PTin = True
		If LiftState > 0 Then
			If PTtouch Then PTboards(0) = PTboards(0) + 1
			PTcount(PTk, 0) = PTcount(PTk, 0) + 1 : PTstate = 2 : PTt = GameTime
		ElseIf PTb.Y > 960 And PTb.VelY > 0 Or PTb.X > 480 Or PTb.X < 190 Or PTb.Y < 600 Then
			If PTtouch Then PTboards(1) = PTboards(1) + 1
			If PTin Then PTcount(PTk, 1) = PTcount(PTk, 1) + 1 Else PTcount(PTk, 2) = PTcount(PTk, 2) + 1
			PTNext
		ElseIf GameTime > PTslowT + 1500 Or GameTime > PTt + 7000 Then
			PTFail "stayed"
		End If
	ElseIf PTstate = 2 Then
		If LiftState = 0 Then PTkicks = PTkicks + 1 : PTstate = 3 : PTt = GameTime
	ElseIf PTstate = 3 Then
		If LiftState = 1 Then
			PTstate = 2                         'it dropped back, and gets another kick
		ElseIf PTb.X < 200 And PTb.Z > 70 And Not PTlong Then
			PTrides = PTrides + 1 : PTNext
		ElseIf PTb.Y > 1400 And PTb.X < 200 Then
			PTrides = PTrides + 1 : PTNext
		ElseIf GameTime > PTt + 6000 Then
			PTFail "did not get up and down the wireform"
		End If
	End If
End Sub
