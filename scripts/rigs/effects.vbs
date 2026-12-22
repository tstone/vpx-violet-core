' Shoots the orbits and targets, and checks that the right switch or clip goes off (the orbits exactly once). Then checks the ambience.
Dim PTs, PTt, PTn, PTb, PTc, PTx, PTwant, PTp, PTlog
PTlog = 0 : PTp = "" : PTs = 0 : PTt = 1500 : PTn = 0 : PTc = 0 : PTx = "" : PTwant = ""
Sub PTShoot(x, y, vx, vy)
	PTFind : PTb.X = x : PTb.Y = y : PTb.Z = 25 : PTb.VelX = vx : PTb.VelY = vy : PTb.VelZ = 0
	PTb.AngMomX = 0 : PTb.AngMomY = 0 : PTb.AngMomZ = 0
End Sub
Sub PTFind      'the loose ball; a drained one has been replaced by a new one
	Set PTb = PTLive : PTs = 1
End Sub
Sub PT
	Dim PTg
	If Not PTReady Then Exit Sub
	For PTg = 0 To 5 : SetPlayerState "gem_n" & PTg, 0 : Next     'no gem to collect: its sound would hide the shot's own
	If PTs = 0 Then
		PTFind
	End If
	If PTn > 0 And GameTime > PTlog Then PTlog = GameTime + 100 : PTp = PTp & " " & Round(PTb.X) & "," & Round(PTb.Y)
	If SfxCount > PTc Then PTc = SfxCount : PTx = PTx & " " & SfxName
	If LastShot <> "" Then PTx = PTx & " " & LastShot : LastShot = ""
	If GameTime < PTt Then Exit Sub
	If PTn > 0 Then
		If UBound(Split(PTx, PTwant)) = 1 Or (PTn > 3 And InStr(PTx, PTwant) > 0) Then Debug.Print "PT ok " & PTn & PTx Else Debug.Print "PT FAIL " & PTn & " wanted " & PTwant & " got" & PTx & " path" & PTp
	End If
	PTn = PTn + 1 : PTx = "" : PTp = "" : PTt = GameTime + 3000
	Select Case PTn
		Case 1 : PTwant = "SFX_Rockslide" : PTShoot 600, 420, -4, -30 : Debug.Print "PT -- center orbit"
		Case 2 : PTwant = "LeftOrbit" : PTShoot 148, 985, -5, -40 : Debug.Print "PT -- left orbit"
		Case 3 : PTwant = "SFX_Rockslide" : PTShoot 600, 420, -4, -18 : Debug.Print "PT -- weak center orbit, rolls back"
		Case 4 : PTwant = "SFX_Pickaxe" : PTShoot 250, 1125, -25, -2 : Debug.Print "PT -- DIG target"
		Case 5 : PTwant = "SFX_Zap" : PTShoot 600, 1110, 25, -8 : Debug.Print "PT -- mana target"
		Case 6 : PTwant = "SFX_Zap" : PTShoot 490, 520, 0, -25 : Debug.Print "PT -- striker"
		Case 7 : PTwant = "Amb_Slide" : SlideNext = 0 : PTShoot 450, 1300, 0, 0 : Debug.Print "PT -- ambience: slide"
		Case 8 : PTwant = "Amb_Pickaxe" : FarPickaxeNext = 0 : PTShoot 450, 1300, 0, 0 : Debug.Print "PT -- ambience: far pickaxe"
		Case 9 : PTwant = "Amb_Drip" : PTt = GameTime + 7000 : PTShoot 450, 1300, 0, 0 : Debug.Print "PT -- ambience: drips"
		Case 10 : PTwant = "SFX_Slam" : HM_State = 2 : PistonTimer.Interval = 10 : PistonTimer.Enabled = True : PTShoot 450, 1300, 0, 0 : Debug.Print "PT -- stamp mill"
		Case 11 : PTwant = "SFX_Chain" : PTShoot 325, 850, -12, -30 : Debug.Print "PT -- hoist"
		Case Else : Debug.Print "PT DONE" : PTt = 1E9
	End Select
End Sub
