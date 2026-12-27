' Plays the miner's multiball: the hits that start it, the other two balls, the jackpots, the ball save, a crystal mode in the middle of it,
' two balls in one hole, and how it ends.
BallSaveSeconds = 10 : ModesOn = True
Dim PTstate, PTt, PTbad, PTi, PTpts, PTdead, PTsaid, PTshow, PTa, PTb2, PTb3, PTmost, PTwas, PTlog, PTpath
PTstate = "start" : PTt = 0 : PTbad = 0 : PTi = 0 : PTdead = 160000 : PTsaid = "" : PTshow = False : PTmost = 0 : PTwas = 0 : PTlog = 0 : PTpath = ""
Dim PTin : PTin = -1     'a ball sits in the hoist or the scoop
Dim PThold, PTheld, PTgo : PThold = False : PTheld = 0 : PTgo = -1     'PThold: catch every ball that comes down, before it drains, except ball PTgo. PTheld: how many that are
Sub PTCheck(ok, what)
	If ok Then Debug.Print "PT ok " & what Else PTbad = PTbad + 1 : Debug.Print "PT FAIL " & what
End Sub
Sub PTTo(s, ms) : PTstate = s : PTt = GameTime + ms : End Sub
Function PTNum(key) : PTNum = CLng(GetPlayerState(key)) : End Function
Sub PTMove(b, x, y, vx, vy)
	b.X = x : b.Y = y : b.Z = 25 : b.VelX = vx : b.VelY = vy : b.VelZ = 0
	b.AngMomX = 0 : b.AngMomY = 0 : b.AngMomZ = 0
End Sub
Function PTCount         'finds the balls on the playfield: PTa, PTb2 and PTb3
	Dim b : PTCount = 0 : Set PTa = Nothing : Set PTb2 = Nothing : Set PTb3 = Nothing
	For Each b In GetBalls
		If b.ID <> NewtonBall.ID And b.ID <> CaptiveBall.ID And b.Y < 1800 And (b.X < 872 Or b.Y < 300) Then
			PTCount = PTCount + 1
			If PTCount = 1 Then Set PTa = b Else If PTCount = 2 Then Set PTb2 = b Else Set PTb3 = b
		End If
	Next
End Function
Function PTLights        'the six large arrows and the one at the captive ball: their colors, and how they are lit
	Dim i, c, n, k : PTLights = ""
	For i = 0 To 7
		If i <> 6 And Arrows(i).State > 0 Then
			k = ""
			For Each c In Array(ArrowOne(i), ArrowTwo(i), ArrowThree(i))
				n = "?"
				If c = WHITE Then n = "w"
				If c = TEAL Then n = "t"
				If c = VIOLET Then n = "v"
				If c = COBALT Then n = "c"
				If c = PINK Then n = "p"
				If c = MinerColors(0) Then n = "y"
				If c = GREEN Then n = "g"
				If InStr(k, n) = 0 Then k = k & n
			Next
			PTLights = PTLights & i & k & Arrows(i).State & " "
		End If
	Next
	PTLights = Trim(PTLights)
End Function
Function PTDots : PTDots = Round(MinerDot1.State, 2) & " " & Round(MinerDot2.State, 2) & " " & Round(MinerDot3.State, 2) : End Function
Function PTJackpot(shot)
	Dim was : was = GetPlayerState("score") : SetPlayerState "lamp", 0.5
	ModeShot shot : PTJackpot = GetPlayerState("score") - was
End Function
Sub PTDrain(b) : PTgo = b.ID : PTMove b, 437, 1780, 0, 15 : End Sub
Sub PT
	Dim n, what, PTc
	If PTstate = "done" Or Not PTReady Then Exit Sub
	For PTc = 0 To 2 : SetPlayerState "cart" & PTc, 0 : Next      'no cart fills by chance and lights a travel shot
	If GemN(6) + GemN(7) + GemN(8) > 0 Then For PTc = 6 To 8 : SetPlayerState "gem_n" & PTc, 0 : Next : ArrowsShow      'no gem by chance at the captive ball or the ore cart
	If GameTime > PTdead Then PTCheck False, "stuck at " & PTstate & ", in play " & glf_BIP & PTpath : PTstate = "end" : PTt = 0
	If CalloutEnd <> PTwas Then PTwas = CalloutEnd : PTsaid = PTsaid & SfxName & " "
	If ShowAt > 0 And ShowWhich = 3 Then PTshow = True
	n = PTCount
	If LiftState > 0 Then PTin = LiftBall
	If GameTime - ForkHitAt < 300 Then PTin = 1
	If n > PTmost Then PTmost = n
	PTheld = 0
	If PThold And n > 0 Then If PTa.Y > 1100 And PTa.ID <> PTgo Then PTMove PTa, 400, 1250, 0, 0 : PTheld = 1
	If PThold And n > 1 Then If PTb2.Y > 1100 And PTb2.ID <> PTgo Then PTMove PTb2, 520, 1250, 0, 0 : PTheld = PTheld + 1
	If PThold And n > 2 Then If PTb3.Y > 1100 And PTb3.ID <> PTgo Then PTMove PTb3, 460, 1170, 0, 0 : PTheld = PTheld + 1
	If GameTime < PTt Then Exit Sub
	SetPlayerState "lamp", 0.5
	Select Case PTstate
		Case "start"
			PTTo "plunge", 1200
		Case "plunge" : PTLive.VelY = -60 : PTTo "plunged", 0        'a real plunge: GLF has to see it leave the lane, or it never sends the second ball
		Case "plunged"
			If n = 0 Then Exit Sub
			PThold = True : PTTo "first", 1500
		Case "first"
			PTCheck InStr(PTLights, "7") = 0 And PTDots = "0 0 0" And MinerColor = MinerColors(0) And MinerLeft = 4, "four hits to go, the dots and the arrow are dark: " & PTDots
			PTMove PTa, 278, 1020, -9, -29 : PTTo "hit", 900
		Case "hit"
			PTCheck MinerLeft = 3 And PTDots = "1 0 0", "a real shot counts as one hit and lights one dot, left " & MinerLeft & ": " & PTDots
			SetPlayerState "mode_ready", 0 : SetPlayerState "qual", 0 : SetPlayerState "gems_game", CRYSTAL_GEMS
			RushOn = True : ModeShot 7 : ArrowsShow : PTCheck MinerLeft = 3 And PTDots = "0 0 0", "hits do not count during a gem rush, and the dots are dark, left " & MinerLeft : RushOn = False
			ModeNow = 0 : ModeRunning = True : SetPlayerState "prog0", 3 : ModeShot 7 : ArrowsShow
			PTCheck MinerLeft = 2 And PTDots = "1 1 0", "but they do during a crystal mode, left " & MinerLeft
			SetPlayerState "prog0", 0 : ModeStop
			ModeShot 7 : PTTo "nearly", 300
		Case "nearly"
			PTCheck InStr(PTLights, "7y2") > 0 And MinerLeft = 1 And Not MinerOn And PTDots = "1 1 1", "one more hit: the dots are full, the arrow flashes: " & PTLights
			ShowMs = 2400 : PTsaid = "" : ModeShot 7 : PTi = GameTime : PTmost = 0 : PTTo "second", 200
		Case "second"
			If n < 3 And GameTime < PTi + 15000 Then Exit Sub
			PTCheck MinerOn And n = 3 And glf_BIP = 3, "three balls after " & (GameTime - PTi) & " ms: on the playfield " & n & ", in play " & glf_BIP
			If n < 3 Then Dim PTq : For Each PTq In GetBalls : Debug.Print "PT    ball " & PTq.ID & " " & Round(PTq.X) & "," & Round(PTq.Y) & "," & Round(PTq.Z) : Next
			PTCheck PTshow And ShowAt = 0, "a light show started it, and is over" : ShowMs = 0
			PTTo "arrows", 2000
		Case "arrows"
			PTCheck PTsaid = "VO_MinerBall1 ", "the start is announced: " & PTsaid
			PTCheck PTLights = "0y1 1y1 2g1 3g1 4g1 5y1", "three yellow and three green arrows: " & PTLights
			PTCheck ShootAgain.State = 2, "ball save is on"
			PTCheck PTJackpot(0) = 2500000 And PTJackpot(5) = 2500000, "yellow pays 2.5 million"
			PTCheck PTLights = "1y1 2g1 3g1 4g1" And PTJackpot(0) = 0, "a jackpot that is made goes dark and pays no more: " & PTLights
			PTCheck PTJackpot(2) = 5000000 And PTJackpot(3) = 5000000 And PTJackpot(4) = 5000000, "green pays 5 million"
			PTCheck PTLights = "1y1" And PTJackpot(1) = 2500000 And PTLights = "0y1 1y1 2g1 3g1 4g1 5y1", "with all six made, they light again: " & PTLights
			PTCheck ModeReady, "the shots count towards a crystal mode at the same time"
			PTsaid = "" : PTDrain PTa : PTTo "saved", 900
		Case "saved"
			PTgo = -1
			If n < 3 And GameTime < PTt + 9000 Then Exit Sub
			PTCheck MinerOn And n = 3 And glf_BIP = 3, "a drained ball is saved"
			PTCheck PTLights = "0y1 1y1 2g1 3g1 4g1 5y1", "the start of the left crystal stays dark during the multiball: " & PTLights
			PTpts = PTJackpot(1)
			PTCheck ModeNow = -1 And ModeReady And PTpts = 2500000, "no crystal mode starts during the multiball: the shot only pays its jackpot"
			ModeShot 7 : PTCheck MinerLeft = 6, "the next one takes six hits, and none count now"
			PTTo "hoist", 12500 - (GameTime - PTi)
		Case "hoist"
			PTCheck InStr(PTsaid, "VO_Jackpot") > 0, "jackpots are announced: " & PTsaid
			PTCheck ShootAgain.State = 0, "ball save is over"
			For Each what In Array(0, 2, 3, 4, 5) : PTJackpot what : Next
			PTCheck PTLights = "" And PTJackpot(2) = 0 And PTJackpot(0) = 0 And MinerOn, "after the second round they stay dark, and the multiball goes on: " & PTLights
			PTin = -1 : PTMove PTa, 325, 850, -12, -30 : PTTo "hoist2", 350
		Case "hoist2" : PTMove PTb2, 325, 850, -12, -30 : PTTo "hoist3", 100
		Case "hoist3"                   'both leave the hoist, and then wait where they cannot drain
			If n < 3 Then PTCheck False, "a ball got lost at the hoist" : PTTo "end", 0 : Exit Sub
			If PTheld < 3 And GameTime < PTt + 15000 Then Exit Sub
			PTCheck PTheld = 3 And PTin > 0, "two balls at the hoist come back, after " & (GameTime - PTt) & " ms: " & Round(PTa.X) & "," & Round(PTa.Y) & " " & Round(PTb2.X) & "," & Round(PTb2.Y) : PTTo "target", 500
		Case "target"
			PTin = -1 : PTMove PTa, 390, 380, -1, -25 : PTTo "target2", 400
		Case "target2" : PTMove PTb2, 390, 380, -1, -25 : PTTo "target3", 100
		Case "target3"
			If n < 3 Then PTCheck False, "a ball got lost at the target of the center crystal" : PTTo "end", 0 : Exit Sub
			If PTheld < 3 And GameTime < PTt + 15000 Then Exit Sub
			PTCheck PTheld = 3 And PTin > 0, "two balls at the target of the center crystal come back, after " & (GameTime - PTt) & " ms" : PTTo "one", 0
		Case "one"
			ModeNow = 0 : ModeRunning = True : SetPlayerState "prog0", 1
			PTpts = PTNum("ball") : PTDrain PTa : PTTo "two", 2500
		Case "two"
			PTgo = -1
			PTCheck MinerOn And glf_BIP = 2 And n = 2, "one ball drained: two go on, and so does the multiball: " & MinerOn & " " & glf_BIP & " " & n
			PTDrain PTa : PTTo "over", 2500
		Case "over"
			PTgo = -1
			PTCheck Not MinerOn And glf_BIP = 1 And n = 1 And PTNum("ball") = PTpts, "one ball drained: the multiball is over, and the ball goes on: " & MinerOn & " " & glf_BIP & " " & n
			PTCheck ModeNow = 0 And PTLights = "1cp1 4cp1 5cp1", "the crystal mode goes on without jackpots: " & PTLights
			PTCheck PTJackpot(3) = 0, "no jackpots any more"
			ModeStop : PTpath = "" : For n = 1 To 5 : ModeShot 7 : PTpath = PTpath & ", " & PTDots : Next
			PTCheck PTpath = ", 0.64 0 0, 1 0.28 0, 1 0.82 0, 1 1 0.46, 1 1 1", "with six hits the dots fill up slower" & PTpath
			PTCheck MinerLeft = 1 And Not MinerOn, "five hits are not enough for the second one"
			ModeNow = 0 : ModeRunning = True : SetPlayerState "prog0", 1 : ArrowsShow : PTCheck InStr(PTLights, "7y2") > 0, "in a crystal mode the captive ball's insert flashes too: " & PTLights
			ModeShot 7 : PTCheck MinerOn And ModeNow = 0 And ModeRunning, "the sixth starts it, in the middle of a crystal mode, which goes on" : PTi = GameTime : PTTo "again", 3000
		Case "again"
			If n < 3 And GameTime < PTi + 15000 Then Exit Sub
			PTCheck n = 3, "three balls again"
			PTCheck PTLights = "0y1 1cpy1 2g1 3g1 4cpg1 5cpy1", "with all six jackpots lit, and the shots of the mode take turns with them: " & PTLights
			PTCheck PTJackpot(4) = 5000000 + PTS_MODE And HasBit(Progress(0), 4) And PTLights = "0y1 1cpy1 2g1 3g1 5cpy1", "one shot pays for both: " & PTLights
			PTCheck PTJackpot(1) = 2500000 + PTS_MODE And PTJackpot(5) = 2500000 + PTS_MODE + ModeBonus(0) And ModeNow = -1 And Tier(0) = 1 And MinerOn, "the mode can be finished in the multiball, which goes on"
			PTTo "tilt", 500
		Case "tilt"
			If Not glf_gameTilted Then
				If GameTime > PTpts Then PTpts = GameTime + 600 : Glf_KeyDown LeftTiltKey
				Exit Sub
			End If
			PTTo "tilted", 200
		Case "tilted"
			PTCheck Not MinerOn, "a tilt ends it" : PThold = False
			PTMove PTa, 437, 1780, 0, 15 : PTMove PTb2, 437, 1700, 0, 15 : PTMove PTb3, 437, 1620, 0, 15 : PTTo "next", 3000
		Case "next"
			If (glf_gameTilted Or Not BallLive Or Not BallAtPlunger) And GameTime < PTt + 12000 Then Exit Sub
			PTCheck Not glf_gameTilted And glf_BIP = 1 And BallAtPlunger And PTNum("ball") = 2, "all three balls came home, and the next ball waits: ball " & PTNum("ball") & ", in play " & glf_BIP
			PTCheck MinerLeft = 8, "the third one takes eight hits"
			PTTo "end", 0
		Case "end"
			Debug.Print "PT problems " & PTbad : Debug.Print "PT DONE" : PTstate = "done"
	End Select
End Sub
