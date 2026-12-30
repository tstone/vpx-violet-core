' The Mana Well's targets and what is near them, and both spinners. To compare before and after one of them moves.
' Shots 1 to 24: a fan from the left flipper at the right lane, past the targets. How many come through, and how many touch a target?
' Shots 25 to 48: at each of the four targets, slow and fast, with the magnet on. Is each one hit, and does the ball come out again?
' Shots 49 to 64: past the left and the center spinner, along the middle of the lane and beside it. Does it turn?
' PT FAIL means a ball came to rest at the well, a target that no shot hits, or a spinner that does not turn.
Dim PTs, PTt, PTn, PTb, PTi, PTbad, PTlane, PTtouch, PThit(3), PTtried(3), PTspun(1), PTcame, PTwas, PTk
PTs = 0 : PTt = 1500 : PTn = 0 : PTi = 0 : PTbad = 0 : PTlane = "" : PTtouch = 0 : PTcame = 0
Const PTshots = 64
Sub PTAim(x, y, tx, ty, speed)
	Dim d : d = Sqr((tx - x) ^ 2 + (ty - y) ^ 2)
	PTb.X = x : PTb.Y = y : PTb.Z = 25 : PTb.VelX = speed * (tx - x) / d : PTb.VelY = speed * (ty - y) / d : PTb.VelZ = 0
	PTb.AngMomX = 0 : PTb.AngMomY = 0 : PTb.AngMomZ = 0
End Sub
Sub PTFail(s) : PTbad = PTbad + 1 : Debug.Print "PT FAIL " & s : End Sub
Sub PT
	Dim a, w
	If Not PTReady Then Exit Sub
	If PTs = 0 Then Set PTb = PTLive : PTs = 1
	If PTn > 0 And PTi = 0 Then
		If PTn <= 24 And PTb.Y < 470 Then
			PTi = 1 : PTt = GameTime
			If PTb.X > 760 And PTb.X < 880 Then PTlane = PTlane & "1" Else PTlane = PTlane & "."
		End If
		If PTn > 48 Then If SpinLast(PTk) > PTwas Then PTi = 1 : PTt = GameTime
		If PTb.VelY > 0 And (PTb.Y > 1700 Or (PTn > 24 And PTn <= 48 And PTb.Y > 1330)) Then
			PTi = 1 : PTt = GameTime
			If PTn <= 24 Then PTlane = PTlane & "."
			If PTn > 24 And PTn <= 48 Then PTcame = PTcame + 1
		End If
	End If
	If GameTime < PTt Then Exit Sub
	If PTn > 0 And PTi = 0 Then
		If PTn <= 24 Then PTlane = PTlane & "."
		If PTn > 24 And PTn <= 48 Then
			If PTb.X > 640 And PTb.X < 830 And PTb.Y > 930 And PTb.Y < 1240 And Abs(PTb.VelX) + Abs(PTb.VelY) < 1 Then
				PTFail "shot " & PTn & " rests at the well, at " & Round(PTb.X) & "," & Round(PTb.Y)
			Else
				PTcame = PTcame + 1
			End If
		End If
	End If
	If PTn > 0 And PTn <= 24 And ManaMask <> 0 Then PTtouch = PTtouch + 1
	If PTn > 24 And PTn <= 48 Then PThit(PTk) = PThit(PTk) - (ManaMask <> 0) : PTtried(PTk) = PTtried(PTk) + 1
	If PTn > 48 Then PTspun(PTk) = PTspun(PTk) - (SpinLast(PTk) > PTwas)
	If PTn = PTshots Then
		For a = 0 To 3 : If PThit(a) = 0 Then PTFail "target " & a + 1 & " is never hit" : End If : Next
		For a = 0 To 1 : If PTspun(a) < 5 Then PTFail "spinner " & a + 1 & " turned for " & PTspun(a) & " of 8 balls" : End If : Next
		Debug.Print "PT right lane, from left to right: " & PTlane & ", and " & PTtouch & " of them touched a target of the well"
		Debug.Print "PT targets hit " & PThit(0) & " " & PThit(1) & " " & PThit(2) & " " & PThit(3) & " of " & PTtried(0) & " shots each, and the ball came out " & PTcame & " of 24 times"
		Debug.Print "PT spinners turned " & PTspun(0) & " and " & PTspun(1) & " of 8 times"
		Debug.Print "PT problems " & PTbad : Debug.Print "PT DONE" : PTt = 1E9 : PTi = 1 : Exit Sub
	End If
	PTn = PTn + 1 : PTi = 0 : ManaMask = 0 : a = PTn - 1
	If a < 24 Then
		AnvilMagnetTimer.Enabled = False : MagnetOn = False
		PTAim 330, 1680, 745 + 5 * a, 500, 45 : PTt = GameTime + 700
	ElseIf a < 48 Then
		AnvilMagnetTimer.Enabled = True : a = a - 24 : PTk = a Mod 4
		Set w = Array(AnvilTarget1, AnvilTarget2, Target001, Target002)(PTk)
		PTAim Array(420, 480, 560)((a \ 4) Mod 3), 1560 + 330 * (PTk = 3), w.X, w.Y, Array(16, 34)(a \ 12) : PTt = GameTime + 3500
	Else
		a = a - 48 : PTk = a \ 8 : PTwas = GameTime : PTt = GameTime + 700
		If PTk = 0 Then PTAim 146 + 4 * ((a Mod 4) - 1.5), 1060, 140 + 6 * ((a Mod 4) - 1.5), 870, Array(18, 40)((a \ 4) Mod 2) Else PTAim 602 + 4 * ((a Mod 4) - 1.5), 430, 585 + 6 * ((a Mod 4) - 1.5), 270, Array(18, 40)((a \ 4) Mod 2)
	End If
End Sub
