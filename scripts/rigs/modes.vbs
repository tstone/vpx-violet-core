' Plays the crystal modes with real shots: the white arrows, the three starts, tier 1 of every crystal, and what a drain keeps.
' First it times how long the ball takes from every flowing shot down to the flippers, for the combos.
Dim PTheard : PTheard = False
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
Function PTLights       'the arrows that are on, with their colors, without the green ones of the stamp mill and the yellow one of the miner
	Dim i : PTLights = ""
	For i = 0 To 11
		If Arrows(i).State > 0 And ArrowOne(i) <> GREEN And ArrowOne(i) <> GemColors(0) Then PTLights = PTLights & i & PTColor(ArrowOne(i)) & Arrows(i).State & " "
	Next
	PTLights = Trim(PTLights)
End Function
Function PTColor(c)
	PTColor = "?"
	If c = WHITE Then PTColor = "w"
	If c = TEAL Then PTColor = "t"
	If c = VIOLET Then PTColor = "v"
	If c = COBALT Then PTColor = "c"
	If c = AMBER Then PTColor = "a"
End Function
Sub PTQualify : ModeShot 0 : ModeShot 2 : ModeShot 4 : End Sub
Function PTSpire(n) : PTSpire = Eval("Spire" & n & "_B").State + Eval("Spire" & n & "_M").State + Eval("Spire" & n & "_T").State : End Function
Sub PT
	Dim i, was
	If PTstate = "done" Then Exit Sub
	If GameTime > PTdead Then PTCheck False, "stuck at " & PTstate : PTstate = "end" : PTt = 0
	If SfxName = "SFX_ModeStart1" Then PTheard = True       'a drip may come right after it
	If ShowAt = 0 Then
		If PTstate = "panel" Then PTgi = GIWarm.State
	Else
		If GIWarm.State < PTdark Then PTdark = GIWarm.State
		If GIWarm.State > PTbright Then PTbright = GIWarm.State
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
	If GameTime > PTpark And PTstate <> "lane" And PTstate <> "drained" And PTstate <> "again" And PTstate <> "strike" And PTstate <> "mill" And PTstate <> "end" Then PTPut 450, 700, 0, 0
	If GameTime < PTt Then Exit Sub
	Select Case PTstate
		Case "lane"
			If Not BallAtPlunger Then Exit Sub
			PTlist = Array(0, 2, 3, 4, 5) : PTTo "time", 500 : PTPut 450, 700, 0, 0
		Case "time"
			If PTi > 4 Then
				PTCheck PTNum("mode_free") = 2, "a head start of two shots" : SetPlayerState "mode_free", 0
				ModesOn = True : ArrowsShow : PTPut 450, 700, 0, 0
				PTCheck PTLights = "0w1 1w1 2w1 3w1 4w1 5w1", "six white arrows: " & PTLights
				PTCheck ArrowOne(9) = GREEN And ArrowOne(10) = GREEN And Arrows(9).State = 1 And Arrows(10).State = 1 And PS_Light(0) = 2 And PS_Light(1) = 2, "the stamp mill is green"
				PTlist = Array(0, 0, 4, 2) : PTi = 0 : PTTo "white", 0 : Exit Sub
			End If
			LastShot = "" : PTseen = "" : PTfrom = 0 : PTat = GameTime : PTShoot PTlist(PTi) : PTstate = "timing"
		Case "white"
			If PTi = 2 Then PTCheck PTLights = "1w1 2w1 3w1 4w1 5w1", "the same shot twice counts once: " & PTLights
			If PTi = 4 Then
				PTCheck PTLights = "1t2 5v2 6c2" And ScoopLED.State = 2, "three shots light the starts: " & PTLights
				SetPlayerState "lamp_out", 1 : ArrowsShow : PTCheck PTLights = "0a2 4a2", "too dark, none of them: " & PTLights
				ModeShot 1 : PTCheck ModeNow = -1, "and nothing starts"
				SetPlayerState "lamp_out", 0 : SetPlayerState "extra_lit", 1 : ArrowsShow
				PTCheck ArrowOne(1) = TEAL And ArrowTwo(1) = COBALT And ShotHoist.State = 1, "the extra ball takes turns with the teal start"
				SetPlayerState "extra_lit", 0 : SetPlayerState "lamp", 0.7 : ArrowsShow : PTTo "panel", 3500 : PTPut 450, 700, 0, 0 : Exit Sub
			End If
			PTShoot PTlist(PTi) : PTi = PTi + 1 : PTTo "white", 1300
		Case "panel"
			PTPut 450, 700, 0, 0 : ShowMs = 2400 : PTdark = 9 : PTbright = 0 : PTShoot 1 : PTTo "show", 1000
		Case "show"
			PTCheck MinerColor = TEAL, "the miner's dots are in it, in teal"
			PTCheck ShowAt > 0 And PTheard And LiftState = 1, "the light show runs with its sound, and the hoist holds the ball: " & PTheard & " " & LiftState
			PTpark = GameTime + 2600 : PTTo "teal", 3000
		Case "teal"
			PTCheck MinerColor = GemColors(0) And MinerDot1.State = 0, "and afterwards they are yellow and dark again"
			PTCheck ShowAt = 0 And PTdark < 0.2 And PTbright > 0.6 And Abs(GIWarm.State - PTgi) < 0.15, "the show is over: the GI went from " & Round(PTgi, 2) & " down to " & Round(PTdark, 2) & ", flashed at " & Round(PTbright, 2) & ", now " & Round(GIWarm.State, 2)
			was = 0 : For i = 0 To 5 : If GemLights(i).State <> Abs(GemIsLit(i)) Then was = was + 1
			Next
			PTCheck was = 0, "the gems show what is lit again, " & was & " do not"
			PTCheck ModeNow = 0 And ModeRunning And PTLights = "0t1 1t1 4t1 5t1", "the hoist starts teal, without the upper flipper shots: " & PTLights
			PTCheck ModeTeal1.State = 2 And PTSpire("L") < 1, "its tier flashes, its spire is nearly empty: " & Round(PTSpire("L"), 2)
			PTpts = GetPlayerState("score") : PTi = 0 : PTlist = Array(0, 4, 5) : PTTo "flow", 4000
		Case "flow"
			If PTi = 0 And PanelUp Then PTCheck Not PanelMessage.Visible, "no instructions on the panel"
			If PTi = 3 Then
				PTCheck Not PanelMessage.Visible, "no text for the shots of a mode: " & PanelMessage.Text
				ModeShot 2 : ModeShot 3
				PTCheck PTLights = "1t1" And Bits(Progress(0)) = 3, "three shots made, and the upper flipper shots do nothing: " & PTLights
				PTCheck GetPlayerState("score") >= PTpts + 3 * PTS_MODE, "and paid"
				PS_Hit 0 : PTball = CLng(GetPlayerState("ball")) : PTpark = GameTime + 9000 : PTPut 527, 1780, 0, 8 : PTTo "drained", 1000 : Exit Sub
			End If
			PTShoot PTlist(PTi) : PTi = PTi + 1 : PTTo "flow", 1700
		Case "drained"
			If PistonTimer.Enabled And GameTime - PS_InTime(0) < PS_HOLD_MS Then Exit Sub      'still on its way out
			PTCheck ModeNow = -1 And Not ModeRunning And ModeTeal1.State = 0 And PTSpire("L") = 3, "a drain ends the mode"
			PTCheck Not PS_In(0) And PS_Shown(0) = 0 And PS_Light(0) = 2 And GameTime - PS_InTime(0) < PS_HOLD_MS, "and the piston is out again " & (GameTime - PS_InTime(0)) & " ms after it was hit"
			PS_Hit 0 : PS_Hit 1 : PTTo "strike", 450
		Case "strike" : PTCheck PS_Light(0) = 0 And PS_Light(1) = 0 And Arrows(9).State = 0 And Arrows(10).State = 0, "pistons that are in are dark" : PTCheck HM_State = 1 And HM_Drop < 0, "the stamp lifts" : MillReset : PTTo "mill", 1800
		Case "mill"           'the ball drains just as the stamp lifts
			PTCheck HM_State = 0 And HM_Drop = 0 And PS_Shown(0) + PS_Shown(1) = 0 And PS_Light(0) = 2 And PS_Light(1) = 2 And Not PistonTimer.Enabled, "a reset in the middle of a strike brings the whole mill home"
			PTTo "again", 0
		Case "again"
			PTCheck PTLights = "0w1 1w1 2w1 3w1 4w1 5w1" And Bits(Progress(0)) = 3, "the next ball starts with white arrows and keeps the progress: " & PTLights
			PTPut 450, 700, 0, 0 : SetPlayerState "mode_free", 2 : ModeShot 0
			PTCheck PTLights = "1t2 5v2 6c2" And PTNum("mode_free") = 0, "with the head start one shot is enough: " & PTLights
			ShowMs = 0 : ModeShot 1 : ShowMs = 2400
			PTCheck ModeNow = 0 And PTLights = "1t1", "teal goes on where it was: " & PTLights
			PTpts = GetPlayerState("score") : PTpark = 0 : PTTo "hoist", 100
		Case "hoist" : PTPut 450, 700, 0, 0 : PTShoot 1 : PTTo "flow2", 1700
		Case "flow2"
			PTCheck ModeNow = -1 And Tier(0) = 1 And ModeTeal1.State = 1 And Progress(0) = 0, "teal tier 1 is finished with the fourth shot"
			PTCheck GetPlayerState("score") >= PTpts + PTS_MODE + ModeBonus(0), "and paid"
			PTPut 450, 700, 0, 0 : PTQualify : PTCheck PTLights = "5v2 6c2", "teal does not start again: " & PTLights
			ModeShot 1 : PTCheck ModeNow = -1, "not at the hoist either" : PTTo "scoop", 3000
		Case "scoop" : PTCheck PTSpire("L") = 3, "the spire is full again" : PTPut 450, 700, 0, 0 : PTShoot 6 : PTTo "cobalt", 3400
		Case "cobalt"
			PTCheck ModeNow = 2 And PTLights = "7c2", "the scoop starts cobalt: " & PTLights
			ModeShot 11 : ModeShot 6 : PTCheck Progress(2) = 0, "wrong targets do nothing"
			PTi = 0 : PTlist = Array(7, 10, 1, 11) : PTTo "deep", 3000
		Case "deep"
			If PTi > 0 Then
				If PTi < 4 Then PTCheck Progress(2) = PTi, "cobalt step " & PTi & " done, next " & PTLights Else PTCheck Tier(2) = 1 And ModeCobalt1.State = 1 And ModeNow = -1, "cobalt tier 1 is finished"
			End If
			If PTi = 1 Then PTCheck PTLights = "9c2 10c2" And PS_Light(0) = 3 And PS_Light(1) = 3, "the stamp mill is cobalt while the mode wants it"
			If PTi = 2 Then PTCheck PS_Light(0) = 2 And PS_Light(1) = 0 And ArrowOne(9) = GREEN, "then the other piston is green again"
			If PTi = 4 Then PTTo "violet", 2500 : Exit Sub
			If PTi = 3 Then PTCheck PTLights = "11c2", "the lamp at the Flux Well flashes cobalt"
			PTPut 450, 700, 0, 0 : PTShoot PTlist(PTi) : PTi = PTi + 1 : PTTo "deep", 1600
		Case "violet"
			PTPut 450, 700, 0, 0 : PTQualify : PTCheck PTLights = "5v2", "only violet is left: " & PTLights
			PTShoot 5 : PTTo "show2", 900
		Case "show2" : PTCheck ShowAt > 0 And ModeNow = 1, "a show for violet too" : PTPut 450, 700, 0, 0 : PTTo "combo", 2100
		Case "combo"
			PTCheck ModeNow = 1 And PTLights = "0v2 2v2 3v2 4v2 5v2", "the helix starts violet, and the clock runs: " & PTLights
			PTpts = GetPlayerState("score") : PTShoot 2 : PTTo "combo2", 1300
		Case "combo2"
			PTCheck Progress(1) = 1 And ComboLong = 2, "helix and left ramp are a combo" : PTfrom = GameTime : PTTo "late", 0
		Case "late"
			PTPut 450, 700, 0, 0
			If GameTime < PTfrom + COMBO_MS + COMBO_FIRST_MS + 500 Then Exit Sub
			PTCheck PTLights = "0v1 2v1 3v1 4v1 5v1", "the clock ran out: " & PTLights
			PTShoot 0 : PTTo "late2", 1500
		Case "late2"
			PTCheck Progress(1) = 1 And ComboLong = 1, "a late shot only starts a new combo"
			PTPut 450, 700, 0, 0 : PTShoot 0 : PTTo "late3", 1500
		Case "late3"
			PTCheck Progress(1) = 2 And ComboLong = 2, "the same shot again is a combo too" : PTpts = GetPlayerState("score")
			PTPut 450, 700, 0, 0 : PTShoot 5 : PTTo "last", 1000
		Case "last"
			PTCheck Tier(1) = 1 And ModeViolet1.State = 1 And ModeNow = -1, "violet tier 1 is finished"
			PTCheck GetPlayerState("score") >= PTpts + 2 * PTS_MODE + ModeBonus(1), "the third shot in a row pays double"
			PTCheck PTLights = "", "nothing left to start, the arrows are dark: " & PTLights
			PTPut 450, 700, 0, 0 : PTTo "end", 3000
		Case "end"
			PTCheck PTwide < 1280, "the widest message is " & Round(PTwide) & " of 1280"
			Debug.Print "PT problems " & PTbad : Debug.Print "PT DONE" : PTstate = "done"
	End Select
End Sub
