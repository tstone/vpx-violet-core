
' Checks the music: idle repeats until the ball leaves the plunger lane, then playing from the end of its phrase, idle again after a drain. It also listens for
' sections that start late. Takes about three minutes.
Dim PTs, PTb, PTc, PTt, PTl, PTlive, PTsec, PTbad, PTmode, PTstart
PTs = 0 : PTc = 0 : PTt = 0 : PTl = 0 : PTlive = False : PTsec = 0 : PTbad = 0 : PTmode = "" : PTstart = 0
Sub PTFind
	Dim b
	For Each b In GetBalls
		If b.ID <> NewtonBall.ID And b.ID <> CaptiveBall.ID Then Set PTb = b
	Next
End Sub
Sub PTStep(n, ms) : PTs = n : PTt = GameTime + ms : End Sub
Sub PTPut(x, y, vx, vy) : PTFind : PTb.X = x : PTb.Y = y : PTb.Z = 25 : PTb.VelX = vx : PTb.VelY = vy : PTb.VelZ = 0 : End Sub
Sub PTCheck(want)
	If MusicMode = want Then Debug.Print "PT ok " & want Else PTbad = PTbad + 1 : Debug.Print "PT FAIL wanted " & want & ", got " & MusicMode
End Sub
Sub PT
	Dim late
	If MusicCount > PTc Then
		late = GameTime - MusicStart
		Debug.Print "PT section " & MusicCount & " at " & Round(GameTime) & " late by " & Round(late) & " ms: " & MusicNow
		If late > 30 Then PTbad = PTbad + 1 : Debug.Print "PT FAIL late"
		If PTmode = "idle" And MusicMode = "playing" Then
			late = (MusicStart - PTstart) / MUSIC_BAR      'bars of idle since it last began or repeated
			If Abs(late - 4) < 0.05 Or Abs(late - 8) < 0.05 Then Debug.Print "PT ok idle played " & Round(late, 2) & " bars" Else PTbad = PTbad + 1 : Debug.Print "PT FAIL idle cut off after " & Round(late, 2) & " bars"
		End If
		PTmode = MusicMode : PTstart = MusicStart
		PTc = MusicCount
	End If
	If GameTime < 1200 Then Exit Sub
	If PTs = 0 Then PTCheck "idle" : PTStep 1, 45000
	If (PTs = 2 Or PTs = 3 Or PTs = 5) And GameTime < PTt Then       'keep the ball moving and off the drain
		PTFind : If PTb.Y > 1500 Then PTPut 450, 500, 12 * Rnd - 6, 5
	End If
	If GameTime < PTt Then Exit Sub
	Select Case PTs
		Case 1 : PTCheck "idle" : PTPut 450, 500, 3, 5 : Debug.Print "PT -- ball in play" : PTStep 2, 1000
		Case 2 : PTCheck "idle" : PTStep 3, 75000
		Case 3 : PTCheck "playing" : PTPut 527, 1990, 0, 8 : Debug.Print "PT -- drain" : PTStep 4, 6000
		Case 4 : PTCheck "idle" : PTPut 450, 500, 3, 5 : Debug.Print "PT -- ball in play again" : PTStep 5, 12500
		Case 5 : PTCheck "playing" : PTPut 527, 1990, 0, 8 : Debug.Print "PT -- quick drain" : PTStep 6, 6500
		Case 6 : PTCheck "idle" : Debug.Print "PT problems " & PTbad : Debug.Print "PT DONE" : PTStep 7, 1E9
	End Select
End Sub
