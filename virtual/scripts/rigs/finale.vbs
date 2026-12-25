' The Mother Lode from start to end, in a game with two players: what makes it ready, the well waking up and going back to sleep, the center crystal's target, the
' four phases, the overload, the dead flippers and the bonus. Then the other player plays on alone, and the game ends after their last ball.
BallSaveSeconds = 60 : BallEndShow = True         'so long that the ball save of the first ball is still on when the finale starts
Dim PTs, PTt, PTbad, PTb, PTi, PTscore, PTballs, PTtexts, PTdarkAt(5), PTbright, PTsaid, PTwas, PTlost
PTs = "start" : PTt = 0 : PTbad = 0 : PTballs = 0 : PTtexts = "" : PTbright = 0 : PTsaid = "" : PTwas = 0 : PTlost = 0
For PTi = 0 To 5 : PTdarkAt(PTi) = 0 : Next
Sub PTCheck(ok, what)
	If ok Then Debug.Print "PT ok " & what Else PTbad = PTbad + 1 : Debug.Print "PT FAIL " & what
End Sub
Sub PTTo(s, ms) : PTs = s : PTt = GameTime + ms : End Sub
Sub PTPut(x, y, vy) : Set PTb = PTLive : PTb.X = x : PTb.Y = y : PTb.Z = 25 : PTb.VelX = 0 : PTb.VelY = vy : PTb.VelZ = 0 : End Sub
Dim PTrest, PTshot : PTrest = 0 : PTshot = 0
AddPinEventListener "balldevice_plunger_ball_eject_attempt", "pt_shot", "PTShotOut", 1, Null
Function PTShotOut(args)         'the table launches a ball by itself: right for a saved ball, wrong for a new one
	If PTs = "next" Or PTs = "first" Or PTs = "second" Or PTs = "third" Then PTshot = PTshot + 1
	If IsObject(args(1)) Then Set PTShotOut = args(1) Else PTShotOut = args(1)
End Function
Function PTPlunged(n)            'ball n waited at the plunger, was plunged and is on its way up. Never take one away from the plunger: its switch would stay on
	Dim b : Set b = PTLive : PTPlunged = False
	If b Is Nothing Or CLng(GetPlayerState("ball")) <> n Then PTrest = GameTime : Exit Function
	If b.X > 872 And b.Y > 1600 And Abs(b.VelY) < 0.5 Then
		If GameTime > PTrest + 700 Then b.VelY = -60
	ElseIf b.Y > 1200 Then
		If b.VelY > -5 Then PTrest = GameTime
	Else
		PTPlunged = True
	End If
End Function
Sub PTStuck                      'the next ball never came
	If GameTime > PTt + 25000 Then PTCheck False, "no ball at the plunger: in play " & glf_BIP & ", ball " & GetPlayerState("ball") & " " & glf_gameStarted & PTWhere : Debug.Print "PT DONE" : PTs = "done"
End Sub
Function PTWhere                 'every ball but the captive pair
	Dim b : PTWhere = ", balls"
	For Each b In GetBalls
		If b.ID <> NewtonBall.ID And b.ID <> CaptiveBall.ID Then PTWhere = PTWhere & " " & Round(b.X) & "," & Round(b.Y) & "," & Round(b.Z)
	Next
End Function
Function PTArrows                'which shots are lit
	Dim i : PTArrows = ""
	For i = 0 To 11 : If LodeLit(i) Then PTArrows = PTArrows & i & " "
	Next
End Function
Function PTPays(shot)            'what a shot pays now
	LodeHitAt(shot) = 0 : PTscore = GetPlayerState("score") : ModeShot shot : PTPays = GetPlayerState("score") - PTscore
End Function
Function PTSum(group)
	Dim l : PTSum = 0
	For Each l In group : PTSum = PTSum + l.State : Next
End Function
Sub PTPhase(n, lit, inside, outside)
	Dim dark, i
	PTCheck LodeStage = n And PTArrows = lit, "phase " & n & ": lit are " & PTArrows
	dark = True
	For i = 0 To 11 : If Not LodeLit(i) And Arrows(i).State <> 0 Then dark = False
	Next
	PTCheck dark, "the other shots are dark"
	PTscore = PTPays(inside) : PTCheck PTscore = PTS_LODE * LodeSize * 3, "a lit shot pays " & LodeSize & " gems at 3X: " & PTscore
	If outside >= 0 Then PTscore = PTPays(outside) : PTCheck PTscore = 0, "a dark one nothing: " & PTscore
	If n < 4 Then PTCheck GIWarm.State < 0.2, "the room is dark: " & Round(GIWarm.State, 2)
	PTCheck LampLevel = 1 And LampGlass.State = 1 And ShootAgain.State = 2, "the lantern is full and the balls are saved: " & LampLevel & ", " & LampGlass.State & ", " & ShootAgain.State
End Sub
Sub PTLight
	For PTi = 0 To 3 : ManaHit PTi : Next
End Sub
Sub PT
	Dim i, k, out
	If PTs = "done" Then Exit Sub
	If GameTime > 205000 Then PTCheck False, "stuck at " & PTs & ", stage " & LodeStage & ", balls " & glf_BIP & ", end step " & EndStep : PTs = "end" : PTt = 0
	If CalloutEnd <> PTwas Then PTwas = CalloutEnd : PTsaid = PTsaid & SfxName & " "
	If LodeOn And glf_BIP > PTballs Then PTballs = glf_BIP
	If LodeStage = 5 And GIWarm.State * GIWarm_Bulbs.Opacity > PTbright Then PTbright = GIWarm.State * GIWarm_Bulbs.Opacity
	If EndText <> "" Then If InStr(PTtexts, "[" & Split(EndText, "  ")(0) & "]") = 0 Then PTtexts = PTtexts & "[" & Split(EndText, "  ")(0) & "]"
	If PowerOff And LodeOn Then
		For k = 0 To 5
			If PTdarkAt(k) = 0 Then
				out = True
				For i = 0 To PowerCount - 1
					If PowerBand(i) = k And PowerKind(i) <> 1 And PowerKind(i) <> 4 Then If PowerItems(i).State <> 0 Then out = False
				Next
				If out Then PTdarkAt(k) = GameTime
			End If
		Next
	End If
	If PTs = "cold" Or PTs = "ready" Or PTs = "awake" Or PTs = "asleep" Or PTs = "again" Then If PTReady Then PTPut 437, 1250, 0      'parked
	If PTs = "dead" Then If Not (PTLive Is Nothing) Then If PTLive.X < 872 Then PTPut 437, 1250, 0       'the one that gets stuck: without flippers they are all gone soon
	If GameTime < PTt Then Exit Sub
	If InStr("start plunge play cold ready awake asleep again", PTs) > 0 Then If Not PTReady Then Exit Sub       'PTReady would start another game after the last one
	Select Case PTs
		Case "start" : glf_game.BallsPerGame = 3 : Glf_KeyDown StartGameKey : Glf_KeyUp StartGameKey : PTTo "plunge", 1200
		Case "plunge"
			PTCheck UBound(glf_playerState.Keys()) = 1 And glf_currentPlayer = "PLAYER 1", "two players, and the first one plays"
			PTLive.VelY = -60 : PTTo "play", 3000
		Case "play"
			SetPlayerState "tier0", 1 : SetPlayerState "tier2", 1 : SetPlayerState "gems_game", 45 : SetPlayerState "lamp", 0.8
			SetPlayerState "carts_filled", 0 : SetPlayerState "cart0", 5 : SetPlayerState "cart1", 5 : SetPlayerState "cart2", 5
			CartAdd 0 : CartAdd 2 : PTPut 437, 1250, 0 : PTTo "cold", 200
		Case "cold"
			PTCheck Not WellReady And PTSum(ManaLights) = 0 And PTSum(VeinLights) = 0, "two carts and two crystals: not ready, and the bolts and the vein are dark"
			PTLight : PTCheck Not WellAwake, "four bolts do not wake the well yet"
			ManaEnd : AnvilMagnetTimer.Enabled = False
			CartAdd 1 : PTsaid = "" : PTTo "ready", 9000
		Case "ready"
			PTCheck WellReady And InStr(PTsaid, "VO_WellReady1") > 0, "the third cart makes it ready: " & PTsaid
			PTCheck PTSum(VeinLights) > 1 And VeinShown = VEIN_VIOLET, "energy trickles into the well: " & Round(PTSum(VeinLights), 1)
			PTCheck ModeMayStart, "everything else can still start"
			PTLight : PTCheck WellAwake And Not ModeMayStart And Not HoistOpen, "four bolts wake the well, and nothing else starts now"
			ManaEnd : AnvilMagnetTimer.Enabled = False
			PTCheck WellUntil = GameTime + WAKE_MS, "the clock starts when the throw is over"
			PTTo "awake", 300
		Case "awake"
			PTCheck ShotScoop.State = 2 And ArrowHow(6) = 3, "the target of the center crystal flashes"
			WellUntil = GameTime : PTTo "asleep", WAKE_GRACE_MS + 200
		Case "asleep"
			PTCheck Not WellAwake And ArrowHow(6) <> 3 And ModeMayStart And WellReady, "not shot in time: the well sleeps, and can be woken again"
			PTLight : ManaEnd : AnvilMagnetTimer.Enabled = False : PTTo "again", 300
		Case "again"
			PTsaid = "" : PTPut 391, 330, -20 : PTTo "suck", 400
		Case "suck"
			PTCheck LodeOn And LodeStage = -1 And CLng(GetPlayerState("lode_done")) = 1, "a ball at the target starts it" : PTTo "black", LODE_SUCK_MS + 300 - 400
		Case "black"
			PTCheck GIWarm.State = 0 And PTSum(LodeItems) = 0 And PTSum(SpotLights) = 0 And LampGlass.State = 0 And ManaWell.State = 0, "every light has gone into the well"
			PTCheck ForkState = 2, "the fork holds the ball" : PTTo "burst", LODE_DARK_MS - LODE_SUCK_MS - 300 + 200
		Case "burst"
			PTCheck LodeStage = 0 And GIWarm.State = 1 And GIWarm_Bulbs.Opacity > 150 And LampFlame_Lit.Opacity > 200, "then it bursts, brighter than ever" : PTCheck ForkState = 0, "and lets the ball go"
			PTTo "one", LODE_GO_MS - LODE_DARK_MS - 200 + 3000
		Case "one"
			PTCheck LodeSize = 3, "45 gems in the game: 3 at every shot" : PTPhase 1, "0 1 7 ", 0, 4
			PTCheck InStr(PTsaid, "VO_Lode1") > 0, "announced: " & PTsaid : PTCheck PTSum(VeinLights) = 0, "the vein is dark in the first phases" : PTTo "two", LODE_PHASE_MS
		Case "two" : PTPhase 2, "2 3 4 6 8 ", 8, 0 : PTTo "three", LODE_PHASE_MS
		Case "three" : PTPhase 3, "5 9 10 11 ", 11, 2 : PTTo "four", LODE_PHASE_MS
		Case "four"
			PTPhase 4, "0 1 2 3 4 5 6 7 8 9 10 11 ", 6, -1
			PTCheck PTSum(VeinLights) > 2, "energy pours out of the well: " & Round(PTSum(VeinLights), 1)
			PTCheck PTballs = 3, "three balls: " & PTballs : PTTo "over", LODE_PHASE_MS
		Case "over"
			PTCheck LodeStage = 5 And Not PowerOff And PTPays(3) = PTS_LODE * LodeSize * 3, "overload, and every shot still pays"
			PTTo "fade", LODE_GLOW_MS - 3000 + LODE_FADE_MS / 2
		Case "fade"
			PTCheck PTbright > 150, "the general illumination was at " & Round(PTbright) & "%"
			PTCheck PowerOff And PTPays(3) = 0 And LodeLit(11), "half dark: the far shots are out, the near ones still pay"
			PTCheck LampGlass.State = 1 And Not LodeDead, "the lantern still burns" : PTTo "dead", LODE_FADE_MS / 2 + 400
		Case "dead"
			PTCheck LodeDead And LampGlass.State = 0 And PTArrows = "", "then the lantern goes out, and no shot is left"
			out = True
			For k = 1 To 5 : If PTdarkAt(k) < PTdarkAt(k - 1) Or PTdarkAt(k) = 0 Then out = False
			Next
			PTCheck out, "dark from the back to the flippers"
			Glf_KeyDown LeftFlipperKey : PTCheck Not LeftFlipUp, "the flippers are dead"
			Glf_KeyUp LeftFlipperKey : PTlost = GameTime : PTTo "drained", 0
		Case "drained"
			If EndStep = 0 Then
				If Not (PTLive Is Nothing) Then If PTLive.X < 872 Then PTPut 437, 1250, 0       'one ball gets stuck, until it is taken away
				Exit Sub
			End If
			PTCheck GameTime - PTlost > LODE_STUCK_MS - 2000, "a ball that was stuck is taken to the drain"
			Debug.Print "PT the balls were gone " & (GameTime - PTlost) & " ms later"
			PTCheck LodeLeft = 2 And EndPoints >= PTS_BALL_LEFT * 2 * 3, "two balls left pay a bonus: " & EndPoints
			PTTo "bonus", 0
		Case "bonus"
			If LodeOver Then Exit Sub
			PTCheck InStr(PTtexts, "[MOTHER LODE]") > 0 And InStr(PTtexts, "[2 BALLS LEFT]") > 0 And InStr(PTtexts, "[FINAL SCORE]") > 0, "the panel: " & PTtexts
			PTCheck InStr(PTsaid, "VO_LodeAll1") > 0 And InStr(PTsaid, "VO_Overload1") > 0 And InStr(PTsaid, "VO_MineClosed1") > 0 And InStr(PTsaid, "VO_Drain") = 0, "said: " & PTsaid
			PTTo "next", 1500
		Case "next"
			PTCheck glf_currentPlayer = "PLAYER 2" And CLng(GetPlayerState("ball")) = 1, "now the other player: " & glf_currentPlayer & " ball " & GetPlayerState("ball")
			PTCheck GIWarm_Bulbs.Opacity = 100 And GIWarm.State > 0.3 And Not PowerOff And PTSum(VeinLights) = 0 And LodeStage = -1, "with the lights as they were"
			Glf_KeyDown LeftFlipperKey : PTCheck LeftFlipUp, "and flippers" : Glf_KeyUp LeftFlipperKey
			PTTo "first", 0
		Case "first"
			If Not PTPlunged(1) Then PTStuck : Exit Sub
			PTPut 527, 1990, 8 : PTrest = GameTime : PTTo "second", 3000
		Case "second"
			If Not PTPlunged(2) Then PTStuck : Exit Sub
			PTCheck glf_currentPlayer = "PLAYER 2" And CLng(GetPlayerState("ball")) = 2, "who plays on alone: " & glf_currentPlayer & " ball " & GetPlayerState("ball")
			PTPut 527, 1990, 8 : PTrest = GameTime : PTTo "third", 3000
		Case "third"
			If Not PTPlunged(3) Then PTStuck : Exit Sub
			PTCheck glf_currentPlayer = "PLAYER 2" And CLng(GetPlayerState("ball")) = 3, "to the last ball: " & glf_currentPlayer & " ball " & GetPlayerState("ball")
			PTCheck PTshot = 0, "no new ball was launched by itself: " & PTshot
			PTPut 527, 1990, 8 : PTTo "gone", 9000
		Case "gone"
			If glf_gameStarted And GameTime < PTt + 12000 Then Exit Sub          'the bonus count takes its time
			PTCheck Not glf_gameStarted And AttractTimer.Enabled And Not PowerOff, "then the game is over, " & (GameTime - PTt + 9000) & " ms after the last ball: " & glf_gameStarted & " " & AttractTimer.Enabled & " " & PowerOff & ", in play " & glf_BIP & ", ball " & GetPlayerState("ball") & PTWhere
			PTs = "end"
		Case "end" : Debug.Print "PT problems " & PTbad : Debug.Print "PT DONE" : PTs = "done"
	End Select
End Sub
