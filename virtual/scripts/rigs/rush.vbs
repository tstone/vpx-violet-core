' The cart run with a ball: the hoist holds the ball for its light show in the dark only the ore cart is lit,
' and one hit on a wheel ships the cart and starts the gem rush, a multiball with two balls. Then a full cart
' at the hoist while a crystal is ready at the center one, and a run that a drain ends.
Dim PTstate, PTt, PTbad, PTb, PTpts, PTfirst, PTdark, PTholding, PTkeep, PTflare, PTlow, PThigh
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
			PTCheck Not HoistOpen And ShotHoist.State = 1 And ArrowOne(1) = BLUE And ArrowThree(1) = PINK, "a full teal cart waits for the crystal mode: the hoist is only lit as one of its shots"
			GemShot 1 : PTCheck Not RunOn And ModeNow = 0, "and a shot at it starts no run"
			ModeStop : SetPlayerState "lamp_out", 1 : ArrowsShow : GemShot 1 : PTCheck Not RunOn And ShotHoist.State = 0, "nor does it while the lantern is out" : SetPlayerState "lamp_out", 0 : ArrowsShow
			PTCheck HoistOpen And ShotHoist.State = 2 And ShotHoist.BlinkInterval = 90 And ArrowOne(1) = GemColors(0) And ArrowTwo(1) = GemColors(0), "then the hoist flashes fast in teal"
			ShowMs = 2400 : PTdark = 1 : PTholding = False : PTPut 325, 850, -12, -30 : PTTo "held", 700
		Case "held"
			PTCheck RunOn And RunCart = 0 And ModeNow = -1 And LiftState > 0 And ShowAt > 0, "the hoist starts the teal run and holds the ball for the show"
			PTCheck InStr(CalloutQueue, "VO_Brake|") > 0 Or SfxName = "VO_Brake1", "release the brake: " & SfxName
			PTCheck VeinLights(2).State > 0.1 And VeinLights(11).State = 0 And VeinShown = GemColors(0), "a teal pulse runs down the vein: " & Round(VeinLights(2).State, 2)
			PTfirst = GameTime : PTTo "release", 0
		Case "release"
			If LiftState > 0 Then Exit Sub
			PTCheck GameTime - PTfirst > RUN_SHOW_MS - 1000 - 300, "the ball goes when the show is over, " & (GameTime - PTfirst + 700) & " ms after it came"
			PTCheck PTdark < 0.3, "the lights went down for it: " & PTdark
			PTCheck VeinAt = 0 And VeinLights(11).State = 0 And PTflare, "it reached the well, which flared up"
			Set PTkeep = PTLive : PTholding = True : PTTo "lit", 600
		Case "lit"
			PTCheck GemLights(3).State = 0 And ShotCaptive.State = 0 And ShotHoist.State = 0 And ShotLeftOrbit.State = 0 And ShotWheelL.State = 2 And ShotWheelR.State = 2 And ArrowOne(9) = WHITE And ArrowOne(10) = WHITE, "only the ore cart is lit, both wheels flash white: the gems are dark"
			PTCheck Bonus2X.State = 0 And OreLoaded And RunShot = -1, "and the X the crystal would light too"
			PTCheck OreMask = 0, "the cart starts with no wheel hit"
			PTlow = 9 : PThigh = -1 : PTfirst = GameTime + 1500 : PTTo "pulse", 0
		Case "pulse"
			If OreGlowL.State < PTlow Then PTlow = OreGlowL.State
			If OreGlowL.State > PThigh Then PThigh = OreGlowL.State
			If GameTime < PTfirst Then Exit Sub
			PTCheck PTlow < 0.2 And PThigh > 0.8, "its crystals flash: " & Round(PTlow, 2) & " to " & Round(PThigh, 2)
			GemShot 0 : PTCheck RunOn, "an arrow does not finish the run"
			PTpts = GetPlayerState("score") : PTholding = False : PTPut 594, 682, 7.5, -20.7 : PTTo "half", 400      'a real shot at the left wheel
		Case "half"
			PTCheck RunOn And OreMask = 1 And OreState = 0 And OreGlowL.State = 1 And ShotWheelL.State = 1 And ShotWheelR.State = 2, "one wheel makes its half and its insert stay lit, and the run goes on: " & OreMask & " " & ShotWheelL.State & ShotWheelR.State
			PTPut 684, 610, 10, -28 : PTTo "hit", 400       'and one at the right wheel
		Case "hit"
			PTholding = True
			PTCheck Not RunOn And CartGems(0) = 0 And PTNum("ship0") = 1 And PTNum("ships_ball") = 1 And GetPlayerState("score") >= PTpts + 2 * PTS_SHOT + PTS_RUN + PTS_SHIP And GetPlayerState("score") < PTpts + PTS_RUN * 2 + PTS_SHIP, "the second wheel wins the first run: the cart ships, " & (GetPlayerState("score") - PTpts)
			PTCheck OreState > 0, "and the ore cart dumps: " & OreState
			PTCheck RushOn And ModeNow = -1 And Not ModeRunning And GemN(3) = 1, "the gem rush starts, no crystal mode with it, and the gem at that shot is not collected: " & RushOn & " mode " & ModeNow & " " & ModeRunning & " gem " & GemN(3)
			PTCheck InStr(CalloutQueue, "VO_GemRush|") > 0 Or SfxName = "VO_GemRush1", "gem rush: " & CalloutQueue
			PTTo "rush", 3000
		Case "rush"
			PTCheck OreState = 0 And OreMask = 0 And OreGlowL.State + OreGlowR.State = 0, "the ore cart is back, and dark: " & OreState & " " & OreMask
			PTCheck glf_BIP = 2, "a second ball: in play " & glf_BIP
			PTCheck ShowAt = 0 And GemLights(3).State = 1 And ShotCaptive.State = 1, "the gems from before are back: " & ShowAt & " " & GemLights(3).State & " " & ShotCaptive.State & " " & Bonus2X.State
			PTCheck CartShows = 1, "the crystal in the cart at the back left flashes"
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
			ShowMs = 0 : ModesOn = True : SetPlayerState "mode_ready", 1 : ArrowsShow
			PTCheck ShotHoist.State = 2 And ArrowOne(1) = GemColors(1) And ArrowTwo(1) = GemColors(1) And ModeCalls, "a crystal is ready too, but the hoist flashes only for the cart"
			GemShot 1 : ModeShot 1 : PTCheck RunOn And ModeNow = -1 And ModeReady And Not ModeCalls, "the hoist starts the run, and the crystal waits for it: mode " & ModeNow & ", run " & RunOn
			RunStop : ModesOn = False : GemShot 1
			PTCheck RunOn And RunCart = 1 And RunLast, "the purple run starts, with only the ore cart to hit"
			PTholding = False : PTDrain PTkeep : PTTo "drained", 1000
		Case "drained"
			If Not BallAtPlunger Then Exit Sub
			PTTo "next", 1500
		Case "next"
			PTCheck Not RunOn And CartFull(1) And ShotHoist.State = 2 And ArrowOne(1) = GemColors(1), "a drain ends the run: the purple cart waits at the hoist for the next ball"
			Debug.Print "PT problems " & PTbad : Debug.Print "PT DONE" : PTstate = "done"
	End Select
End Sub
