' Knocks down D-I-G with a ball, then makes the shot of every lit gem. Also checks what carries over from ball to ball.
Dim PTsound, PTsounds : PTsound = 0 : PTsounds = 0
Dim PTscore, PTwant : PTscore = 0 : PTwant = 0
Dim PTsets, PTon, PTflashes : PTsets = 0 : PTon = False : PTflashes = 0      'PTflashes: how often all gems lit up at once
Dim PTstate, PTt, PTbad, PTb, PTn, PTr, PTi, PTlit, PTdead, PTpts, PTuppers, PTwas
PTstate = "deal" : PTt = 0 : PTbad = 0 : PTn = 0 : PTr = 0 : PTdead = 60000
Sub PTCheck(ok, what)
	If ok Then Debug.Print "PT ok " & what Else PTbad = PTbad + 1 : Debug.Print "PT FAIL " & what
End Sub
Sub PTPut(x, y, vx, vy)
	Set PTb = PTLive
	PTb.X = x : PTb.Y = y : PTb.Z = 25 : PTb.VelX = vx : PTb.VelY = vy : PTb.VelZ = 0
	PTb.AngMomX = 0 : PTb.AngMomY = 0 : PTb.AngMomZ = 0
End Sub
Sub PTGem(color)        'collects one gem of a color without a ball
	SetPlayerState "gems_lit", 1 : SetPlayerState "gem_color0", color : GemsShow : GemShot 0
End Sub
Function PTNum(key) : PTNum = CLng(GetPlayerState(key)) : End Function
Sub PTTo(s, ms) : PTstate = s : PTt = GameTime + ms : PTdead = PTt + 20000 : End Sub
Function PTCount(mask)
	Dim i : PTCount = 0
	For i = 0 To 5 : If (mask And CLng(2 ^ i)) <> 0 Then PTCount = PTCount + 1
	Next
End Function
Function PTMask : PTMask = CLng(GetPlayerState("gems_lit")) : End Function
Function PTShown        'the lit inserts, as the same kind of number
	Dim i : PTShown = 0
	For i = 0 To 5 : If GemLights(i).State = 1 Then PTShown = PTShown + CLng(2 ^ i)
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
	Dim i, n, was, last, same, mixed, seen(2)
	If PTstate = "done" Then Exit Sub
	If SfxCount <> PTsound Then
		PTsound = SfxCount
		If SfxName = "SFX_Gem1" Then PTsounds = PTsounds + 1
		If SfxName = "SFX_GemSet1" Then PTsets = PTsets + 1
	End If
	If (PTShown = 63) <> PTon Then PTon = Not PTon : If PTon Then PTflashes = PTflashes + 1
	If GameTime > PTdead Then PTCheck False, "stuck at " & PTstate : PTstate = "end" : PTt = 0
	If Not PTReady And PTstate <> "next" And PTstate <> "end" Then Exit Sub
	If GameTime < PTt Then Exit Sub
	Select Case PTstate
		Case "deal"             'deal many sets of 3 gems, with at most one of them for the upper flipper
			Dim sets(6), both : both = 0
			For i = 1 To 400
				SetPlayerState "gems_lit", 0 : GemsDeal 3 : n = PTCount(PTMask) : sets(n) = sets(n) + 1
				If (PTMask And 12) = 12 Then both = both + 1
			Next
			PTCheck sets(3) = 400, "always 3 gems: " & sets(3)
			PTCheck both = 0, "never both upper flipper shots"
			SetPlayerState "gems_lit", 0 : GemsDeal 2 : PTCheck PTCount(PTMask) = 2, "2 gems"
			GemsDeal 3 : PTCheck PTCount(PTMask) = 5, "and 3 more"
			GemsDeal 3 : GemsDeal 2 : PTCheck PTMask = 63, "gems add up to all six and stop there"
			SetPlayerState "gems_lit", 0 : GemsShow : PTCheck PTShown = 0, "all dark again"
			last = -1 : same = 0 : mixed = 0
			For i = 1 To 300                                    'a new set each time: one color, not the last one
				SetPlayerState "gems_lit", 0 : GemsDeal 3 : was = -1
				For n = 0 To 5
					If GemIsLit(n) Then
						If was >= 0 And GemPainted(n) <> was Then mixed = mixed + 1
						was = GemPainted(n)
					End If
				Next
				If was = last Then same = same + 1
				last = was : seen(was) = seen(was) + 1
			Next
			PTCheck same = 0 And mixed = 0 And seen(0) > 60 And seen(1) > 60 And seen(2) > 60, "yellow, green, white: " & seen(0) & ", " & seen(1) & ", " & seen(2) & ", never mixed or twice in a row"
			SetPlayerState "gems_lit", 1 : SetPlayerState "gem_color0", last : GemsShow : GemsDeal 1
			For n = 1 To 5 : If GemIsLit(n) Then was = GemPainted(n)
			Next
			PTCheck GemPainted(0) = last And was <> last, "an added gem has its own color, the old one keeps its color"
			PTpts = GetPlayerState("score") : PTGem 0 : PTGem 0 : PTGem 1
			PTCheck PTNum("gem_sets") = 0 And PTNum("gem_have0") = 2 And PTNum("gem_have1") = 1, "two yellow and a green are no set yet"
			PTGem 2
			PTCheck PTNum("gem_sets") = 1 And PTNum("gem_have0") = 1 And PTNum("gem_have1") = 0 And PTNum("gem_have2") = 0, "with a white they are, and one yellow is left over"
			PTCheck GetPlayerState("score") = PTpts + 4 * PTS_GEM + PTS_SET, "a first set pays " & PTS_SET
			PTCheck BonusX = 1 And Bonus2X.State = 0, "no multiplier after 4 gems"
			PTGem 1 : PTCheck BonusX = 2 And Bonus2X.State = 1 And Bonus3X.State = 0, "2X after 5"
			PTpts = GetPlayerState("score") : PTGem 2
			PTCheck GetPlayerState("score") = PTpts + PTS_GEM + PTS_SET + PTS_SET_MORE, "a second set pays more"
			For i = 7 To 9 : PTGem 0 : Next
			PTCheck PTNum("extra_lit") = 0 And ShotHoist.State = 0, "no extra ball after 9"
			PTGem 0 : PTCheck PTNum("extra_lit") = 1 And ShotHoist.State = 1 And ArrowTwo(1) = COBALT, "extra ball lit at the hoist after 10"
			For i = 11 To 19 : PTGem 0 : Next
			PTpts = GetPlayerState("score") : PTGem 0
			PTCheck PTNum("cart") = 20 And GetPlayerState("score") = PTpts + PTS_GEM + PTS_CART And BonusX = 5, "20 gems fill the cart, and the bonus is at 5X"
			SetPlayerState "extra_lit", 0 : PTpts = GetPlayerState("score") : For i = 21 To 40 : PTGem 0 : Next
			PTCheck PTNum("cart") = 40 And PTNum("extra_lit") = 0 And GetPlayerState("score") = PTpts + 20 * PTS_GEM, "after that the count goes on, and only the gems pay"
			For i = 1 To 100 : PTGem 0 : Next
			PTCheck BonusX = 5 And Bonus5X.State = 1, "the multiplier stops at 5X"
			SetPlayerState "bonus_x", 2 : BonusShow : SetPlayerState "cart", 0 : SetPlayerState "gem_sets", 0
			For i = 0 To 2 : SetPlayerState "gem_have" & i, 0 : Next
			MessageQueue = "" : PTsound = SfxCount : PTsounds = 0 : PTsets = 0
			SetPlayerState "gems_lit", 0 : GemsShow : PTi = 0 : PTTo "dig", 0
		Case "dig"              'a ball at D, then I, then G
			If PTi = 3 Then PTTo "bank", 0 : Exit Sub
			PTPut DigTargets(PTi).X + 45, DigTargets(PTi).Y + 8, -22, -4 : PTTo "dug", 350
		Case "dug"
			PTCheck DigDown(PTi), "target " & Mid("DIG", PTi + 1, 1) & " goes down"
			If PTi < 2 Then PTCheck DigLights(PTi).State = 0 And DigLights(PTi + 1).State = 1 And DigTargets(PTi).IsDropped, "and its letter goes dark"
			PTi = PTi + 1 : PTstate = "dig"
		Case "bank"
			PTlit = PTMask : PTCheck PTCount(PTlit) = 3 And PTShown = PTlit, "gems lit: " & PTCount(PTlit) & ", number " & PTlit
			PTPut 450, 700, 0, 0 : PTTo "up", 1500
		Case "up"
			PTCheck Not (DigTargets(0).IsDropped Or DigTargets(1).IsDropped Or DigTargets(2).IsDropped Or DigDown(0) Or DigDown(1) Or DigDown(2)), "the bank is back up"
			PTCheck DigD.State + DigI.State + DigG.State = 3, "and its letters are lit"
			SetPlayerState "gems_lit", 1 : GemsShow : PTon = False : PTflashes = 0 : GemFlashes = 2
			PTPut 450, 700, 0, 0 : Mill_Fire : PistonTimer.Enabled = True : PTTo "mill", 1700
		Case "mill"
			PTCheck PTflashes = 2, "all gems flash " & PTflashes & " times before the new ones are there" : GemFlashes = 0
			PTCheck PTCount(PTMask) = 3 And GemIsLit(0) And PTShown = PTMask, "the stamp mill adds 2 gems to the one that was lit"
			For i = 0 To 5 : SetPlayerState "gem_color" & i, i Mod 3 : Next
			SetPlayerState "extra_balls", 0 : SetPlayerState "extra_lit", 1 : ArrowsShow : ShootAgainRest
			SetPlayerState "cart", 0 : SetPlayerState "gem_sets", 0
			For i = 0 To 2 : SetPlayerState "gem_have" & i, 0 : Next
			SetPlayerState "gems_lit", 63 : GemsShow : PTi = 0 : PTTo "shoot", 0      'then every gem once
		Case "shoot"
			If PTi = 6 Then PTTo "carry", 0 : Exit Sub
			PTpts = PTNum("cart") : PTwas = PTMask : PTShoot PTi : PTTo "shot", 0
		Case "shot"             'go on as soon as it is collected: a loose ball drains
			If PTNum("cart") = PTpts And PTdead - GameTime > 16500 Then Exit Sub
			PTTo "collected", 1200
		Case "collected"
			PTCheck PTNum("cart") = PTpts + 1 And PTMask = PTwas - CLng(2 ^ PTi), "gem " & PTi & " collected, cart " & PTNum("cart")
			PTCheck GemLights(PTi).State = 0, "and its insert is dark"
			If PTi = 1 Then PTCheck PTNum("extra_balls") = 1 And PTNum("extra_lit") = 0 And ShootAgain.State = 1 And ShotHoist.State = 0, "the hoist gives the extra ball, and Shoot Again is lit: " & PTNum("extra_balls") & PTNum("extra_lit") & " lights " & ShootAgain.State & ShotHoist.State & " ball " & GetPlayerState("ball")
			If PTi = 2 Or PTi = 5 Then PTCheck PTNum("gem_sets") = (PTi + 1) / 3, "sets " & PTNum("gem_sets")
			If PTi = 3 Then PTCheck PanelGemOn(0).Visible And PanelGemOff(1).Visible And PanelGemOff(2).Visible And Not PanelGemOn(1).Visible, "the panel shows a yellow gem towards the next set"
			PTi = PTi + 1 : PTstate = "shoot"
		Case "carry"
			PTCheck PTsounds = 4 And PTsets = 2, "the sparkle played " & PTsounds & " times, the spell of a set " & PTsets & " times"
			PTCheck PanelCart.Text = "GEMS 6", "the panel says " & PanelCart.Text
			SetPlayerState "gems_lit", 18 : SetPlayerState "gem_color1", 1 : SetPlayerState "gem_color4", 2 : GemsShow : DigHit 1 : DigTargets(1).IsDropped = True
			SetPlayerState "extra_balls", 1            'the one from the hoist is gone if the ball drained since
			PTn = GetPlayerState("ball") : PTscore = GetPlayerState("score") : PTwant = PTNum("gems_ball") * PTS_BONUS * BonusX : PTPut 527, 1780, 0, 8 : PTTo "next", 1000
		Case "next"
			If Not BallAtPlunger Then SetLights GemLights, 0 : GemPaint 1, 0 : GemPaint 4, 0 : Exit Sub       'so that only the new ball can light them
			Debug.Print "PT -- at the plunger: target down " & DigTargets(1).IsDropped & ", counted " & DigDown(1) : PTTo "carried", 1000
		Case "carried"
			PTCheck PTShown = 18 And PTMask = 18 And GemPainted(1) = 1 And GemPainted(4) = 2, "lit gems and their colors carry over to the next ball"
			PTCheck PTwant > 0 And GetPlayerState("score") = PTscore + PTwant, "bonus " & (GetPlayerState("score") - PTscore) & " at " & BonusX & "X, wanted " & PTwant
			PTCheck GetPlayerState("ball") = PTn And PTNum("extra_balls") = 0 And ShootAgain.State = 0, "the extra ball is played: ball " & PTn & ", then " & GetPlayerState("ball") & ", extra balls " & PTNum("extra_balls") & ", light " & ShootAgain.State
			PTCheck BonusX = 3 And Bonus3X.State = 1 And PTNum("gems_ball") = 0, "the multiplier stays, the gems of the ball start at 0"
			PTCheck Not DigTargets(1).IsDropped And Not DigDown(1), "the bank starts the ball standing: target down " & DigTargets(1).IsDropped & ", counted " & DigDown(1)
			PTstate = "end"
		Case "end"
			Debug.Print "PT problems " & PTbad : Debug.Print "PT DONE" : PTstate = "done"
	End Select
End Sub
