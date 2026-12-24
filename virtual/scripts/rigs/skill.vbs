' The skill shots with a real plunge: the ball drops out of the helix onto the upper flipper, and nothing on its way there ends them. Then the
' flipper makes each of the three shots (a few tries each: the upper loop is tight), another hit ends them, and the next ball has them again.
SkillShots = True : BallEndShow = True       'the real end of a ball: a spinner has stopped by the time the next one comes
Dim PTballN : PTballN = 0
Dim PTstate, PTt, PTbad, PTb, PTn, PTtry, PTpts, PTfrom, PTwait, PTgot
PTstate = "plunge" : PTt = 0 : PTbad = 0 : PTn = 0 : PTtry = 0
Sub PTCheck(ok, what)
	If ok Then Debug.Print "PT ok " & what Else PTbad = PTbad + 1 : Debug.Print "PT FAIL " & what
End Sub
Sub PTTo(s, ms) : PTstate = s : PTt = GameTime + ms : End Sub
Sub PTPut(x, y, vx, vy)
	PTb.X = x : PTb.Y = y : PTb.Z = 25 : PTb.VelX = vx : PTb.VelY = vy : PTb.VelZ = 0
	PTb.AngMomX = 0 : PTb.AngMomY = 0 : PTb.AngMomZ = 0
End Sub
Function PTLit(shots)          'exactly these arrows flash fast in cyan
	Dim i : PTLit = True
	For i = 0 To 11
		If (InStr(shots, " " & i & " ") > 0) <> (Arrows(i).State = 2 And Arrows(i).BlinkInterval = 90 And ArrowOne(i) = CYAN And ArrowThree(i) = CYAN) Then PTLit = False
	Next
End Function
Function PTArrows
	Dim i : PTArrows = ""
	For i = 0 To 11 : PTArrows = PTArrows & " " & i & ":" & Arrows(i).State & "/" & Hex(ArrowOne(i)) : Next
End Function
Sub PT
	Dim i, name
	If PTstate = "done" Then Exit Sub
	If GameTime > 130000 Then Debug.Print "PT FAIL stuck at " & PTstate & " " & PTn : Debug.Print "PT DONE" : PTstate = "done" : Exit Sub
	If PTstate <> "next" And Not PTReady Then Exit Sub
	If GameTime < PTt Then Exit Sub
	Select Case PTstate
		Case "plunge"
			If Not BallAtPlunger Then Exit Sub
			PTTo "wait", 800
		Case "wait"
			SetPlayerState "gem_n7", 1 : SetPlayerState "gem_color7", 1 : ArrowsShow
			PTCheck SkillOn And PTLit(" 2 3 9 10 "), "a new ball: the ramp, the loop and both wheels flash fast in cyan, also with a gem there:" & PTArrows
			Set PTb = PTLive : PTpts = GetPlayerState("score") : PTb.VelY = -60 : PTTo "helix", 0
		Case "helix"
			If PTb.X > 700 Or PTb.Y < 1000 Then Exit Sub
			PTCheck SkillOn And GetPlayerState("score") = PTpts And Served, "a plunged ball that nobody flips: still lit half way down"
			DigHit 0
			PTCheck Not SkillOn And GetPlayerState("score") = PTpts + PTS_TARGET, "the first target ends them and pays what it always pays: " & (GetPlayerState("score") - PTpts)
			ArrowsShow : PTCheck PTLit(" ") And ArrowOne(9) = GemColors(1) And ShotWheelL.State = 1, "all four are out, and the gem at the wheel shows again:" & PTArrows
			i = GetPlayerState("score") : Shot_LeftRamp : PTCheck GetPlayerState("score") < i + PTS_SKILL, "a ramp after that is no skill shot"
			PTTo "shoot", 0
		Case "shoot"             'the ore cart, the ramp, the loop
			RightFlip False
			If BallAtPlunger Then PTLive.VelY = -60 : PTTo "shoot", 1500 : Exit Sub       'the last one drained: never move a ball that rests at the plunger
			Set PTb = PTLive : If PTb.Y > 1750 Then Exit Sub                               'on its way out: wait for the next one
			PTPut 450, 1300, 0, 0 : PTtry = PTtry + 1 : PTTo "lane", 100
		Case "lane"
			For i = 0 To GEM_SPOTS - 1 : SetPlayerState "gem_n" & i, 0 : Next
			SetPlayerState "gem_hits", -1000 : MessageQueue = "" : GameMessage "" : SkillOn = True : SkillFlash = 0 : ArrowsShow : PTpts = GetPlayerState("score")
			PTPut 902, 1765, 0, -60 : PTgot = False : PTTo "drop", 0
		Case "drop"
			If PTb.X > 860 Or PTb.Y < 605 Or PTb.Z > 45 Then Exit Sub
			PTfrom = GameTime : PTwait = Array(245, 430, 0)(PTn) + 5 * ((PTtry - 1) Mod 8) : PTTo "flip", 0
		Case "flip"
			If GameTime - PTfrom < PTwait Then Exit Sub
			If PTn = 2 And PTb.Y < 765 + 2 * ((PTtry - 1) Mod 6) Then Exit Sub       'the loop goes in from one spot on the flipper only
			PTwait = GameTime - PTfrom
			RightFlip True : PTTo "see", 0
		Case "see"
			If SkillOn And GameTime - PTfrom < 1600 And PTb.Y < 1600 Then Exit Sub
			i = Array(5000000, 5000000, 10000000)(PTn)
			name = Array("the ore cart", "the ramp", "the loop")(PTn)
			If SkillFlash > GameTime And InStr(MessageText, "SKILL SHOT") = 1 And GetPlayerState("score") >= PTpts + i And GetPlayerState("score") < PTpts + i + 2000000 Then
				PTCheck Not SkillOn And PTLit(" 0 1 2 3 4 5 9 10 ") And SfxName = "SFX_Jackpot1", name & " from the plunge, flipped " & PTwait & " ms after the helix, try " & PTtry & ": " & MessageText & ", and the arrows flash" & PTArrows
				PTballN = CLng(GetPlayerState("ball")) : PTTo "made", 1200
			ElseIf PTtry >= 16 Then
				PTCheck False, name & " was never made" : PTTo "made", 1200
			Else
				PTTo "shoot", 0
			End If
		Case "made"
			PTCheck (PTLit(" ") And Not SkillOn) Or CLng(GetPlayerState("ball")) <> PTballN, "then they are back to normal, unless the next ball is there already: ball " & GetPlayerState("ball") & ", was " & PTballN & PTArrows
			PTn = PTn + 1 : PTtry = 0
			If PTn < 3 Then PTTo "shoot", 0 : Exit Sub
			RightFlip False : PTPut 527, 1780, 0, 8 : PTTo "next", 1500
		Case "next"
			If Not BallAtPlunger Then Exit Sub
			ArrowsShow : PTCheck SkillOn And PTLit(" 2 3 9 10 "), "the next ball has them again: ball " & GetPlayerState("ball") & ", was " & PTballN & ", " & SkillOn & " score " & GetPlayerState("score") & " last " & LastShot & PTArrows
			SetPlayerState "score", 0 : OnTilt Array(Empty, Empty)
			PTCheck Not SkillOn, "a tilt ends them"
			Debug.Print "PT problems " & PTbad : Debug.Print "PT DONE" : PTstate = "done"
	End Select
End Sub
