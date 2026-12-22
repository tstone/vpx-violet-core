' The cart run with a ball: the hoist holds the ball for its light show in the dark while a crystal mode pauses, the run's shot moves,
' and the lit shot ships the cart and starts the gem rush, a multiball with two balls. Then a run that a drain ends.
Dim PTstate, PTt, PTbad, PTb, PTpts, PTfirst, PTdark, PTholding, PTkeep, PTflare
PTflare = False
PTstate = "plunge" : PTt = 0 : PTbad = 0 : PTdark = 1 : PTholding = False
Sub PTCheck(ok, what)
	If ok Then Debug.Print "PT ok " & what Else PTbad = PTbad + 1 : Debug.Print "PT FAIL " & what
End Sub
Sub PTPut(x, y, vx, vy)
	Set PTb = PTLive
	If PTb Is Nothing Then Exit Sub
	PTb.X = x : PTb.Y = y : PTb.Z = 25 : PTb.VelX = vx : PTb.VelY = vy : PTb.VelZ = 0
	PTb.AngMomX = 0 : PTb.AngMomY = 0 : PTb.AngMomZ = 0
End Sub
Sub PTPin(b)            'holds this one ball in the middle of the playfield
	If b Is Nothing Then Exit Sub
	b.X = 450 : b.Y = 700 : b.Z = 25 : b.VelX = 0 : b.VelY = 0 : b.VelZ = 0
End Sub
Sub PTDrain(b)
	If b Is Nothing Then Exit Sub
	b.X = 527 : b.Y = 1780 : b.Z = 25 : b.VelX = 0 : b.VelY = 8 : b.VelZ = 0
End Sub
Function PTOther(id)    'a ball in play other than this one
	Dim b : Set PTOther = Nothing
	For Each b In GetBalls
		If b.ID <> NewtonBall.ID And b.ID <> CaptiveBall.ID And b.ID <> id And b.Y < 1800 Then Set PTOther = b
	Next
End Function
Sub PTTo(s, ms) : PTstate = s : PTt = GameTime + ms : End Sub
Function PTNum(key) : PTNum = CLng(GetPlayerState(key)) : End Function
Sub PTClearGems
	Dim i : For i = 0 To GEM_SPOTS - 1 : SetPlayerState "gem_n" & i, 0 : Next
End Sub
Sub PT
	If PTstate = "done" Then Exit Sub
	If GameTime > 130000 Then Debug.Print "PT FAIL stuck at " & PTstate & ", in play " & glf_BIP : Debug.Print "PT DONE" : PTstate = "done" : Exit Sub
	If PTstate <> "drained" And PTstate <> "next" And Not PTReady Then Exit Sub
	If PTholding Then PTPin PTkeep
	If ShowAt > 0 And GIWarm.State < PTdark Then PTdark = GIWarm.State
	If VeinFlare > GameTime And VeinLights(11).State > 0.5 And ManaWell.State = 1 Then PTflare = True
	If GameTime < PTt Then Exit Sub
	Select Case PTstate
		Case "plunge"
			If Not BallAtPlunger Then Exit Sub
			PTClearGems : SetPlayerState "gem_hits", -1000 : SetPlayerState "gems_game", 9
			SetPlayerState "cart0", CART_GEMS : SetPlayerState "order0", 1 : SetPlayerState "orders", 1
			PTLive.VelY = -60 : PTTo "plunged", 0      'a real plunge: GLF has to see it leave the lane, or it never sends the second ball
		Case "plunged"
			If PTLive.Y > 1000 Or PTLive.X > 860 Then Exit Sub
			Set PTkeep = PTLive : PTholding = True : PTTo "lane", 1500
		Case "lane"
			PTClearGems : SetPlayerState "gem_n3", 1 : SetPlayerState "gem_color3", 1 : SetPlayerState "gem_n6", 1 : SetPlayerState "gem_color6", 2     'set now: the plunged ball may have collected some
			SetPlayerState "lamp", 0.7 : ModeNow = 0 : ModeRunning = True : GemsShow
			PTCheck ShotHoist.State = 2 And ShotHoist.BlinkInterval = 90 And ArrowThree(1) = GemColors(0), "a full teal cart: the hoist flashes fast, teal after the crystal's colors"
			ShowMs = 2400 : PTdark = 1 : PTholding = False : PTPut 325, 850, -12, -30 : PTTo "held", 700
		Case "held"
			PTCheck RunOn And RunCart = 0 And ModeNow = -1 And LiftState = 1 And ShowAt > 0, "the hoist starts the teal run and holds the ball for the show; the crystal mode pauses"
			PTCheck InStr(CalloutQueue, "VO_Brake|") > 0 Or SfxName = "VO_Brake1", "release the brake: " & SfxName
			PTCheck VeinLights(2).State > 0.1 And VeinLights(11).State = 0 And VeinShown = GemColors(0), "a teal pulse runs down the vein: " & Round(VeinLights(2).State, 2)
			PTfirst = GameTime : PTTo "release", 0
		Case "release"
			If LiftState = 1 Then Exit Sub
			PTCheck GameTime - PTfirst > RUN_SHOW_MS - 1000 - 300, "the ball goes when the show is over, " & (GameTime - PTfirst + 700) & " ms after it came"
			PTCheck PTdark < 0.3, "the lights went down for it: " & PTdark
			PTCheck VeinAt = 0 And VeinLights(11).State = 0 And PTflare, "it reached the well, which flared up"
			Set PTkeep = PTLive : PTholding = True : PTTo "lit", 600
		Case "lit"
			PTCheck GemLights(3).State = 0 And ShotCaptive.State = 0 And ShotHoist.State = 0 And ShotLeftOrbit.State = 2 And ArrowOne(0) = GemColors(0), "only the run's shot is lit, the left orbit: the gems are dark"
			PTCheck Bonus2X.State = 0, "and the X the crystal would light too"
			PTfirst = GameTime : PTTo "move", 0
		Case "move"
			If RunShot = 0 Then Exit Sub
			PTCheck RunShot = 3, "it moves on to the upper loop"
			PTpts = GetPlayerState("score") : GemShot 3
			PTCheck Not RunOn And CartGems(0) = 0 And PTNum("ship0") = 1 And PTNum("ships_ball") = 1 And GetPlayerState("score") = PTpts + PTS_RUN + PTS_SHIP, "one shot wins the first run: the cart ships, " & (GetPlayerState("score") - PTpts)
			PTCheck RushOn And ModeNow = 0 And ModeRunning And GemN(3) = 1, "the gem rush starts, the crystal mode goes on, and the gem at that shot is not collected: " & RushOn & " mode " & ModeNow & " " & ModeRunning & " gem " & GemN(3)
			PTCheck InStr(CalloutQueue, "VO_GemRush|") > 0 Or SfxName = "VO_GemRush1", "gem rush: " & CalloutQueue
			PTTo "rush", 3000
		Case "rush"
			PTCheck glf_BIP = 2, "a second ball: in play " & glf_BIP
			PTCheck ShowAt = 0 And GemLights(3).State = 1 And ShotCaptive.State = 1 And Bonus2X.State = 2, "the gems from before are back, and the X of the crystal flashes again: " & ShowAt & " " & GemLights(3).State & " " & ShotCaptive.State & " " & Bonus2X.State
			PTCheck CartShows = 1, "the crystal in the cart over the hoist flashes"
			PTCheck GemsLit >= 4, "new gems to grab: " & GemsLit
			PTpts = GetPlayerState("score") : SetPlayerState "gem_n3", 1 : SetPlayerState "gem_color3", 1 : GemShot 3
			PTCheck GetPlayerState("score") = PTpts + PTS_RUSH, "a gem pays " & PTS_RUSH & ": " & (GetPlayerState("score") - PTpts)
			SetPlayerState "cart1", CART_GEMS : SetPlayerState "order1", 2 : GemShot 1
			PTCheck Not RunOn And ShotHoist.State <> 2, "a full cart waits while the gem rush runs"
			ModeNow = -1 : ModeRunning = False
			PTDrain PTkeep : Set PTkeep = PTOther(PTkeep.ID) : PTTo "one", 2500
		Case "one"
			If RushOn And GameTime < PTt + 8000 Then Exit Sub
			PTCheck Not RushOn And glf_BIP = 1 And CartShows = 0, "one ball left: the gem rush is over"
			ShowMs = 0 : GemShot 1
			PTCheck RunOn And RunCart = 1 And RunShot = 4, "the purple run starts at the right orbit"
			PTholding = False : PTDrain PTkeep : PTTo "drained", 1000
		Case "drained"
			If Not BallAtPlunger Then Exit Sub
			PTTo "next", 1500
		Case "next"
			PTCheck Not RunOn And CartFull(1) And ShotHoist.State = 2 And ArrowOne(1) = GemColors(1), "a drain ends the run: the purple cart waits at the hoist for the next ball"
			Debug.Print "PT problems " & PTbad : Debug.Print "PT DONE" : PTstate = "done"
	End Select
End Sub
