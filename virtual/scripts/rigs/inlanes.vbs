' Sends balls into both inlanes from above, from the outlane's side and across the top of the slingshot, slow and fast, aimed over the whole width of
' the entrance. Every ball that rolls in has to come out at the flipper: PT FAIL means one stayed in the lane, or missed its rollover switch.
' The last lines count where the balls went, to compare two shapes of the lanes: an entrance that is too tight sends more of them back or to the outlane.
Dim PTn, PTt, PTb, PTside, PTsw, PTwas, PTslowT, PTcount(1, 3), PTwent, PTsum(1), PTdir, PTin, PTfrom
For PTn = 0 To 3 : PTcount(0, PTn) = 0 : PTcount(1, PTn) = 0 : Next
PTn = -1 : PTt = 0 : PTwas = 0 : PTslowT = 0 : PTsum(0) = 0 : PTsum(1) = 0
PTwent = Array("through the inlane", "outlane", "back up or over the slingshot", "STUCK")
Const PTmiddle = 437, PTshots = 96               'middle between the flippers
Const PTfirst = 0                                '0: both sides, 1: only left, 2: only right
Sub PTShoot(k)                                   'the same shots for both sides, mirrored
	Dim from, aim, speed, x, y, tx, d
	from = k Mod 4 : aim = (k \ 4) Mod 6 : speed = Array(3, 24)(k \ 24)
	x = Array(302, 330, 262, 302)(from) : y = Array(1400, 1405, 1400, 1300)(from)
	If from = 0 Then x = 281 + aim * 8           'straight down, over the whole width
	tx = 281 + aim * 8
	d = Sqr((tx - x) ^ 2 + (1485 - y) ^ 2)
	PTb.X = PTmiddle + PTdir * x : PTb.Y = y : PTb.Z = 25
	PTb.VelX = PTdir * speed * (tx - x) / d : PTb.VelY = speed * (1485 - y) / d : PTb.VelZ = 0
	PTb.AngMomX = 0 : PTb.AngMomY = 0 : PTb.AngMomZ = 0
End Sub
Sub PTDone(what)
	PTcount(PTside, what) = PTcount(PTside, what) + 1
	If what = 0 Then PTsum(PTside) = PTsum(PTside) + GameTime - PTt
	If what = 3 Then Debug.Print "PT FAIL shot " & PTn & " stayed at " & Round(PTb.X) & "," & Round(PTb.Y)
	If what = 0 And Not PTsw Then Debug.Print "PT FAIL shot " & PTn & " rolled through without its switch"
	PTNext
End Sub
Sub PTNext
	Dim s, k
	PTn = PTn + 1
	If PTfirst > 0 And PTn = PTshots / 2 Then PTn = PTshots
	If PTn >= PTshots Then
		For s = 0 To 1
			k = PTcount(s, 0) : If k = 0 Then k = 1
			Debug.Print "PT " & Array("left", "right")(s) & ": " & PTcount(s, 0) & " " & PTwent(0) & " in " & Round(PTsum(s) / k) & " ms, " & PTcount(s, 1) & " " & PTwent(1) & ", " & PTcount(s, 2) & " " & PTwent(2) & ", " & PTcount(s, 3) & " " & PTwent(3)
		Next
		Debug.Print "PT DONE" : PTt = 1E9 : Exit Sub
	End If
	PTside = PTn \ (PTshots / 2) : If PTfirst > 0 Then PTside = PTfirst - 1
	PTdir = PTside * 2 - 1 : PTsw = False : PTin = False : PTslowT = GameTime : LastShot = ""
	Set PTb = PTLive
	PTShoot PTn Mod (PTshots / 2)
	PTt = GameTime
End Sub
Sub PT
	Dim x, y
	If PTt = 1E9 Or Not PTReady Then Exit Sub
	If PTn < 0 Then PTNext : Exit Sub
	Set PTb = PTLive : x = (PTb.X - PTmiddle) * PTdir : y = PTb.Y
	If LastShot = "LeftInlane" Or LastShot = "RightInlane" Then PTsw = True
	If Abs(PTb.VelX) + Abs(PTb.VelY) > .4 Then PTslowT = GameTime
	If y > 1500 And y < 1640 And x > 250 And x < 338 Then PTin = True
	If y > 1560 And x > 350 Then
		PTDone 1
	ElseIf PTin And x < 200 And y > 1600 Then
		PTDone 0
	ElseIf y < 1250 Or (x < 235 And y < 1500) Then
		PTDone 2
	ElseIf GameTime > PTslowT + 1000 Or GameTime > PTt + 6000 Then
		PTDone 3
	End If
End Sub
