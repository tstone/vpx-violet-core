' Checks the callouts: one at the start of a game, what the game is about once the ball has been played a while, the others once per player, never two at a time, and the music goes down under them.
Dim PTstate, PTt, PTbad, PTb, PTsaid, PTwas, PTlow, PTover, PTn, PTc, PTi, PTspires, PTfirst
PTspires = "" : PTfirst = 0
PTstate = "start" : PTt = 0 : PTbad = 0 : PTsaid = "" : PTwas = 0 : PTlow = 1 : PTover = 0
Sub PTCheck(ok, what)
	If ok Then Debug.Print "PT ok " & what Else PTbad = PTbad + 1 : Debug.Print "PT FAIL " & what
End Sub
Sub PTTo(s, ms) : PTstate = s : PTt = GameTime + ms : PTlow = 1 : PTsaid = "" : End Sub
Sub PTDrains             'what is said at the end of a ball, without saying it: 50 games of 8 balls
	Dim g, i, j, a, good : good = True
	For g = 1 To 50
		SetPlayerState "drains_said", 0 : CalloutQueue = ""
		For i = 1 To 8 : DrainCallout : Next
		a = Split(CalloutQueue, ";") : CalloutQueue = ""
		For i = 0 To 7 : a(i) = Split(a(i), "|")(1) : Next
		For i = 0 To 3 : For j = i + 1 To 3 : If a(i) = a(j) Or a(i + 4) = a(j + 4) Then good = False
		Next : Next
		If a(3) = a(4) Then good = False
	Next
	PTCheck good, "four different callouts for lost balls before one comes back, and never the same twice in a row"
End Sub
Sub PTMids               'one callout in the second half of every mode, without saying it: 60 games of six modes
	Dim g, m, k, steps, at, a, all_, good, spots(2) : good = True
	For g = 1 To 60
		SetPlayerState "mids_said", 0 : all_ = 0
		For m = 0 To 5
			ModeNow = m Mod 2 : steps = Array(TEAL_SHOTS, COMBOS_WANTED)(ModeNow)
			If m < 2 Then SetPlayerState "mid" & ModeNow, 0
			SetPlayerState "tier" & ModeNow, Int(m / 2) : CalloutQueue = "" : at = 0
			For k = 1 To steps - 1
				If ModeNow = 0 Then SetPlayerState "prog0", Array(0, 1, 3, 19)(k) Else SetPlayerState "prog" & ModeNow, k
				MidMode : If at = 0 And CalloutQueue <> "" Then at = k
			Next
			a = Split(CalloutQueue, ";")
			If UBound(a) <> 1 Or at * 2 < steps Then
				good = False
			Else
				k = -CLng(Split(a(0), "|")(1)) - 1 : If HasBit(all_, k) Then good = False
				all_ = all_ Or CLng(2 ^ k)
			End If
			If ModeNow = 0 And at > 0 Then spots(at - 1) = spots(at - 1) + 1
			SetPlayerState "prog" & ModeNow, 0
		Next
	Next
	For m = 0 To 2 : SetPlayerState "tier" & m, 0 : SetPlayerState "mid" & m, 0 : Next
	ModeNow = -1 : CalloutQueue = ""
	PTCheck good And spots(0) = 0 And spots(1) > 40 And spots(2) > 40, "one callout in the second half of each of six modes, all different; in teal after shot 2 " & spots(1) & " times, after shot 3 " & spots(2) & " times"
End Sub
Sub PTGem : SetPlayerState "cart0", 0 : SetPlayerState "gem_n0", 1 : SetPlayerState "gem_color0", 0 : GemsShow : GemShot 0 : End Sub
Sub PT
	If PTstate = "done" Then Exit Sub
	If CalloutEnd <> PTwas Then
		If GameTime < PTwas Then PTover = PTover + 1
		PTwas = CalloutEnd : PTsaid = PTsaid & SfxName & " "
	End If
	If MusicNow <> "" And MusicDuck < PTlow Then PTlow = MusicDuck
	If SpiresFlash > 0 And PTfirst = 0 And SpireL_T.State = 0 Then PTfirst = GameTime - (CalloutEnd - StoryMs(1))      'since the callout started
	If SpiresFlash > 0 And InStr(PTspires, SpireL_T.State & SpireC_B.State & SpireR_M.State) = 0 Then PTspires = PTspires & SpireL_T.State & SpireC_B.State & SpireR_M.State & " "
	If Not PTReady Then Exit Sub
	If PTstate <> "start" Then
		Set PTb = PTLive : PTb.X = 450 : PTb.Y = 700 : PTb.Z = 25 : PTb.VelX = 0 : PTb.VelY = 0 : PTb.VelZ = 0
	End If
	If PTt = 0 Then PTt = GameTime + 8500
	If GameTime < PTt Then Exit Sub
	Select Case PTstate
		Case "start"
			PTCheck Left(PTsaid, 8) = "VO_Start" And Len(PTsaid) = 10, "the game starts with one of the starts, and nothing else yet: " & PTsaid
			PTCheck PTlow = CALLOUT_DUCK And MusicDuck = 1, "the music went down to " & PTlow & " and came back to " & MusicDuck
			PTn = 0 : PTc = 0
			For PTi = 0 To GEM_SPOTS - 1
				PTn = PTn + GemN(PTi) : If GemN(PTi) > 0 Then PTc = PTc Or CLng(2 ^ GemColor(PTi))
			Next
			PTCheck PTn = 3 And PTc = 7 And GemN(START_GEM) = 1, "the game starts with three gems, one of each color, one on the left ramp: " & PTn & " gems, colors " & PTc & ", ramp " & GemN(START_GEM)
			For PTi = 2 To 7 : SetPlayerState "said_story" & PTi, 1 : Next      'the rest of the story is checked at the end
			IntroHits = 0 : IntroPlay = INTRO_WAIT_MS : PTTo "nohits", 1500
		Case "nohits"
			PTCheck PTsaid = "", "after " & INTRO_WAIT_MS & " ms of play but no switch hits, not yet what the game is about: " & PTsaid
			HitScore 0 : HitScore 0 : PTTo "intro", 4000
		Case "intro"
			PTCheck PTsaid = "VO_Intro1 ", "with " & INTRO_HITS & " hits as well, what the game is about: " & PTsaid
			PTTo "two", 0
		Case "two"
			ModesOn = True : MinerOn = True : KickTarget_Slingshot : GemsGot CRYSTAL_GEMS : KickTarget_Slingshot : PTTo "held", 6000
		Case "held"
			PTCheck PTsaid = "VO_Coils1 ", "the striker, and the crystals coming on at " & CRYSTAL_GEMS & " gems wait out the multiball: " & PTsaid
			MinerOn = False : PTTo "said", 6500
		Case "said"
			PTCheck PTsaid = "VO_Story1 " And CLng(GetPlayerState("crystals_call")) = 0, "then the story of the crystals begins, once the multiball is over: " & PTsaid
			PTCheck PTlow = CALLOUT_DUCK And MusicDuck = 1, "the music went down to " & PTlow & " and came back to " & MusicDuck
			SetPlayerState "lamp", 0.31 : PTTo "lamp", 5500
		Case "lamp"
			PTCheck PTsaid = "VO_LampJoke1 ", "the lantern at 30%: " & PTsaid
			SetPlayerState "gems_game", 0 : SetPlayerState "said_VO_Intro", 0 : IntroPlay = 0 : PTGem : PTTo "gem", 3500
		Case "gem"
			PTCheck PTsaid = "VO_FirstGem1 " And CLng(GetPlayerState("said_VO_Intro")) = 1, "the first gem, and what the game is about is not said any more: " & PTsaid
			PTGem : PTTo "gem2", 3000
		Case "gem2"
			PTCheck PTsaid = "", "nothing at the second gem: " & PTsaid
			PTGem : PTGem : PTTo "gem4", 3500
		Case "gem4"
			PTCheck PTsaid = "VO_Gems1 ", "keep digging at the fourth: " & PTsaid
			SetPlayerState "lamp", 0.001 : PTTo "dark", 4500
		Case "dark"
			PTCheck PTsaid = "VO_Spinners1 " And LampOut, "the empty lantern: " & PTsaid
			PTDrains
			SetPlayerState "lamp_out", 0
			PTGem
			SetPlayerState "lamp", 0.4 : SetPlayerState "gems_game", 0 : GemsGot CRYSTAL_GEMS : KickTarget_Slingshot : PTTo "again", 5000
		Case "again"
			PTCheck PTsaid = "" And PTlow = 1, "nobody says it twice"
			ExtraBall : PTTo "extra", 4500
		Case "extra"
			PTMids
			PTCheck PTsaid = "VO_ExtraBall1 " And CLng(GetPlayerState("extra_balls")) = 1, "an extra ball: " & PTsaid
			PTCheck PTover = 0, "never two at a time"
			For PTi = 1 To 7 : SetPlayerState "said_story" & PTi, 0 : Next
			SetPlayerState "gems_game", 0 : SetPlayerState "lamp", 1 : GemsGot CRYSTAL_GEMS : PTspires = "" : PTfirst = 0 : PTTo "story1", 7500
		Case "story1"
			PTCheck PTsaid = "VO_Story1 ", "the first piece of the story, at " & CRYSTAL_GEMS & " gems: " & PTsaid
			PTCheck PTfirst >= 1000 And PTfirst < 1400, "the spires start to flash a second after the callout does: " & PTfirst & " ms"
			PTCheck InStr(PTspires, "000") > 0 And InStr(PTspires, "111") > 0 And SpiresFlash = 0 And SpireL_T.State = 1 And SpireC_T.State = 0 And SpireR_T.State = 1, "with it all three spires flash together, and then the outer two stay lit, and the center one waits for its charge: " & PTspires
			SetPlayerState "qual", 0 : SetPlayerState "mode_ready", 0 : ModeShot 0 : PTTo "story2a", 2000
		Case "story2a"
			PTCheck PTsaid = "", "nothing at the first white arrow: " & PTsaid
			ModeShot 2 : PTTo "story2", 7000
		Case "story2"
			PTCheck PTsaid = "VO_Story2 ", "the second at the second white arrow: " & PTsaid
			SetPlayerState "lamp", 1 : ModeShot 3 : ModeStart NextCrystal : PTTo "crystal", 5000
		Case "crystal"
			PTCheck PTsaid = "VO_CrystalStart1 " And ModeNow = 0, "the first crystal mode: " & PTsaid
			CalloutQueue = "" : Callout "VO_MidMode", -1, 2300, 500 : ModeDone : PTTo "story3", 7000
		Case "story3"
			PTCheck PTsaid = "VO_Story3 ", "the third as the first crystal is activated, and a late one from the middle is dropped: " & PTsaid
			SetPlayerState "lamp", 1 : ModeShot 0 : ModeShot 2 : PTTo "story4", 6500
		Case "story4"
			PTCheck PTsaid = "VO_Story4 ", "the fourth at the second white arrow towards the next one: " & PTsaid
			SetPlayerState "lamp", 0.5 : PTTo "story5a", 200
		Case "story5a"
			PTn = CLng(GetPlayerState("lamp_lows")) : SetPlayerState "lamp", 0.301 : PTTo "story5", 7000
		Case "story5"
			PTCheck PTsaid = "VO_Story5 " And CLng(GetPlayerState("lamp_lows")) = PTn, "the fifth as the lantern gets low: " & PTsaid
			SetPlayerState "lamp", 1 : ModeShot 3 : ModeStart NextCrystal : PTTo "nostory", 4000
		Case "nostory"
			PTCheck PTsaid = "" And ModeNow = 1, "so not again when the second crystal starts: " & PTsaid
			PTn = CLng(GetPlayerState("extra_balls")) : ModeDone : PTTo "story6", 12500
		Case "story6"
			PTCheck PTsaid = "VO_Story6 VO_ExtraBall1 " And CLng(GetPlayerState("extra_balls")) = PTn + 1, "the sixth as it is activated, and an extra ball: " & PTsaid
			ManaHit 0 : ManaHit 1 : PTTo "whirl", 5000
		Case "whirl"
			PTCheck PTsaid = "VO_Whirlpool1 ", "the whirlpool, once: " & PTsaid
			SetPlayerState "lamp", 1 : CrystalDone 2 : PTTo "story7", 7000
		Case "story7"
			PTCheck PTsaid = "VO_Story7 ", "the seventh with the third crystal: " & PTsaid
			SetPlayerState "carts_filled", 7 : PTTo "wellready", 4500
		Case "wellready"
			PTCheck PTsaid = "VO_WellReady1 ", "all carts have been full as well: the finale is ready: " & PTsaid
			glf_game.BallsPerGame = 3 : SetPlayerState "ball", 3 : SetPlayerState "extra_balls", 0 : PTTo "lastball0", 3000
		Case "lastball0"
			PTCheck PTsaid = "", "nothing more on the same ball: " & PTsaid
			PlayerAdd "balls_started", 1 : PTTo "lastball", 6000
		Case "lastball"
			PTCheck PTsaid = "VO_LastBall1 ", "and a reminder on the last ball: " & PTsaid
			Debug.Print "PT problems " & PTbad : Debug.Print "PT DONE" : PTstate = "done"
	End Select
End Sub
