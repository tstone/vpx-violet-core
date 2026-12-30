' The left orbit and the D-I-G bank beside it. To compare before and after one of them moves.
' Shots 1 to 60: two fans from the right flipper at the left orbit, hard and soft. How many go in past the spinner, and how many touch a target?
' Shots 61 to 120: two fans across the bank, from the right and from the left flipper. Which targets go down, and is there a place where none does?
' Shots 121 to 132: balls that come down the left orbit. Do they touch a target, and where do they come down?
' PT FAIL means a target that no shot of a fan drops, two shots in a row between two targets that drop none, or a ball that comes to rest.
Dim PTs, PTt, PTn, PTb, PTi, PTbad, PTline, PTin, PTtouch, PTway, PTdown : PTs = 0 : PTt = 1500 : PTn = 0 : PTi = 0 : PTbad = 0 : PTline = "" : PTin = 0 : PTtouch = 0 : PTdown = ""
Const PTshots = 132
Sub PTAim(x, y, tx, ty, speed)
	Dim d : d = Sqr((tx - x) ^ 2 + (ty - y) ^ 2)
	PTb.X = x : PTb.Y = y : PTb.Z = 25 : PTb.VelX = speed * (tx - x) / d : PTb.VelY = speed * (ty - y) / d : PTb.VelZ = 0
	PTb.AngMomX = 0 : PTb.AngMomY = 0 : PTb.AngMomZ = 0
End Sub
Sub PT
	Dim a, d, w, c
	If Not PTReady Then Exit Sub
	If PTs = 0 Then Set PTb = PTLive : PTs = 1
	If PTn > 0 And PTi = 0 Then
		If PTn <= 60 And PTb.Y < 850 And PTb.X < 260 Then PTi = 1 : PTway = "#" : PTin = PTin + 1 : PTt = GameTime
		If PTb.VelY > 0 And PTb.Y > 1560 Then PTi = 1 : PTway = CStr(Round(PTb.X)) : PTt = GameTime
	End If
	If GameTime < PTt Then Exit Sub
	If PTn > 0 Then
		d = DigDown(0) Or DigDown(1) Or DigDown(2)
		If PTn <= 60 Then
			If PTway <> "#" Then PTway = "."
			If d Then PTtouch = PTtouch + 1 : If PTway = "#" Then PTway = "+" Else PTway = "t"
			PTline = PTline & PTway
			If PTn = 30 Or PTn = 60 Then Debug.Print "PT left orbit, " & Array("hard", "soft")(PTn \ 60) & ", from left to right: " & PTline & "  in " & PTin & ", touched a target " & PTtouch : PTline = "" : PTin = 0 : PTtouch = 0
		ElseIf PTn <= 120 Then
			c = "" : For a = 0 To 2 : If DigDown(a) Then c = c & Mid("DIG", a + 1, 1)
			Next
			If c = "" Then c = "."
			If Len(c) > 1 Then c = "(" & c & ")"
			PTline = PTline & c
			If PTn = 90 Or PTn = 120 Then
				Debug.Print "PT across the bank from the " & Array("right", "left")((PTn - 90) \ 30) & ", from the near end to the far end: " & PTline
				For a = 1 To 3 : If InStr(PTline, Mid("DIG", a, 1)) = 0 Then PTbad = PTbad + 1 : Debug.Print "PT FAIL no shot drops " & Mid("DIG", a, 1)
				Next
				Do While InStr(PTline, "...") > 0 : PTline = Replace(PTline, "...", "..") : Loop
				For Each c In Array("D..I", "I..D", "I..G", "G..I", "D..G", "G..D")
					If InStr(PTline, c) > 0 Then PTbad = PTbad + 1 : Debug.Print "PT FAIL shots between two targets drop none: " & c
				Next
				PTline = ""
			End If
		Else
			If PTi = 0 And Abs(PTb.VelX) + Abs(PTb.VelY) < 1 Then PTbad = PTbad + 1 : Debug.Print "PT FAIL shot " & PTn & " rests at " & Round(PTb.X) & "," & Round(PTb.Y)
			If d Then PTtouch = PTtouch + 1
			PTdown = PTdown & " " & PTway
			If PTn = PTshots Then Debug.Print "PT down the orbit: " & PTtouch & " of 12 touched a target, and they come down at x" & PTdown
		End If
	End If
	If PTn = PTshots Then Debug.Print "PT problems " & PTbad : Debug.Print "PT DONE" : PTt = 1E9 : PTi = 1 : Exit Sub
	DigRaise
	PTn = PTn + 1 : PTi = 0 : PTway = "?" : a = PTn - 1
	If a < 60 Then
		PTAim 520, 1690, 95 + 4 * (a Mod 30), 925, Array(45, 28)(a \ 30) : PTt = GameTime + 900 + 700 * (a \ 30)
	ElseIf a < 120 Then
		a = a - 60 : Set w = DigTargets(1) : d = 95 - 6.5 * (a Mod 30)      'along the bank, from the middle target: its face looks to the right and a bit down
		PTAim Array(520, 420)(a \ 30), 1640, w.X - 0.18 * d + 0.984 * 25, w.Y + 0.984 * d + 0.18 * 25, 40 : PTt = GameTime + 750
	Else
		a = a - 120 : PTAim 144 + 6 * (a Mod 3), 860, 146 + 6 * (a Mod 3), 960, Array(4, 12, 24, 40)(a \ 3) : PTt = GameTime + 3000
	End If
End Sub
