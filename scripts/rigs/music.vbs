
' Checks the music: silence until the game starts, then idle, with a new opening each time, until the ball leaves the plunger lane, then playing from the end of its phrase, silence at the end of a ball, idle again with the next one, and silence after the game. It also listens for
' sections that start late. Takes about three minutes.
Dim PTquiet, PTopening : PTquiet = False : PTopening = "" : BallEndShow = True
Dim PTend : PTend = 0
Dim PTs, PTb, PTc, PTt, PTl, PTsec, PTbad, PTmode, PTstart
PTs = 0 : PTc = 0 : PTt = 0 : PTl = 0 : PTsec = 0 : PTbad = 0 : PTmode = "" : PTstart = 0
Sub PTFind
	Set PTb = PTLive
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
		If MusicMode = "idle" And Replace(Replace(MusicNow, "1", ""), "2", "") = PTopening Then PTbad = PTbad + 1 : Debug.Print "PT FAIL the same opening twice"
		If MusicMode = "idle" Then PTopening = Replace(Replace(MusicNow, "1", ""), "2", "")
		PTmode = MusicMode : PTstart = MusicStart
		PTc = MusicCount
	End If
	If GameTime > 2000 And Not PTquiet Then PTquiet = True : PTCheck ""
	If EndStep = 5 And PTend < 5 Then
		If MusicNow & MusicOld = "" Then Debug.Print "PT ok no music while the total score shows" Else PTbad = PTbad + 1 : Debug.Print "PT FAIL music at the end of the ball: " & MusicNow & "/" & MusicOld
	End If
	PTend = EndStep
	If PTs = 7 And GameTime > PTt Then
		PTCheck "" : If glf_gameStarted Or MusicNow & MusicOld <> "" Then PTbad = PTbad + 1 : Debug.Print "PT FAIL still playing " & MusicNow & MusicOld
		Debug.Print "PT problems " & PTbad : Debug.Print "PT DONE" : PTs = 8
	End If
	If PTs > 6 Then Exit Sub
	If Not PTReady Then Exit Sub
	If PTs = 0 Then PTCheck "idle" : PTStep 1, 45000
	If (PTs = 2 Or PTs = 3 Or PTs = 5) And GameTime < PTt Then       'keep the ball moving and off the drain
		PTFind : If PTb.Y > 1500 Then PTPut 450, 500, 12 * Rnd - 6, 5
	End If
	If GameTime < PTt Then Exit Sub
	Select Case PTs
		Case 1 : PTCheck "idle" : PTPut 450, 500, 3, 5 : Debug.Print "PT -- ball in play" : PTStep 2, 1000
		Case 2 : PTCheck "idle" : PTStep 3, 75000
		Case 3 : PTCheck "playing" : PTPut 527, 1990, 0, 8 : Debug.Print "PT -- drain" : PTStep 4, 8000
		Case 4 : PTCheck "idle" : PTPut 450, 500, 3, 5 : Debug.Print "PT -- ball in play again" : PTStep 5, 12500
		Case 5 : PTCheck "playing" : PTPut 527, 1990, 0, 8 : Debug.Print "PT -- quick drain" : PTStep 6, 8500
		Case 6 : PTCheck "idle" : glf_game.BallsPerGame = 3 : PTPut 527, 1780, 0, 8 : Debug.Print "PT -- last ball drains" : PTStep 7, 9000
	End Select
End Sub
