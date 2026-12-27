' The events for the toys of a cabinet (DOF.md). Every one has to come when its thing happens, the ones that last have to end with it, and after a
' tilt, a pause and the overload of the finale nothing may be left on. It counts the events itself, so it needs no DOF.
ShowMs = 1200
Dim PTs, PTt, PTb, PTbad, PTc(152), PTnudge, PTheld      'PTheld: the ball stays where it is, so it does nothing by itself
PTheld = False
PTs = "start" : PTt = 0 : PTbad = 0 : PTnudge = 0
Sub PTCheck(ok, what)
	If ok Then Debug.Print "PT ok " & what Else PTbad = PTbad + 1 : Debug.Print "PT FAIL " & what & " | on: " & PTOn
End Sub
Sub PTTo(s, ms) : PTs = s : PTt = GameTime + ms : PTMark : End Sub
Sub PTMark : Dim i : For i = 101 To TOY_LAST : PTc(i) = CLng(ToyCount(i)) : Next : End Sub
Function PTCame(n) : PTCame = CLng(ToyCount(n)) - PTc(n) : End Function
Function PTOn                   'all that is on now
	Dim i : PTOn = ""
	For i = 101 To TOY_LAST : If ToyOn(i) Then PTOn = PTOn & " " & i
	Next
	PTOn = Trim(PTOn)
End Function
Sub PTPut(x, y, vx, vy)
	Set PTb = PTLive : If PTb Is Nothing Then Exit Sub
	PTb.X = x : PTb.Y = y : PTb.Z = 25 : PTb.VelX = vx : PTb.VelY = vy : PTb.VelZ = 0 : PTb.AngMomX = 0 : PTb.AngMomY = 0 : PTb.AngMomZ = 0
End Sub
Sub PTCame1(n, what) : PTCheck PTCame(n) = 1, n & " " & what & ": " & PTCame(n) : End Sub
Sub PT
	Dim i, b
	If PTs = "done" Then Exit Sub
	If GameTime > 110000 Then PTCheck False, "stuck at " & PTs & ", tilted " & glf_gameTilted & ", in play " & glf_BIP : For Each b In GetBalls : Debug.Print "PT   ball at " & Round(b.X) & "," & Round(b.Y) & "," & Round(b.Z) : Next : PTs = "end" : PTt = 0
	If PTs <> "tilt" And PTs <> "tilted" And PTs <> "next" And PTs <> "next2" And PTs <> "dark" And PTs <> "dark2" And PTs <> "dead" And PTs <> "end" Then
		If Not PTReady Then Exit Sub
		SetPlayerState "gem_hits", 0
		If PTs <> "lamp" Then SetPlayerState "lamp", 0.8
	End If
	If PTheld Then PTPut 450, 1000, 0, 0
	If GameTime < PTt Then Exit Sub
	Select Case PTs
		Case "start"
			PTCheck ToyCount(106) > 0 And PTOn = "140", "a game: a ball came out of the trough, and only the game is on"
			PTheld = True : Glf_KeyDown LeftFlipperKey : PTTo "flip", 100
		Case "flip" : PTCheck PTOn = "101 140", "the left flipper is held" : Glf_KeyUp LeftFlipperKey : Glf_KeyDown RightFlipperKey : PTTo "flip2", 100
		Case "flip2" : PTCheck PTOn = "102 140", "then the right one" : Glf_KeyUp RightFlipperKey : PTTo "flip3", 100
		Case "flip3" : PTCheck PTOn = "140", "and none" : PTheld = False : PTPut 330, 1560, -25, 0 : PTTo "slingL", 700
		Case "slingL" : PTCheck PTCame(103) >= 1, "103 left slingshot: " & PTCame(103) : PTPut 560, 1560, 25, 0 : PTTo "slingR", 700
		Case "slingR" : PTCheck PTCame(104) >= 1, "104 right slingshot: " & PTCame(104) : PTPut 490, 520, 0, -25 : PTTo "kick", 700
		Case "kick" : PTCheck PTCame(105) >= 1, "105 kicking target: " & PTCame(105) : PTPut 325, 850, -12, -30 : PTTo "hoist", 3000
		Case "hoist" : PTCheck PTCame(108) >= 1, "108 hoist coil: " & PTCame(108) : PTheld = True : GateTarget_Hit : PTTo "gate", 500
		Case "gate" : PTCame1 110, "diverter" : GateForget : PTMark : ForkFor = FORK_LODE : ForkCatch : PTCame1 109, "fork, up" : PTTo "fork", 300
		Case "fork" : PTCame1 109, "and down" : PTMark
			For i = 0 To 2 : SetPlayerState "gem_n" & i, 1 : SetPlayerState "gem_color" & i, i : SetPlayerState "cart" & i, 0 : GemShot i : Next
			SpinnerClick Spinner001, 0 : SpinnerClick Spinner002, 1
			PTCheck PTCame(131) = 1 And PTCame(132) = 1 And PTCame(133) = 1, "131 to 133 a gem of each color" : PTCheck PTCame(134) = 1 And PTCame(135) = 1, "134 and 135 the spinners"
			PTMark : SkillOn = True : SkillShot 2 : PTCame1 127, "skill shot"
			PTMark : ExtraBall : PTCame1 129, "extra ball"
			PTMark : CartShip 0 : PTCame1 128, "a cart ships"
			PTMark : For i = 0 To 2 : CrystalDone i : Next
			PTCheck PTCame(121) = 1 And PTCame(122) = 1 And PTCame(123) = 1, "121 to 123 each crystal"
			PTMark : ResJackpot 1 : PTCame1 126, "Resonance jackpot"
			ModeStop : ManaMask = 15 : MagnetReady = 0 : MagnetFire : PTTo "mana", 200
		Case "mana" : PTCheck ToyOn(120), "120 the big throw is on" : PTTo "mana2", 6000
		Case "mana2" : PTCheck PTOn = "140", "and it ends" : WellAwake = False
			ModeStart 0 : PTTo "mode0", 100
		Case "mode0" : PTCheck PTOn = "140 141", "141 the teal crystal's mode" : ModeStop : ModeStart 1 : PTTo "mode1", 100
		Case "mode1" : PTCheck PTOn = "140 142", "142 the purple one" : ModeStop : ResOn = True : PTTo "res", 100
		Case "res" : PTCheck PTOn = "140 143", "143 Resonance" : ResEnd : ShowStop : RunBegin 1 : PTTo "run", 100
		Case "run" : PTCheck PTOn = "130 140 145", "130 the hoist takes the purple cart, 145 its run" : PTTo "run2", 4000
		Case "run2" : PTCheck PTOn = "140 145", "the hoist stops, the run goes on" : RunStop : RunBegin 2 : PTTo "run3", 100
		Case "run3" : PTCheck PTOn = "130 140 146", "146 the cobalt cart" : RunStop : ShowStop : RushOn = True : PTTo "rush", 100
		Case "rush" : PTCheck PTOn = "140 147", "147 gem rush" : RushOn = False : SetPlayerState "lamp", 0.0001 : PTTo "lamp", 200
		Case "lamp" : PTCheck PTOn = "140 149", "149 the lantern is out" : SetPlayerState "lamp", 1 : SetPlayerState "lamp_out", 0 : PTTo "miner", 100
		Case "miner" : PTCheck PTOn = "140", "and burns again" : MinerOn = True : MinerMade = 0 : PTTo "miner2", 100
		Case "miner2" : PTCheck ToyOn(148), "148 the miner's multiball" : PTMark : For i = 0 To 8 : MinerJackpot i : Next : PTCheck PTCame(125) > 0, "125 its jackpots: " & PTCame(125) : Glf_KeyDown RightFlipperKey : PTTo "pause", 100
		Case "pause" : i = PTOn : Table1_Paused : PTCheck PTOn = "", "nothing is on in a pause" : Table1_UnPaused : ToyTick : PTCheck PTOn = i And ToyOn(102), "and all of it is back afterwards: " & i : PTTo "tilt", 0
		Case "tilt"
			If Not glf_gameTilted Then
				If GameTime > PTnudge Then PTnudge = GameTime + 700 : Glf_KeyDown LeftTiltKey : Glf_KeyUp LeftTiltKey
				Exit Sub
			End If
			PTheld = False : PTTo "tilted", 150           'only now, or it drains first and the next ball waits at the plunger
		Case "tilted" : PTCheck PTOn = "", "a tilt switches everything off, also a flipper that is held" : Glf_KeyUp RightFlipperKey : PTTo "next", 500
		Case "next"
			If glf_gameTilted Or PTCame(106) = 0 Or Not BallAtPlunger Then Exit Sub
			PTs = "next2" : PTt = GameTime + 200              'no PTTo: it counts from the tilt
		Case "next2"
			PTCheck PTOn = "140" And PTCame(106) >= 1, "the next ball: the game is on again" : PTheld = True : AutoPlunge PTb : PTCame1 107, "auto plunge" : OnBallSaved Array("", Null) : PTCame1 136, "ball saved" : PTTo "finale", 600
		Case "finale" : LodeStart : PTTo "suck", 100
		Case "suck" : PTCheck PTOn = "140 150", "150 the lights run into the well" : LodeAt = LodeAt - 2900 : PTTo "burst", 300
		Case "burst" : PTCame1 124, "the well bursts" : PTCheck PTOn = "140 151", "151 the Mother Lode" : LodeAt = GameTime - LODE_GO_MS - 100 : PTTo "lode", 100
		Case "lode" : LodeHitAt(0) = 0 : For i = 0 To 6 : LodeShot i : Next
			PTCheck PTCame(131) > 0 And PTCame(131) = PTCame(133), "its shots give all three colors" : LodeAt = GameTime - LODE_GO_MS - 4 * LODE_PHASE_MS : Glf_KeyDown LeftFlipperKey : PTTo "over", 200
		Case "over" : PTCheck PTOn = "101 140 152", "152 overload" : LodeAt = LodeAt - LODE_GLOW_MS - LODE_FADE_MS : PTTo "dark", 200
		Case "dark" : PTCheck PowerOff, "the lights are out" : PTTo "dark2", 0
		Case "dark2" : PTs = "dead" : PTt = GameTime + 0
		Case "dead" : PTTo "end", LODE_FADE_MS + 600
		Case "end"
			PTCheck PTOn = "", "and with the mine the whole cabinet, also a flipper that is held" : Glf_KeyUp LeftFlipperKey
			PTCheck CLng(ToyCount(137)) > 0, "137 drains: " & ToyCount(137)
			Debug.Print "PT DOF is " & B2SOn & ", came:" : For i = 101 To TOY_LAST : If CLng(ToyCount(i)) > 0 Then Debug.Print "PT   " & i & " x" & ToyCount(i)
			Next
			Debug.Print "PT problems " & PTbad : Debug.Print "PT DONE" : PTs = "done"
	End Select
End Sub
