' Plays the crystal modes with real shots: the gems that switch them on, the white arrows, the starts at the center crystal in their order, with the fork that
' holds the ball, the modes of the left and the right crystal (Resonance is in fork.vbs), and what a drain keeps.
' First it times how long the ball takes from every flowing shot down to the flippers, for the combos.
Dim PTheard : PTheard = False
Dim PTin, PTout, PTcl, PTheld : PTin = False : PTout = False : PTcl = 0 : PTheld = 0       'what the light show did, and how long the ball was held
Dim PTdark, PTbright, PTgi : PTdark = 9 : PTbright = 0 : PTgi = 0      'the general illumination during the light show
Dim PTstate, PTt, PTbad, PTb, PTi, PTpts, PTfrom, PTseen, PTdead, PTpark, PTball, PTlist, PTat, PTwide
PTstate = "lane" : PTt = 0 : PTbad = 0 : PTi = 0 : PTdead = 200000 : PTpark = 0 : PTat = 0 : PTwide = 0
Sub PTCheck(ok, what)
	If ok Then Debug.Print "PT ok " & what Else PTbad = PTbad + 1 : Debug.Print "PT FAIL " & what
End Sub
Sub PTTo(s, ms) : PTstate = s : PTt = GameTime + ms : End Sub
Function PTNum(key) : PTNum = CLng(GetPlayerState(key)) : End Function
Sub PTPut(x, y, vx, vy)
	Set PTb = PTLive
	If PTb Is Nothing Then Exit Sub
	PTb.X = x : PTb.Y = y : PTb.Z = 25 : PTb.VelX = vx : PTb.VelY = vy : PTb.VelZ = 0
	PTb.AngMomX = 0 : PTb.AngMomY = 0 : PTb.AngMomZ = 0
End Sub
Sub PTShoot(i)          'shot numbers as in ModeShot. Once the shot is made, the ball waits in the middle, so that it does not drain
	If i = 7 Or i > 8 Then PTpark = GameTime + 450 Else PTpark = GameTime + 1250
	Select Case i
		Case 0 : PTPut 148, 985, -5, -40
		Case 1 : PTPut 325, 850, -12, -30
		Case 2 : PTPut 350, 462, -32, -32
		Case 3 : PTPut 360, 560, -26, -13
		Case 4 : PTPut 600, 420, -4, -30
		Case 5 : PTPut 795, 620, 10, -34
		Case 6 : PTPut 390, 380, -1, -25
		Case 7 : PTPut 278, 1020, -9, -29
		Case 9 : PTPut 629, 590, 10, -28
		Case 10 : PTPut 684, 610, 10, -28
		Case 11 : PTPut 700, 1060, 25, 0
	End Select
End Sub
Dim PTlow, PThigh : PTlow = 9 : PThigh = -1
Function PTLights       'the arrows that are on, with their colors, without the yellow one of the miner
	Dim i : PTLights = ""
	For i = 0 To 11
		If Arrows(i).State > 0 And ArrowOne(i) <> GREEN And ArrowOne(i) <> MinerColors(0) And ArrowOne(i) <> GemColors(0) And ArrowOne(i) <> GemColors(1) And ArrowOne(i) <> GemColors(2) Then PTLights = PTLights & i & PTColor(ArrowOne(i)) & Arrows(i).State & " "
	Next
	PTLights = Trim(PTLights)
End Function
Function PTColor(c)
	PTColor = "?"
	If c = WHITE Then PTColor = "w"
	If c = TEAL Then PTColor = "t"
	If c = VIOLET Then PTColor = "v"
	If c = BLUE Then PTColor = "b"
	If c = AMBER Then PTColor = "a"
End Function
Sub PTQualify : ModeShot 0 : ModeShot 2 : ModeShot 4 : End Sub
Function PTSpire(n) : PTSpire = Eval("Spire" & n & "_B").State + Eval("Spire" & n & "_M").State + Eval("Spire" & n & "_T").State : End Function
Sub PT
	Dim i, was
	If PTstate = "done" Then Exit Sub
	If GameTime > PTdead Then PTCheck False, "stuck at " & PTstate : PTstate = "end" : PTt = 0
	If glf_gameStarted Then If PTReady Then For i = 0 To 2 : SetPlayerState "cart" & i, 0 : Next      'no cart fills by chance and lights a travel shot
	LoopN = 0                   'no switchback: the left ramp arrow belongs to the crystals here
	If glf_gameStarted Then If PTReady Then If GemN(6) + GemN(7) + GemN(8) > 0 Then For i = 6 To 8 : SetPlayerState "gem_n" & i, 0 : Next : ArrowsShow     'nor a gem at the captive ball or the mill
	If SfxName = "SFX_ModeStart1" Then PTheard = True       'a drip may come right after it
	If ShowAt = 0 Then
		If PTstate = "panel" Then PTgi = GIWarm.State
	Else
		If GIWarm.State < PTdark Then PTdark = GIWarm.State
		If GIWarm.State > PTbright Then PTbright = GIWarm.State
		If ShowGather > 0 And SpireC_T.State > 0.5 And MinerColor = BLUE Then PTin = True
		If ShowGather = 0 And ModeNow >= 0 Then If Eval("Spire" & ModeSpires(ModeNow) & "_T").State > 0.5 And SpireC_B.State < 0.7 And MinerColor = PINK Then PTout = True
	End If
	If PanelUp Then If PanelMessage.Visible Then If PanelMessage.Width > PTwide Then PTwide = PanelMessage.Width
	If PTstate = "drained" Then
		If CLng(GetPlayerState("ball")) = PTball Or Not BallAtPlunger Or GameTime < PTt Then Exit Sub
	ElseIf PTstate <> "end" And Not PTReady Then
		Exit Sub
	End If
	If PTstate = "timing" Then
		If LastShot <> "" Then
			If PTfrom = 0 Then PTfrom = GameTime
			PTseen = PTseen & " " & LastShot & "@" & (GameTime - PTfrom) : LastShot = ""
		End If
		If Not PTLive Is Nothing Then If PTLive.Y < 1600 And GameTime < PTat + 14000 Then Exit Sub
		Debug.Print "PT time from shot " & PTlist(PTi) & " to the flippers: " & (GameTime - PTfrom) & " ms, switches" & PTseen
		PTPut 450, 700, 0, 0 : PTi = PTi + 1 : PTTo "time", 300 : Exit Sub
	End If
	If ForkState = 2 And ForkFor = FORK_MODE Then PTheld = GameTime - ForkAt : PTpark = GameTime + 300
	If GameTime > PTpark And PTstate <> "lane" And PTstate <> "drained" And PTstate <> "again" And PTstate <> "end" Then PTPut 450, 700, 0, 0
	If PTstate = "panel" And PulseAt < 0 Then
		If SpireL_Spill.State < PTlow Then PTlow = SpireL_Spill.State
		If SpireL_Spill.State > PThigh Then PThigh = SpireL_Spill.State
		If SpireC_B.State > 0.7 And SpireC_T.State < 0.3 Then PTcl = PTcl Or 1
		If SpireC_M.State > 0.7 Then PTcl = PTcl Or 2
		If SpireC_T.State > 0.7 And SpireC_B.State < 0.3 Then PTcl = PTcl Or 4
	End If
	If GameTime < PTt Then Exit Sub
	Select Case PTstate
		Case "lane"
			If Not BallAtPlunger Then Exit Sub
			PTlist = Array(0, 2, 3, 4, 5) : PTTo "time", 500 : PTPut 450, 700, 0, 0
		Case "time"
			If PTi > 4 Then
				SetPlayerState "gems_game", 0 : SetPlayerState "qual", 0 : ModesOn = True : ArrowsShow : PTPut 450, 700, 0, 0
				PTCheck PTLights = "", "no white arrows before the first gems: " & PTLights
				GemsGot CRYSTAL_GEMS - 1 : PTCheck PTLights = "", "nor with " & (CRYSTAL_GEMS - 1) & " gems: " & PTLights
				GemsGot 1 : PTCheck PTLights = "0w1 2w1 3w1 4w1 5w1", CRYSTAL_GEMS & " gems light five white arrows, not the hoist: " & PTLights
				ModeShot 1 : PTCheck PTNum("qual") = 0, "the hoist does not count"
				PTCheck Arrows(9).State = 0 And Arrows(10).State = 0, "the gem inserts of the ore cart stay dark without gems"
				PTlist = Array(0, 0, 4, 2) : PTi = 0 : PTTo "white", 0 : Exit Sub
			End If
			LastShot = "" : PTseen = "" : PTfrom = 0 : PTat = GameTime : PTShoot PTlist(PTi) : PTstate = "timing"
		Case "white"
			If PTi = 2 Then PTCheck PTLights = "2w1 3w1 4w1 5w1", "the same shot twice counts once: " & PTLights
			If PTi = 4 Then
				PTCheck PTLights = "6b2" And ScoopLED.State = 2 And ArrowTwo(6) = PINK, "three shots light only the center crystal, blue and pink: " & PTLights
				SetPlayerState "lamp_out", 1 : ArrowsShow : ForkHitAt = 0 : CrystalTarget_Hit
				PTCheck PTLights = "0a2 4a2" And ForkState = 0, "too dark: it is not lit, and nothing starts: " & PTLights
				SetPlayerState "lamp_out", 0 : SetPlayerState "lamp", 0.7 : SetPlayerState "res_hits", 0 : MinerOn = True : ForkHitAt = 0 : CrystalTarget_Hit
				PTCheck ForkState = 0, "nor in a multiball" : MinerOn = False
				ResHit : PTCheck CLng(GetPlayerState("res_hits")) = 0, "hits do not charge the crystal for Resonance now"
				SetPlayerState "res_hits", 9 : PTCheck Not ResReady And ModeCalls, "and if it is charged already, the mode goes first" : SetPlayerState "res_hits", 0
				SetPlayerState "cart1", CART_GEMS : SetPlayerState "order1", 4 : SetPlayerState "cart2", CART_GEMS : SetPlayerState "order2", 3 : ArrowsShow
				PTCheck ArrowOne(1) = GemColors(2) And ArrowTwo(1) = GemColors(2) And ShotHoist.State = 2 And ShotScoop.State = 2, "with two full carts the hoist flashes only in the color of the one that filled first, and the center crystal goes on flashing"
				SetPlayerState "cart1", 0 : SetPlayerState "cart2", 0 : ArrowsShow : ModeShot 1 : ModeShot 5
				PTCheck ModeNow = -1 And ModeReady, "the hoist and the helix start no crystal any more"
				PTlow = 9 : PThigh = -1 : PTTo "panel", 3500 : PTPut 450, 700, 0, 0 : Exit Sub
			End If
			PTShoot PTlist(PTi) : PTi = PTi + 1 : PTTo "white", 1300
		Case "panel"
			PTCheck PTlow < 0.4 And PThigh > 0.9 And PTcl = 7, "light climbs the center crystal, and the left one swells with it: " & Round(PTlow, 2) & " to " & Round(PThigh, 2) & ", " & PTcl
			ModesOn = False : ResShow : ModesOn = True : StartShow
			PTPut 450, 700, 0, 0 : ShowMs = 2400 : PTdark = 9 : PTbright = 0 : CalloutQueue = "" : CalloutEnd = 0 : PTShoot 6 : PTTo "show", 1000
		Case "show"
			PTCheck MinerColor = BLUE Or MinerColor = PINK, "the miner's dots are in it"
			PTCheck ShowAt > 0 And PTheard And ForkState = 2 And ForkBehind = 1 And ForkWaits And glf_BIP = 1, "the light show runs with its sound, the center crystal holds the ball, no other one comes, and the lantern waits: " & PTheard & " " & ForkState
			PTCheck InStr(CalloutQueue, "VO_CrystalStart|") > 0 Or SfxName = "VO_CrystalStart1", "the miner talks: " & SfxName
			PTTo "teal", 5200
		Case "teal"
			PTCheck MinerColor = MinerColors(0) And MinerDot1.State = 0, "and afterwards they are yellow and dark again"
			PTCheck ShowAt = 0 And PTdark < 0.2 And PTbright > 0.6 And Abs(GIWarm.State - PTgi) < 0.15, "the show is over: the GI went from " & Round(PTgi, 2) & " down to " & Round(PTdark, 2) & ", flashed at " & Round(PTbright, 2) & ", now " & Round(GIWarm.State, 2)
			was = 0 : For i = 0 To 5 : If GemFlashAt = 0 And GemLights(i).State <> GemN(i) Then was = was + 1
			Next
			PTCheck was = 0, "the gems show what is lit again, " & was & " do not"
			PTCheck ForkState = 0 And PTheld > 3900 And PTheld < 4900 And GameTime > CalloutEnd And ForkBehind = 0, "and the ball is out again, once the miner has finished: held for " & PTheld & " ms"
			PTCheck PTin And PTout, "the light went into the center crystal first, in blue, and then over to the left one, in pink: " & PTin & " " & PTout
			PTCheck ModeNow = 0 And ModeRunning And PTLights = "0b1 1b1 4b1 5b1", "the target of the center crystal starts the left crystal, without the upper flipper shots: " & PTLights
			PTCheck Bonus2X.State = 2 And PTSpire("L") < 1, "2X flashes, its spire is nearly empty: " & Round(PTSpire("L"), 2)
			PTpts = GetPlayerState("score") : PTi = 0 : PTlist = Array(0, 4, 5) : PTTo "flow", 4000
		Case "flow"
			If PTi = 0 And PanelUp Then PTCheck Not PanelMessage.Visible, "no instructions on the panel"
			If PTi = 3 Then
				PTCheck Not PanelMessage.Visible, "no text for the shots of a mode: " & PanelMessage.Text
				ModeShot 2 : ModeShot 3
				PTCheck PTLights = "1b1" And Bits(Progress(0)) = 3, "three shots made, and the upper flipper shots do nothing: " & PTLights
				PTCheck GetPlayerState("score") >= PTpts + 3 * PTS_MODE, "and paid"
				PTball = CLng(GetPlayerState("ball")) : PTpark = GameTime + 9000 : PTPut 527, 1780, 0, 8 : PTTo "drained", 1000 : Exit Sub
			End If
			PTShoot PTlist(PTi) : PTi = PTi + 1 : PTTo "flow", 1700
		Case "drained"
			PTCheck ModeNow = -1 And Not ModeRunning And Bonus2X.State = 0 And PTSpire("L") = 3, "a drain ends the mode"
			PTTo "again", 0
		Case "again"
			PTCheck PTLights = "0w1 2w1 3w1 4w1 5w1" And Bits(Progress(0)) = 3, "the next ball starts with white arrows and keeps the progress: " & PTLights
			PTPut 450, 700, 0, 0 : ModeShot 0 : ModeShot 2
			PTCheck PTLights = "3w1 4w1 5w1", "no head start, two shots are not enough: " & PTLights
			ModeShot 4 : PTCheck PTLights = "6b2" And NextCrystal = 0, "three light the start again: " & PTLights
			ShowMs = 0 : ModeStart NextCrystal : ModeGo : ShowMs = 2400
			PTCheck ModeNow = 0 And PTLights = "1b1", "the left crystal goes on where it was: " & PTLights
			PTpts = GetPlayerState("score") : PTpark = 0 : PTTo "hoist", 100
		Case "hoist" : PTPut 450, 700, 0, 0 : PTShoot 1 : PTTo "flow2", 1700
		Case "flow2"
			PTCheck ModeNow = -1 And Tier(0) = 1 And Bonus2X.State = 1 And Progress(0) = 0, "the left crystal is done with the fourth shot"
			PTCheck PlayfieldX = 2 And Bonus2X.State = 1, "the playfield is 2X now"
			PTCheck GetPlayerState("score") >= PTpts + PTS_MODE + ModeBonus(0), "and paid"
			PTPut 450, 700, 0, 0 : PTQualify : PTCheck PTLights = "6b2" And NextCrystal = 1, "the right crystal is next: " & PTLights
			PTTo "violet", 3000
		Case "violet"
			PTCheck PTSpire("L") = 3, "the spire is full again" : PTPut 450, 700, 0, 0
			CalloutQueue = "" : CalloutEnd = 0 : SetPlayerState "said_story5", 1 : PTheld = 0 : PTShoot 6 : PTTo "show2", 900
		Case "show2" : PTCheck ShowAt > 0 And ModeNow = 1 And ForkState = 2, "a show for the right crystal too" : PTTo "combo", 2100
		Case "combo"
			PTCheck PTheld > 2200 And PTheld < 2600, "with nothing to say the ball is held for the light show only: " & PTheld & " ms"
			PTCheck ModeNow = 1 And ComboEnd > GameTime + 5500 And PTLights = "0b2 2b2 3b2 4b2 5b2", "the right crystal runs, and its clock since the ball was let go: " & PTLights & ", " & (ComboEnd - GameTime)
			PTpts = GetPlayerState("score") : PTShoot 2 : PTTo "combo2", 1300
		Case "combo2"
			PTCheck Progress(1) = 1 And ComboLong = 2, "the start and the left ramp are a combo" : PTfrom = GameTime : PTTo "late", 0
		Case "late"
			PTPut 450, 700, 0, 0
			If GameTime < PTfrom + COMBO_MS + 500 Then Exit Sub
			PTCheck PTLights = "0b1 2b1 3b1 4b1 5b1", "the clock ran out: " & PTLights
			PTShoot 0 : PTTo "late2", 1500
		Case "late2"
			PTCheck Progress(1) = 1 And ComboLong = 1, "a late shot only starts a new combo"
			PTPut 450, 700, 0, 0 : PTShoot 0 : PTTo "late3", 1500
		Case "late3"
			PTCheck Progress(1) = 2 And ComboLong = 2, "the same shot again is a combo too" : PTpts = GetPlayerState("score")
			PTPut 450, 700, 0, 0 : PTShoot 5 : PTTo "last", 1000
		Case "last"
			PTCheck Tier(1) = 1 And ModeNow = -1 And PlayfieldX = 3 And Bonus3X.State = 1 And Bonus4X.State = 0, "the right crystal is done, 3X"
			PTCheck GetPlayerState("score") >= PTpts + 2 * PTS_MODE * 2 + ModeBonus(1) * 2, "the third shot in a row pays double, at 2X"
			PTCheck PTLights = "", "nothing left to start, the arrows are dark: " & PTLights
			PTPut 450, 700, 0, 0 : PTTo "end", 3000
		Case "end"
			PTCheck PTwide < 1280, "the widest message is " & Round(PTwide) & " of 1280"
			Debug.Print "PT problems " & PTbad : Debug.Print "PT DONE" : PTstate = "done"
	End Select
End Sub
