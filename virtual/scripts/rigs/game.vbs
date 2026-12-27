' Plays a whole game with two players: every ball scores once, is saved once and then drains. Player 2 tilts the first ball.
Dim PTnudge, PTclock, PTslow, PTworst, PTframes
PTnudge = 0 : PTclock = 0 : PTslow = 0 : PTworst = 0 : PTframes = 0
Dim PTpath, PTlog
PTpath = "" : PTlog = 0
Dim PTstate, PTt, PTdead, PTwhere, PTbad, PTturns, PTsaves, PTb, PTpts, PTwarn
BallSaveSeconds = 10 : BallEndShow = True : ModesOn = True
Dim PTdrains(1), PTminers, PTsound : PTminers = 0 : PTsound = 0
Dim PTsteps, PTstep, PTends, PTshown, PTendAt, PTendMs          'what the panel says at the end of a ball, without the counting
PTsteps = "" : PTends = 0 : PTstep = 0 : PTshown = "" : PTendAt = 0 : PTendMs = 0
Const PTbonus = 11500000            '3 gems and a cart at 2X, for the second ball of player 1, whose playfield stays 2X
PTstate = "boot" : PTt = 0 : PTdead = 30000 : PTbad = 0 : PTturns = "" : PTsaves = 0 : PTpts = 0 : PTwarn = 0
Const PTwantTurns = " 1/1 2/1 1/2 2/2 1/3 2/3"
Sub PTCheck(ok, what)
	If ok Then Debug.Print "PT ok " & what Else PTbad = PTbad + 1 : Debug.Print "PT FAIL " & what
End Sub
Sub PTTo(s, ms)
	If PTstate = "done" Then Exit Sub
	PTstate = s : PTt = GameTime + ms : PTdead = GameTime + ms + 20000
End Sub
Sub PTPut(x, y, vx, vy)
	Set PTb = PTLive
	If PTb Is Nothing Then PTStop "no ball to move" : Exit Sub
	PTb.X = x : PTb.Y = y : PTb.Z = 25 : PTb.VelX = vx : PTb.VelY = vy : PTb.VelZ = 0
	PTb.AngMomX = 0 : PTb.AngMomY = 0 : PTb.AngMomZ = 0
End Sub
Sub PTStop(why)
	If PTstate = "done" Then Exit Sub
	PTCheck False, why & " at " & PTstate & ", turns" & PTturns & ", in play " & glf_BIP & ", tilted " & glf_gameTilted & ", in trough " & PTTrough & ", drain " & Drain.BallCntOver & ", path" & PTpath
	Debug.Print "PT DONE" : PTstate = "done"
End Sub
Function PTTrough : PTTrough = swTrough1.BallCntOver + swTrough2.BallCntOver + swTrough3.BallCntOver : End Function
Function PTLit           'the inserts that are lit
	Dim i : PTLit = ""
	For i = 0 To AttractCount - 1
		If AttractLights(i).State > 0 Then PTLit = PTLit & " " & AttractLights(i).Name
	Next
End Function
Function PTGems : Dim i : PTGems = 0 : For i = 0 To GEM_SPOTS - 1 : PTGems = PTGems + GemN(i) : Next : End Function
Function PTCrystals      'how many of 11 small (the one in the shaft, number 0, breathes) crystals and 3 spires do not look the way they do during play
	Dim i, z, rest : PTCrystals = 0
	For i = 1 To 11
		rest = CrystalRest(i) : If i = 2 Or i = 3 Then rest = CRYSTAL_DARK + (CRYSTAL_BRIGHT - CRYSTAL_DARK) * ORE_DARK     'the ore cart: dark until its wheels are hit
		If Abs(Crystals(i).BlendDisableLighting - rest) > 0.01 Then PTCrystals = PTCrystals + 1
	Next
	For Each z In Array("SpireL_", "SpireR_")
		If Eval(z & "B").State + Eval(z & "M").State + Eval(z & "T").State + Eval(z & "Spill").State < 3.99 Then PTCrystals = PTCrystals + 1
	Next
	If Abs(SpireC_B.State - 0.3) + SpireC_M.State + SpireC_T.State > 0.01 Then PTCrystals = PTCrystals + 1       'the center one has no charge yet
End Function
Sub PTFlip(want, what)
	Glf_KeyDown LeftFlipperKey : PTCheck LeftFlipUp = want, what : Glf_KeyUp LeftFlipperKey
End Sub
Sub PT
	Dim turn, gap
	If GameTime < 2500 Or PTstate = "done" Then Exit Sub
	gap = SystemTime - PTclock                       'real time between frames
	If PTclock > 0 And gap > 4 Then PTframes = PTframes + 1 : If gap > 25 Then PTslow = PTslow + 1
	If PTclock > 0 And gap > PTworst Then PTworst = gap
	PTclock = SystemTime
	If SfxCount <> PTsound Then
		PTsound = SfxCount : If SfxName = "VO_Miner1" Then PTminers = PTminers + 1
		If Left(SfxName, 8) = "VO_Drain" Then
			PTends = PTends + 1 : If InStr(PTdrains(CLng(GetPlayerState("number")) - 1), SfxName) > 0 Then PTbad = PTbad + 1 : Debug.Print "PT FAIL heard twice: " & SfxName
			PTdrains(CLng(GetPlayerState("number")) - 1) = PTdrains(CLng(GetPlayerState("number")) - 1) & " " & SfxName
		End If
	End If
	If GameTime > PTdead Then PTStop "stuck" : Exit Sub
	If GameTime > PTlog Then
		PTlog = GameTime + 100
		If Not PTLive Is Nothing Then PTpath = Right(PTpath & " " & Round(PTLive.X) & "," & Round(PTLive.Y) & "," & Round(PTLive.Z), 300)
	End If
	If EndStep <> PTstep Then
		If PTstep = 0 Then PTsteps = "" : PTendAt = GameTime
		If EndStep = 0 Then PTendMs = GameTime - PTendAt
		PTstep = EndStep : If EndStep > 0 And EndStep <> 5 Then PTsteps = PTsteps & EndText & "|"
		If EndStep = 1 And Right(PTturns, 4) = " 2/2" Then Table1_KeyDown LeftFlipperKey : Table1_KeyDown RightFlipperKey
	End If
	If EndStep = 5 And PanelScore.Text <> ScoreString(EndFrom) And PanelScore.Text <> ScoreString(EndFrom + EndPoints) Then PTshown = PanelScore.Text & " " & PanelMessage.Text
	If (PTstate = "wait" Or PTstate = "next") And Not PTLive Is Nothing Then If PTLive.Y > 1200 Then PTPut 450, 500, 0, 0      'kept in play
	If GameTime < PTt Then Exit Sub
	Select Case PTstate
		Case "boot"
			PTCheck PTTrough = 3, "three balls in the trough"
			PTCheck PanelUp, "the score panel is up"
			If Not PanelUp Then Debug.Print "PT DONE" : PTstate = "done" : Exit Sub
			glf_game.BallsPerGame = 5 : PTCheck glf_game.BallsPerGame = 5, "5 balls can be chosen while the table runs"
			glf_game.BallsPerGame = 3 : PTCheck glf_game.BallsPerGame = 3, "and 3 balls again"
			PTFlip False, "flippers are off before the game"
			PTCheck PTLit <> "", "the inserts play their show"
			PTCheck PTCrystals > 3, "and so do the crystals: " & PTCrystals & " of 13 are not as they are during play"
			Glf_KeyUp StartGameKey : PTTo "serve", 500
		Case "serve"            'a new ball for somebody
			If Not BallAtPlunger Then Exit Sub
			turn = " " & GetPlayerState("number") & "/" & GetPlayerState("ball")
			PTturns = PTturns & turn : Debug.Print "PT -- player/ball" & turn
			If PTturns = turn Then
				Glf_KeyDown StartGameKey : Glf_KeyUp StartGameKey
				PTCheck UBound(glf_playerState.Keys()) = 1, "Start during ball 1 adds a player"
				PTFlip True, "flippers work"
				PTCheck UBound(Split(PTLit)) = UBound(Split(PTLit, " Gem")) + UBound(Split(PTLit, " Shot")) + 3 And PTGems = 3 And GemN(START_GEM) = 1 And UBound(Split(PTLit, " Shot")) = Abs(GemN(6) > 0) + Abs(GemN(7) > 0) + Abs(GemN(8) > 0) And UBound(Split(PTLit, " Dig")) = 3, "three gems (one on the left ramp), D-I-G and no other insert are lit while the ball waits at the plunger (the crystals wait for gems; a gem at the captive ball or a piston lights its insert):" & PTLit
				PTCheck PTCrystals = 0, "all crystals are back to normal, " & PTCrystals & " are not"
			End If
			If GetPlayerState("ball") <= 2 Then PTCheck PTGems = 3, "three gems for this player:" & PTLit
			If turn = " 2/1" Or turn = " 1/2" Then PTCheck MessageText = "PLAYER " & GetPlayerState("number"), "the panel calls " & MessageText
			PTpts = GetPlayerState("score") : PTTo "settle", 1200
		Case "settle" : Set PTb = PTLive : PTb.VelY = -60 : PTTo "plunged", 0       'a real plunge: GLF has to see it leave the lane
		Case "plunged"
			If PTLive.Y > 1500 Then Exit Sub
			PTCheck ShootAgain.State = 0, "no ball save in the plunger lane"
			PTpts = GetPlayerState("score")
			PTPut 130, 1440, 0, 2 : PTTo "scored", 0
		Case "scored"
			If GetPlayerState("score") = PTpts And PTdead - GameTime > 18500 Then Exit Sub
			PTTo "rolled", 200                      'off the switch before it is moved: VPX would think this ball is still on it
		Case "rolled"
			PTCheck GetPlayerState("score") = PTpts + PTS_LANE * PlayfieldX, "the inlane scores once, total " & GetPlayerState("score")
			If PTturns = " 1/1 2/1" Then
				PTwarn = 0 : PTTo "tilt", 0
			Else
				PTCheck ShootAgain.State = 2 And ShootAgain.BlinkInterval = 250, "ball save light flashes: " & ShootAgain.State & " every " & ShootAgain.BlinkInterval & ", " & (SaveUntil - GameTime) & " ms left" : PTPut 480, 1780, 10, 8 : PTTo "saved", 1500
			End If
		Case "saved"
			If PTLive Is Nothing Then Exit Sub
			If PTLive.Y > 1500 Then Exit Sub
			PTsaves = PTsaves + 1 : PTCheck ShootAgain.State = 0 And glf_BIP = 1, "saved, and back in play by itself"
			PTCheck PanelMessage.Visible And PanelMessage.Text = "BALL SAVED", "the panel says BALL SAVED"
			PTCheck PanelScore.Visible And PanelScore.Text = ScoreString(GetPlayerState("score")), "the panel shows the score, " & PanelScore.Text
			PTCheck PanelPlayer.Text & "/" & PanelBall.Text = "PLAYER " & GetPlayerState("number") & "/BALL " & GetPlayerState("ball"), "and " & PanelPlayer.Text & ", " & PanelBall.Text
			PTTo "drain", 300
		Case "drain"
			If PTLive Is Nothing Then Exit Sub
			If Right(PTturns, 4) = " 1/2" Then SetPlayerState "gems_ball", 3 : SetPlayerState "ships_ball", 1 : SetPlayerState "tier0", 1
			PTsteps = "" : PTPut 527, 1780, 0, 8 : PTTo "ended", 1500
		Case "tilt"
			If Not glf_gameTilted Then
				If Not PTLive Is Nothing Then If PTLive.Y > 1200 Then PTPut 450, 500, 0, 0
				If GameTime > PTnudge Then PTnudge = GameTime + 600 : PTwarn = PTwarn + 1 : Glf_KeyDown LeftTiltKey
				Exit Sub
			End If
			Debug.Print "PT tilted after " & PTwarn & " quick nudges"
			PTFlip False, "flippers are off after a tilt"
			PTpts = GetPlayerState("score") : AddScore 1000
			PTCheck GetPlayerState("score") = PTpts, "no score after a tilt"
			PTsteps = "" : PTPut 527, 1780, 0, 8 : PTTo "ended", 1500
		Case "ended"
			If glf_gameStarted And Not BallAtPlunger Then Exit Sub
			Select Case Right(PTturns, 4)
				Case " 1/1" : PTCheck PTsteps = "BALL 1 OVER|TOTAL SCORE|", "end of the ball: " & PTsteps & " " & PTendMs & " ms"
				Case " 2/1" : PTCheck PTsteps = "", "nothing after a tilt: " & PTsteps
				Case " 1/2" : PTCheck PTsteps = "BALL 2 OVER|3 GEMS  750,000|1 CART  5,000,000|BONUS 2X  11,500,000|TOTAL SCORE|", "with a bonus: " & PTsteps & " " & PTendMs & " ms"
					PTCheck PTshown <> "", "the bonus runs into the score: " & PTshown
				Case " 2/2" : PTCheck PTsteps = "BALL 2 OVER|TOTAL SCORE|" And PTendMs < 2500, "both flippers skip it: " & PTsteps & " " & PTendMs & " ms"
					Table1_KeyUp LeftFlipperKey : Table1_KeyUp RightFlipperKey
				Case Else : PTCheck PTsteps = "BALL 3 OVER|FINAL SCORE|", "the last ball: " & PTsteps & " " & PTendMs & " ms"
			End Select
			If Not glf_gameStarted Then
				PTCheck PTturns = PTwantTurns, "turns" & PTturns
				PTCheck PTsaves = 5, "saves " & PTsaves
				PTCheck PTminers = 1, "another miner is greeted " & PTminers & " time(s)"
				PTCheck PTends = 5, "a callout at the end of " & PTends & " balls, not after the tilt"
				PTTo "over", 1500
			ElseIf BallAtPlunger Then
				PTTo "serve", 0
			End If
		Case "over"
			If PTTrough < 3 Then Exit Sub
			PTCheck PanelMessage.Text = "GAME OVER", "the panel says " & PanelMessage.Text
			PTCheck glf_machine_vars("player1_score").Value = 4 * PTS_LANE + PTbonus And glf_machine_vars("player2_score").Value = 3 * PTS_LANE, "final scores are kept: " & PanelScores(0).Text & " and " & PanelScores(1).Text
			PTCheck PanelAttract.Visible And PanelScores(1).Visible And PanelScores(1).Text = ScoreString(3 * PTS_LANE), "the panel shows them too"
			PTFlip False, "flippers are off after the game"
			PTCheck AttractTimer.Enabled And PTLit <> "", "the show is back"
			PTCheck OreState = 0 And OreTip = 0, "the ore cart stands level after the game"
			Glf_KeyDown StartGameKey : Glf_KeyUp StartGameKey : PTTo "again", 500
		Case "again"
			If Not BallAtPlunger Then Exit Sub
			PTCheck UBound(glf_playerState.Keys()) = 0 And GetPlayerState("score") = 0, "a new game starts clean"
			PTTo "launch", 1200
		Case "launch" : Set PTb = PTLive : PTb.VelY = -60 : PTTo "flying", 0
		Case "flying"
			If Not Served Then PTCheck ShootAgain.State = 0, "not served yet, at " & Round(PTLive.X) & "," & Round(PTLive.Y) : PTt = GameTime + 400 : Exit Sub
			PTCheck PTLive.X < 830 And PTLive.Y > 570 And PTLive.Y < 720, "served below the helix, at " & Round(PTLive.X) & "," & Round(PTLive.Y)
			PTwarn = GameTime : PTnudge = 0 : PTTo "saving", 0
		Case "saving"           'nobody drains this time: the light flashes, hurries and goes out
			If PTLive.Y > 1200 Then PTPut 450, 500, 0, 0
			If PTnudge = 0 And GameTime > PTwarn + 4000 Then PTnudge = 1 : PTCheck ShootAgain.State = 2 And ShootAgain.BlinkInterval = 250, "ball save flashes after 4 seconds"
			If PTnudge = 1 And GameTime > PTwarn + 8500 Then PTnudge = 2 : PTCheck ShootAgain.State = 2 And ShootAgain.BlinkInterval = 100, "faster after 8.5 seconds"
			If GameTime < PTwarn + 11000 Then Exit Sub
			PTCheck ShootAgain.State = 0, "and is out after 11 seconds"
			KickTarget_Slingshot : PTturns = "" : PTwarn = 1 : PTTo "kick", 300
		Case "kick"             'the first three hits on the striker save the ball for 3 seconds
			PTCheck ShootAgain.State = 2 And ShootAgain.BlinkInterval = 100 And CLng(GetPlayerState("kick_saves")) = PTwarn, "the striker turns on a ball save, number " & GetPlayerState("kick_saves")
			If PTwarn <> 2 Then PTPut 527, 1780, 0, 8 : PTTo "kicked", 1500 : Exit Sub
			KickTarget_Slingshot : PTCheck CLng(GetPlayerState("kick_saves")) = 2, "a second hit in the same 3 seconds uses none up"
			PTTo "wait", 3150
		Case "wait"             'the second one runs out
			PTCheck ShootAgain.State = 0, "the light is out after 3 seconds: " & ShootAgain.State & " every " & ShootAgain.BlinkInterval & ", save until " & (SaveUntil - GameTime) & ", ball at " & Round(PTLive.X) & "," & Round(PTLive.Y) : PTPut 450, 500, 0, 0 : PTTo "next", 1000
		Case "kicked"
			If PTLive Is Nothing Then Exit Sub
			If PTLive.Y > 1500 Then Exit Sub
			PTCheck ShootAgain.State = 0 And glf_BIP = 1 And CLng(GetPlayerState("ball")) = 1, "and the ball came back"
			PTPut 450, 500, 0, 0 : PTTo "next", 300
		Case "next"
			PTPut 450, 500, 0, 0 : PTwarn = PTwarn + 1 : KickTarget_Slingshot
			If PTwarn <= KICK_SAVES Then PTTo "kick", 300 Else PTTo "none", 300
		Case "none"
			PTCheck ShootAgain.State = 0 And CLng(GetPlayerState("kick_saves")) = KICK_SAVES, "the fourth hit gives none"
			Debug.Print "PT frames " & PTframes & ", slower than 25 ms: " & PTslow & ", worst " & Round(PTworst) & " ms"
			Debug.Print "PT problems " & PTbad : Debug.Print "PT DONE" : PTstate = "done"
	End Select
End Sub
