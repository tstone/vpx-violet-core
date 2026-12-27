' The gems and the mine carts: how gems come, one to a spot, the carts, the hoist, the cart run and its three ways of moving. Then
' with a ball: D-I-G, the ore cart, every gem shot once, and what carries over from ball to ball.
Dim PTsound, PTsounds : PTsound = 0 : PTsounds = 0
Dim PTscore, PTwant : PTscore = 0 : PTwant = 0
Dim PTfills, PTk : PTfills = 0 : PTk = 0
Dim PTover : PTover = 0
Dim PTstate, PTt, PTbad, PTb, PTn, PTi, PTdead, PTpts, PTwas, PTcol
PTstate = "deal" : PTt = 0 : PTbad = 0 : PTn = 0 : PTdead = 60000
Sub PTCheck(ok, what)
	If ok Then Debug.Print "PT ok " & what Else PTbad = PTbad + 1 : Debug.Print "PT FAIL " & what
End Sub
Sub PTPut(x, y, vx, vy)
	Set PTb = PTLive
	PTb.X = x : PTb.Y = y : PTb.Z = 25 : PTb.VelX = vx : PTb.VelY = vy : PTb.VelZ = 0
	PTb.AngMomX = 0 : PTb.AngMomY = 0 : PTb.AngMomZ = 0
End Sub
Sub PTClear             'no gems, empty carts, nothing shipped
	Dim i
	For i = 0 To GEM_SPOTS - 1 : SetPlayerState "gem_n" & i, 0 : SetPlayerState "gem_color" & i, 0 : Next
	For i = 0 To 2 : SetPlayerState "cart" & i, 0 : SetPlayerState "ship" & i, 0 : SetPlayerState "travel" & i, 0 : SetPlayerState "order" & i, 0 : Next
	SetPlayerState "ships", 0 : SetPlayerState "orders", 0 : SetPlayerState "gem_hits", 0
	GemFlashAt = 0 : GemNew = 0 : GemsShow
End Sub
Sub PTGem(color, n)     'collects a gem of a color at the left ramp, which is never a travel shot here, without a ball
	SetPlayerState "gem_n2", n : SetPlayerState "gem_color2", color : GemShot 2
End Sub
Sub PTShot(i)           'a shot that only travels or ships: no gem on it
	Dim k : For k = 0 To GEM_SPOTS - 1 : SetPlayerState "gem_n" & k, 0 : Next
	GemShot i
End Sub
Sub PTFill(color)       'fills a cart
	Dim k : For k = 1 To CART_GEMS - CartGems(color) : PTGem color, 1 : Next
End Sub
Function PTNum(key) : PTNum = CLng(GetPlayerState(key)) : End Function
Sub PTTo(s, ms) : PTstate = s : PTt = GameTime + ms : PTdead = PTt + 20000 : End Sub
Function PTCarts        'the cart inserts that are on, as 3 digits, and which flash
	Dim c, i, n, f : PTCarts = ""
	For c = 0 To 2
		n = 0 : f = ""
		For i = 0 To 5
			If CartLights(c * 6 + i).State = 1 Then n = n + 1
			If CartLights(c * 6 + i).State = 2 Then n = n + 1 : f = "f"
		Next
		PTCarts = PTCarts & n & f
	Next
End Function
Sub PTShoot(i)          'the same shots as in switches.vbs
	Select Case i
		Case 0 : PTPut 148, 985, -5, -40
		Case 1 : PTPut 325, 850, -12, -30
		Case 2 : PTPut 350, 462, -32, -32
		Case 3 : PTPut 360, 560, -26, -13
		Case 4 : PTPut 600, 420, -4, -30
		Case 5 : PTPut 795, 620, 10, -34
	End Select
End Sub
Sub PT
	Dim i, k, n, seen(2), sizes(3)
	If PTstate = "done" Then Exit Sub
	If SfxCount <> PTsound Then
		PTsound = SfxCount
		If Left(SfxName, 7) = "SFX_Gem" And SfxName <> "SFX_GemSet1" Then PTsounds = PTsounds + 1
		If SfxName = "SFX_GemSet1" Then PTfills = PTfills + 1
	End If
	If GameTime > PTdead Then PTCheck False, "stuck at " & PTstate : PTstate = "end" : PTt = 0
	If Not PTReady And PTstate <> "next" And PTstate <> "end" Then Exit Sub
	If PTstate = "late" Then PTPut 450, 900, 0, 0                  'the ball waits, so that it cannot drain or hit the rubber
	If GameTime < PTt Then Exit Sub
	Select Case PTstate
		Case "deal"
			PTClear : SetPlayerState "lamp", 0.7 : SetPlayerState "lamp_out", 0
			GemsDeal 3 : PTCheck GemsLit = 3, "3 gems: " & GemsLit
			GemsDeal 30 : n = 0 : For i = 0 To GEM_SPOTS - 1 : If GemN(i) = 1 Then n = n + 1
			Next
			PTCheck GemsLit = GEM_SPOTS And n = GEM_SPOTS, "one gem on every spot, the captive ball and the ore cart too, and then the playfield is full: " & GemsLit
			GemFlashAt = 0 : GemsShow : n = 0 : For i = 0 To 5 : If GemLights(i).State = 1 Then n = n + 1
			Next
			PTCheck n = 6, "gems are lit steady, none flashes"
			For i = 0 To GEM_SPOTS - 1 : SetPlayerState "gem_n" & i, 1 : SetPlayerState "gem_color" & i, i Mod 3 : Next
			GemsDeal GEM_SPOTS : k = 0 : For i = 0 To GEM_SPOTS - 1 : If GemN(i) = 1 And GemColor(i) = i Mod 3 Then k = k + 1
			Next
			PTCheck k = GEM_SPOTS, "a full playfield gets no more gems, and they keep their colors"
			For k = 1 To 600
				For i = 0 To GEM_SPOTS - 1 : SetPlayerState "gem_n" & i, 0 : Next
				GemsDeal 1
				For i = 0 To GEM_SPOTS - 1 : If GemN(i) = 1 Then seen(GemColor(i)) = seen(GemColor(i)) + 1
				Next
			Next
			PTCheck seen(0) > 150 And seen(1) > 150 And seen(2) > 150, "teal, purple and cobalt at random: " & seen(0) & ", " & seen(1) & ", " & seen(2)
			For i = 0 To GEM_SPOTS - 1 : SetPlayerState "gem_n" & i, 0 : Next
			SetPlayerState "lamp", 1 : PTCheck GemsEvery = GEMS_FAST, "a full lantern: a gem every " & GemsEvery & " hits"
			SetPlayerState "lamp", 0.7 : PTCheck GemsEvery = 8, "at the start: every " & GemsEvery
			SetPlayerState "lamp", 0.1 : PTCheck GemsEvery = GEMS_SLOW - 1, "a tenth: every " & GemsEvery
			SetPlayerState "lamp", 1 : SetPlayerState "gem_hits", 0
			For k = 1 To GEMS_FAST - 1 : HitScore 0 : Next
			PTCheck GemsLit = 0, "no gem after " & (GEMS_FAST - 1) & " hits"
			HitScore 0 : PTCheck GemsLit = 1 And PTNum("gem_hits") = 0, "one after " & GEMS_FAST
			SetPlayerState "lamp", 0 : SetPlayerState "lamp_out", 1 : For i = 0 To GEM_SPOTS - 1 : SetPlayerState "gem_n" & i, 0 : Next
			GemsDeal 3 : For k = 1 To 20 : HitScore 0 : Next
			PTCheck GemsLit = 0, "too dark: no gems at all"
			For k = 1 To 6 : LampCharge : Next
			PTCheck Not LampOut And GemsLit = 1, "with the lantern back at 10% there is one at once"
			SetPlayerState "lamp", 0.7 : SetPlayerState "gem_hits", -1000
			PTCheck Trim(PanelCart.Text) = "" And Not PanelGemOn(0).Visible And Not PanelGemOff(0).Visible, "the panel shows no gem count: [" & PanelCart.Text & "] " & PanelGemOn(0).Visible & PanelGemOff(0).Visible & " up " & PanelUp
			ShowMs = 2400 : k = ArrowOne(0) : GemCheer 0, 1, CHEER_MS
			PTCheck CheerAt > 0 And CheerCart = 1 And ShowAt = 0 And ArrowOne(0) = k, "a first gem flashes only the mine carts, not the playfield"
			PTTo "cheered", CHEER_MS + 300
		Case "cheered"
			PTCheck CheerAt = 0 And CartLights(0).State = 0 And CartLights(17).State = 0, "then the carts are back as the game has them: empty, dark"
			ShowMs = 0 : PTClear : SetPlayerState "lamp", 0.7 : GemFlashes = 2
			SetPlayerState "gem_n6", 1 : SetPlayerState "gem_color6", 1 : GemNew = CLng(2 ^ 6) : GemsDealt : PTTo "blink", GEM_BLINK_MS * 3 / 4
		Case "blink"
			PTCheck GemFlashAt > 0 And ShotCaptive.State = 0, "a new gem at the captive ball blinks too: " & ShotCaptive.State
			PTTo "blinked", GEM_BLINK_MS * 2
		Case "blinked"
			PTCheck GemFlashAt = 0 And ShotCaptive.State = 1 And ArrowOne(7) = GemColors(1), "and then it stays lit: " & ShotCaptive.State
			GemFlashes = 0 : PTClear : PTTo "combo", 0
		Case "combo"            'three gems within COMBO_GEMS_MS, then the switchback
			GemOneAt = 0 : GemTwoAt = 0
			PTpts = GetPlayerState("score") : PTGem 0, 1 : k = GetPlayerState("score") - PTpts
			PTGem 1, 1 : PTCheck GemTwoAt > 0, "two gems are no gem combo yet"
			PTpts = GetPlayerState("score") : PTGem 2, 1
			PTCheck GemTwoAt = 0 And GetPlayerState("score") - PTpts = k + WithX(PTS_GEM_COMBO), "the third within " & COMBO_GEMS_MS & " ms is a gem combo: " & (GetPlayerState("score") - PTpts - k)
			GemTwoAt = GameTime - COMBO_GEMS_MS - 10 : GemOneAt = GameTime : PTGem 0, 1
			PTCheck GemTwoAt > 0, "not when the first of the three was too long ago"
			GemSoundEnd = GameTime + 500 : PTk = SfxCount : LoopN = 0 : LoopShot : ArrowsShow
			PTCheck SfxCount = PTk, "no switchback sparkle while a gem's sound plays: " & SfxName
			GemSoundEnd = 0 : LoopN = 0 : LoopShot : ArrowsShow : PTCheck SfxName = "SFX_Switchback1", "with the switchback sparkle: " & SfxName
			PTCheck LoopN = 1 And Arrows(2).State = 2 And ArrowOne(2) = GREEN And Arrows(2).BlinkInterval = LOOP_BLINK(1), "the first left ramp: its arrow flashes slowly, green: " & Arrows(2).State & " " & Arrows(2).BlinkInterval
			PTpts = GetPlayerState("score") : LoopShot : ArrowsShow
			PTCheck LoopN = 2 And GetPlayerState("score") - PTpts = WithX(LOOP_PTS(2)) And Arrows(2).BlinkInterval = LOOP_BLINK(2), "the second pays and flashes faster: " & Arrows(2).BlinkInterval
			LoopShot : LoopShot : PTpts = GetPlayerState("score") : LoopShot
			PTCheck LoopN = 5 And GetPlayerState("score") - PTpts = WithX(LOOP_PTS(5)), "the fifth pays the most: " & LoopN
			PTpts = GetPlayerState("score") : LoopShot : LoopShot : ArrowsShow
			PTCheck LoopN = 7 And GetPlayerState("score") - PTpts = 2 * WithX(LOOP_PTS(5)) And Arrows(2).State = 2 And Arrows(2).BlinkInterval = LOOP_BLINK(5), "and so do the sixth and seventh, with the arrow still flashing: " & LoopN
			LoopUntil = GameTime - 1 : LoopTick : ArrowsShow
			PTCheck LoopN = 0 And Arrows(2).BlinkInterval = 220, "and it stops after " & LOOP_MS & " ms without a loop"
			PTClear : PTTo "carts", 0
		Case "carts"
			PTClear : SetPlayerState "gem_hits", -1000
			GemOneAt = 0 : GemTwoAt = 0 : PTpts = GetPlayerState("score") : PTGem 0, 1     'no gem combo in the way
			PTCheck CartGems(0) = 1 And GetPlayerState("score") = PTpts + PTS_GEM And PTNum("gems_ball") >= 1, "a teal gem goes into the teal cart and pays " & PTS_GEM
			PTCheck GemsLit = 1, "and with none left, a new one is there at once"
			PTGem 0, 1 : PTwas = SfxName : PTGem 2, 1 : PTwas = PTwas & " " & SfxName : PTGem 1, 1 : PTwas = PTwas & " " & SfxName
			PTCheck PTwas = "SFX_Gem1 SFX_Gem3 SFX_Gem2", "every color has its own sparkle, teal, cobalt and purple: " & PTwas
			SetPlayerState "cart0", 1 : SetPlayerState "cart1", 0 : SetPlayerState "cart2", 0
			PTGem 1, 1 : PTGem 1, 1 : PTCheck CartGems(1) = 2, "two purple gems put two in the purple cart"
			PTCheck PTCarts = "120", "the pyramids show it: " & PTCarts
			SetPlayerState "gem_n7", 1 : SetPlayerState "gem_color7", 2 : GemsShow
			PTCheck ArrowOne(9) = GemColors(2) And ArrowTwo(9) = GemColors(2) And ShotWheelL.State > 0, "a cobalt gem at the left wheel of the ore cart lights its gem insert in cobalt only: " & ArrowOne(9) & " " & ArrowTwo(9) & " " & ShotWheelL.State
			PTpts = CartGems(2) : OreHit 0 : PTCheck CartGems(2) = PTpts + 1 And GemN(7) = 0, "a hit on the wheel collects it"
			SetPlayerState "cart2", PTpts : SetPlayerState "gem_n6", 1 : SetPlayerState "gem_color6", 0 : GemsShow
			PTCheck ArrowOne(7) = GemColors(0) And ShotCaptive.State = 1, "a teal gem at the captive ball is lit steady there"
			For i = 0 To GEM_SPOTS - 1 : SetPlayerState "gem_n" & i, 0 : Next
			SetPlayerState "gem_n2", 1 : GemsShow
			PTFill 0 : PTCheck CartFull(0) And PTCarts = "6f20", "six fill the teal cart, which flashes: " & PTCarts
			PTCheck InStr(CalloutQueue, "VO_CartFull|-1|") > 0, "with the teal cart's callout: " & CalloutQueue
			CalloutQueue = "" : MinerOn = True : PTFill 1 : MinerOn = False
			PTCheck CartFull(1) And InStr(CalloutQueue, "VO_CartFull") = 0 And CLng(GetPlayerState("cart_call")) = 1, "a cart that fills in a multiball waits with its callout: " & CalloutQueue
			MusicLive = True : OnMinerEnded Null : SetPlayerState "lamp_out", 1 : CartCallDue
			PTCheck InStr(CalloutQueue, "VO_CartFull") = 0, "nor while the lantern is out" : SetPlayerState "lamp_out", 0 : ModeRunning = True : CartCallDue
			PTCheck InStr(CalloutQueue, "VO_CartFull") = 0, "nor during a crystal mode" : ModeRunning = False : CartCallDue
			PTCheck InStr(CalloutQueue, "VO_CartFull|-1|") > 0 And CLng(GetPlayerState("cart_call")) = 0, "and the cart that goes next is called out when it is over: " & CalloutQueue
			SetPlayerState "cart1", 0 : SetPlayerState "order1", 0 : CalloutQueue = "" : CartsShow
			PTCheck ShotHoist.State = 2 And ShotHoist.BlinkInterval = 90 And ArrowOne(1) = GemColors(0), "the hoist flashes teal, fast"
			PTClear : SetPlayerState "cart0", 5 : SetPlayerState "gem_hits", -1000
			For Each i In Array(0, 3, 6) : SetPlayerState "gem_n" & i, 1 : SetPlayerState "gem_color" & i, 0 : Next
			For Each i In Array(4, 8) : SetPlayerState "gem_n" & i, 1 : SetPlayerState "gem_color" & i, 1 : Next
			GemsShow : PTGem 0, 1
			PTCheck CartFull(0) And GemN(0) + GemN(3) + GemN(6) = 0 And ShotCaptive.State = 0, "a full teal cart takes the other teal gems off the playfield: " & GemN(0) & GemN(3) & GemN(6) & " " & ShotCaptive.State
			PTCheck GemN(4) = 1 And GemN(8) = 1 And GemsLit = 2, "and leaves the purple ones: " & GemsLit
			n = 0 : For k = 1 To 200
				For i = 0 To GEM_SPOTS - 1 : SetPlayerState "gem_n" & i, 0 : Next
				GemsDeal 1 : For i = 0 To GEM_SPOTS - 1 : If GemN(i) = 1 Then seen(GemColor(i)) = seen(GemColor(i)) + 1
				Next
			Next
			PTCheck seen(0) = 0 And seen(1) > 60 And seen(2) > 60, "new gems only come for carts that are not full: " & seen(0) & ", " & seen(1) & ", " & seen(2)
			For i = 0 To GEM_SPOTS - 1 : SetPlayerState "gem_n" & i, 0 : Next
			SetPlayerState "cart1", 6 : SetPlayerState "cart2", 6 : GemsDeal 3 : PTCheck GemsLit = 0, "none when all three carts are full"
			SetPlayerState "cart2", 0 : GemsDeal 1 : PTCheck GemsLit = 1, "and again when one has shipped"
			For i = 0 To GEM_SPOTS - 1 : SetPlayerState "gem_n" & i, 0 : Next
			SetPlayerState "cart1", 0 : SetPlayerState "gem_n4", 1 : SetPlayerState "gem_color4", 1 : CalloutQueue = "" : GemsShow : CartsShow
			MinerOn = True : ArrowsShow : GemShot 1
			PTCheck Not RunOn And ShotHoist.State <> 2, "the hoist waits while a multiball runs" : MinerOn = False
			SetPlayerState "ship0", 1 : SetPlayerState "gem_n3", 1 : SetPlayerState "gem_color3", 1 : SetPlayerState "gem_n6", 1 : SetPlayerState "gem_color6", 2 : GemsShow
			GemShot 1 : PTCheck RunOn And RunCart = 0 And RunShot = 0 And TravelNeed(0) = 2, "the hoist starts the teal cart's second run: two shots, from the left orbit"
			PTCheck GemLights(3).State = 0 And ShotCaptive.State = 0 And ShotHoist.State = 0 And ShotLeftOrbit.State = 2 And ShotLeftOrbit.BlinkInterval = 90 And ArrowOne(0) = GemColors(0), "only its shot is lit, the gems are dark"
			n = CartGems(1) : GemShot 3 : PTCheck GemN(3) = 1 And CartGems(1) = n And TravelMade(0) = 0, "a gem cannot be collected, and another shot does not count"
			SetPlayerState "gem_hits", 100 : k = GemsLit : HitScore 0 : PTCheck GemsLit = k, "and no new ones come" : SetPlayerState "gem_hits", -1000
			PTn = 0 : For i = 1 To 6 : RunNext = 0 : RunTick : PTn = PTn * 10 + RunShot : Next
			PTCheck PTn = 324542, "teal goes left to right and back: " & PTn
			PTpts = GetPlayerState("score") : GemShot 4
			PTCheck TravelMade(0) = 1 And RunOn And RunShot = -1 And RunLast And ShotWheelL.State = 2 And ShotWheelR.State = 2 And ShotLeftRamp.State = 0 And GetPlayerState("score") = PTpts + PTS_RUN, "the shot that was lit a moment ago still counts and pays " & PTS_RUN & ", and only the ore cart is left: " & RunShot
			PTCheck InStr(CalloutQueue, "VO_RunShot|-2|") + InStr(CalloutQueue, "VO_RunShot|-3|") > 0, "one to go: " & CalloutQueue
			RunStop : GemsShow : PTCheck Not RunOn And CartFull(0) And TravelMade(0) = 1 And GemLights(3).State = 1 And ShotCaptive.State = 1, "a drain ends it: the cart stays full with the shot it made, and the gems are back"
			SetPlayerState "ship1", 1 : SetPlayerState "ship2", 1 : RunBegin 1 : PTn = RunShot : For i = 1 To 5 : RunNext = 0 : RunTick : PTn = PTn * 10 + RunShot : Next
			PTCheck PTn = 423504, "purple goes top to bottom, from side to side, and from the top again: " & PTn
			RunStop : RunBegin 2 : k = 0
			For i = 1 To 60 : n = RunShot : RunNext = 0 : RunTick : If RunShot = n Or RunShot = 1 Or RunShot > 5 Then k = k + 1
			Next
			PTCheck k = 0, "cobalt jumps, never to where it was, and never to the hoist"
			RunStop : SetPlayerState "travel0", 0 : SetPlayerState "ship0", 0 : SetPlayerState "ship1", 0 : SetPlayerState "ship2", 0
			PTpts = GetPlayerState("score") : CartShip 0
			PTCheck CartGems(0) = 0 And PTNum("ship0") = 1 And PTNum("ships") = 1 And PTNum("ships_ball") = 1 And GetPlayerState("score") = PTpts + PTS_SHIP, "shipping empties the cart and pays " & PTS_SHIP
			PTCheck ShipGlow > 0, "and the cart at the back left glows teal"
			PTCheck PTNum("extra_balls") = 1, "the first cart that ships gives an extra ball"
			CartShip 0 : PTCheck PTNum("extra_balls") = 1, "and only the first one"
			SetPlayerState "ship0", 1 : SetPlayerState "ships", 1 : SetPlayerState "ships_ball", 1 : SetPlayerState "extra_balls", 0 : ShootAgainRest
			PTFill 2 : PTFill 1 : PTCheck HoistCart = 2, "of two full carts, the one that filled first goes first"
			ArrowsShow : PTCheck ArrowOne(1) = GemColors(2) And ArrowTwo(1) = GemColors(2) And PTCarts = "06f6f", "and the hoist flashes only in its color: " & PTCarts
			ShipGlow = 0
			SetPlayerState "tier0", 1 : BonusShow
			PTCheck PlayfieldX = 2 And Bonus2X.State = 1 And Bonus3X.State = 0, "a crystal that is done makes the playfield 2X"
			PTpts = GetPlayerState("score") : AddScore 1000 : PTCheck GetPlayerState("score") = PTpts + 2000, "and everything scores double"
			SetPlayerState "tier0", 0 : BonusShow
			PTClear : MessageQueue = "" : PTsound = SfxCount : PTsounds = 0 : PTfills = 0 : SetPlayerState "gem_hits", -1000
			PTi = 0 : PTTo "dig", 0
		Case "dig"              'a ball at D, then I, then G
			If PTi = 3 Then PTTo "bank", 0 : Exit Sub
			PTPut DigTargets(PTi).X + 45, DigTargets(PTi).Y + 8, -22, -4 : PTTo "dug", 350
		Case "dug"
			PTCheck DigDown(PTi), "target " & Mid("DIG", PTi + 1, 1) & " goes down"
			If PTi < 2 Then PTCheck DigLights(PTi).State = 0 And DigLights(PTi + 1).State = 1 And DigTargets(PTi).IsDropped, "and its letter goes dark"
			PTi = PTi + 1 : PTstate = "dig"
		Case "bank"
			PTCheck GemsLit = 3, "D-I-G gives 3 gems: " & GemsLit
			PTPut 450, 700, 0, 0 : PTpts = GetPlayerState("score") : PTTo "open", 900
		Case "open"             'the bank waits for a ball at the rubber behind it
			PTCheck DigTargets(0).IsDropped And DigTargets(1).IsDropped And DigTargets(2).IsDropped And DigG.State = 2, "the bank stays down and its letters flash"
			PTCheck GetPlayerState("score") = PTpts And GemsLit = 3, "no bonus without a hit"
			PTPut 260, 1130, -20, -3 : PTTo "rubber", 250
		Case "rubber"
			PTCheck GetPlayerState("score") = PTpts + PTS_DIG_RUBBER And GemsLit = 3 + GEMS_RUBBER, "the rubber behind it gives a gem: " & GemsLit
			PTPut 94, 1100, 0, 0 : PTTo "over", 40
		Case "over"             'a ball in the way
			PTPut 94, 1100, 0, 0 : PTover = PTover + 1 : PTt = GameTime + 20
			If PTover < 50 Then Exit Sub
			PTCheck DigTargets(1).IsDropped, "the bank waits for a ball that lies on it"
			PTPut 450, 700, 0, 0 : PTTo "up", 300
		Case "up"
			PTCheck Not (DigTargets(0).IsDropped Or DigTargets(1).IsDropped Or DigTargets(2).IsDropped Or DigDown(0) Or DigDown(1) Or DigDown(2)), "the bank is back up"
			PTCheck DigD.State + DigI.State + DigG.State = 3, "and its letters are lit"
			PTPut 450, 700, 0, 0 : PTpts = GetPlayerState("score") : DigTargets(0).IsDropped = True : DigTargets(1).IsDropped = True : DigHit 0 : DigHit 1
			PTwas = GemsLit : zCol_Rubber_Band012_Hit
			PTCheck GetPlayerState("score") = PTpts + 2 * PTS_TARGET And GemsLit = PTwas, "with one target up the rubber gives nothing"
			DigTargets(2).IsDropped = True : DigHit 2 : PTTo "late", DIG_OPEN_MS - 400
		Case "late"
			PTCheck DigTargets(1).IsDropped And DigI.State = 2 And DigI.BlinkInterval = 100, "the letters hurry at the end" & ", " & DigI.State & " " & DigI.BlinkInterval & " " & (DigUntil - GameTime)
			PTPut 450, 700, 0, 0 : PTTo "shut", 700
		Case "shut"
			PTwas = GemsLit : PTpts = GetPlayerState("score") : zCol_Rubber_Band012_Hit
			PTCheck Not DigTargets(1).IsDropped And DigI.State = 1 And GetPlayerState("score") = PTpts And GemsLit = PTwas, "too late: the bank is up, and no bonus"
			PTPut 450, 700, 0, 0 : OreMask = 0 : OreHit 0 : OreHit 1 : PTwas = GemsLit : PTTo "dumped", 1700
		Case "dumped"
			PTCheck GemsLit = PTwas, "and gives no gems: " & GemsLit
			PTClear : SetPlayerState "gem_hits", -1000
			For i = 0 To 5 : SetPlayerState "gem_n" & i, 1 : SetPlayerState "gem_color" & i, i Mod 3 : Next
			GemsShow : PTsounds = 0 : PTfills = 0 : PTi = 0 : PTTo "shoot", 0      'then every gem once
		Case "shoot"
			If PTi = 6 Then PTTo "carry", 0 : Exit Sub
			If PTi = 5 Then SetPlayerState "gem_n0", 1 : GemsShow             'so that the last one does not bring a new one, maybe on the same shot
			PTcol = GemColor(PTi) : PTpts = CartGems(PTcol) : PTShoot PTi : PTTo "shot", 0
		Case "shot"             'go on as soon as it is collected: a loose ball drains
			If CartGems(PTcol) = PTpts And PTdead - GameTime > 16500 Then Exit Sub
			PTTo "collected", 1200
		Case "collected"
			PTCheck CartGems(PTcol) = PTpts + 1 And GemN(PTi) = 0, "gem " & PTi & " collected into cart " & PTcol & ": " & CartGems(PTcol)
			PTCheck GemLights(PTi).State = 0, "and its insert is dark"
			PTi = PTi + 1 : PTstate = "shoot"
		Case "carry"
			PTCheck PTsounds = 6 And PTfills = 0, "the sparkle played " & PTsounds & " times, the spell of a full cart " & PTfills
			PTCheck PTCarts = "222", "two gems in every cart: " & PTCarts
			GemShot 0
			For i = 0 To GEM_SPOTS - 1 : SetPlayerState "gem_n" & i, 0 : Next
			SetPlayerState "gem_n1", 1 : SetPlayerState "gem_color1", 1 : SetPlayerState "gem_n4", 1 : SetPlayerState "gem_color4", 2 : GemsShow
			SetPlayerState "ship0", 1 : PTFill 0 : SetPlayerState "travel0", 1       'a full teal cart that made one shot of its second run
			DigHit 1 : DigTargets(1).IsDropped = True
			SetPlayerState "ships_ball", 1 : SetPlayerState "tier1", 1
			SetPlayerState "extra_balls", 1
			PTn = GetPlayerState("ball") : PTscore = GetPlayerState("score")
			PTwant = (PTNum("gems_ball") * PTS_BONUS + PTS_BONUS_SHIP) * 2 : PTPut 527, 1780, 0, 8 : PTTo "next", 1000
		Case "next"
			If Not BallAtPlunger Then SetLights GemLights, 0 : SetLights CartLights, 0 : Exit Sub       'so that only the new ball can light them
			Debug.Print "PT -- at the plunger: target down " & DigTargets(1).IsDropped & ", counted " & DigDown(1) : PTTo "carried", 1000
		Case "carried"
			PTCheck GemN(1) = 1 And GemN(4) = 1 And GemColor(1) = 1 And GemColor(4) = 2 And GemLights(1).State = 1 And GemLights(4).State = 1, "gems and their colors carry over to the next ball"
			PTCheck TravelMade(0) = 1 And CartFull(0) And PTCarts = "6f22", "and so do the carts and the shots of a run: " & PTCarts
			PTCheck PTwant > 0 And GetPlayerState("score") = PTscore + PTwant, "bonus " & (GetPlayerState("score") - PTscore) & " at 2X, wanted " & PTwant
			PTCheck GetPlayerState("ball") = PTn And PTNum("extra_balls") = 0 And ShootAgain.State = 0, "the extra ball is played: ball " & PTn & ", then " & GetPlayerState("ball") & ", extra balls " & PTNum("extra_balls") & ", light " & ShootAgain.State
			PTCheck PlayfieldX = 2 And Bonus2X.State = 1 And PTNum("gems_ball") = 0 And PTNum("ships_ball") = 0, "the multiplier stays, the gems and carts of the ball start at 0"
			PTCheck Not DigTargets(1).IsDropped And Not DigDown(1), "the bank starts the ball standing: target down " & DigTargets(1).IsDropped & ", counted " & DigDown(1)
			PTstate = "end"
		Case "end"
			Debug.Print "PT problems " & PTbad : Debug.Print "PT DONE" : PTstate = "done"
	End Select
End Sub
