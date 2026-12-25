' The ore cart: real shots at both wheels. In normal play they are plain targets: a flash, nothing stays lit, it never tips. With a load
' (the last shot of a cart run) both wheels flash white, a hit makes one stay lit until the ball is over, and both make it tip and
' come back level. No ball stays behind at the cart.
Dim PTstate, PTt, PTbad, PTpts, PTi, PTtop, PTstuck, PTsince, PTball, PTflash, PTlow, PThigh
PTflash = 0 : PTlow = 9 : PThigh = 0
PTstate = "start" : PTt = 0 : PTbad = 0 : PTi = 0 : PTtop = 0 : PTstuck = 0 : PTsince = 0
Sub PTCheck(ok, what)
	If ok Then Debug.Print "PT ok " & what Else PTbad = PTbad + 1 : Debug.Print "PT FAIL " & what
End Sub
Sub PTTo(s, ms) : PTstate = s : PTt = GameTime + ms : End Sub
Sub PTPut(x, y, vx, vy)
	Dim b : Set b = PTLive
	If b Is Nothing Then Exit Sub
	b.X = x : b.Y = y : b.Z = 25 : b.VelX = vx : b.VelY = vy : b.VelZ = 0 : b.AngMomX = 0 : b.AngMomY = 0 : b.AngMomZ = 0
End Sub
Sub PTShoot(at, from, v)        'at a place on the cart's front (-29 and 29 are the wheels), from this far to the left of it
	Dim x, y, d, c, s : c = Cos(0.349) : s = Sin(0.349) : x = at + from : y = -150 : d = Sqr(from * from + 141 * 141)
	PTPut 675.8 + x * c + y * s, 542.4 + x * s - y * c, v * (-from * c + 141 * s) / d, v * (-from * s - 141 * c) / d
End Sub
Function PTDark : PTDark = (OreMask = 0 And OreGlowL.State + OreGlowR.State = 0 And OreTub_CrystalL.BlendDisableLighting < 0.2 And OreTub_CrystalR.BlendDisableLighting < 0.2) : End Function
Sub PTLoad : RunCart = 0 : RunOn = True : RunShot = -1 : RunNext = GameTime + 90000 : ArrowsShow : End Sub
Sub PT
	Dim b
	If PTstate = "done" Or Not PTReady Then Exit Sub
	SetPlayerState "lamp", 0.5
	For b = 0 To 8 : SetPlayerState "gem_n" & b, 0 : Next
	If OreTip > PTtop Then PTtop = OreTip
	b = OreGlowL.State + 2 * OreGlowR.State : If b > PTflash Then PTflash = b
	If b < PTlow Then PTlow = b
	If b > PThigh Then PThigh = b
	Set b = PTLive
	If PTstate = "many" And Not b Is Nothing Then
		If Abs(b.X - 676) < 130 And Abs(b.Y - 520) < 130 And Abs(b.VelX) + Abs(b.VelY) < 0.3 Then PTsince = PTsince + 1 Else PTsince = 0
		If PTsince = 100 Then PTstuck = PTstuck + 1 : Debug.Print "PT stuck at " & Round(b.X) & "," & Round(b.Y) & "," & Round(b.Z)
	End If
	If GameTime < PTt Then
		If PTstate = "loaded" Or PTstate = "load" Or (PTstate = "drained" And PTt - GameTime < 3000) Then PTPut 450, 700, 0, 0
		Exit Sub
	End If
	Select Case PTstate
		Case "start" : PTPut 450, 700, 0, 0 : PTTo "left", 300
		Case "left" : PTCheck PTDark, "the cart starts dark" : PTpts = GetPlayerState("score") : PTflash = 0 : PTShoot -29, 0, 22 : PTTo "right", 900
		Case "right"
			PTCheck PTflash = 1 And PTDark, "in normal play the left half flashes, and is dark again: " & PTflash
			PTCheck GetPlayerState("score") = PTpts + PTS_TARGET, "and pays a target: " & (GetPlayerState("score") - PTpts)
			PTflash = 0 : PTShoot 29, 0, 22 : PTTo "plain", 1500
		Case "plain"
			PTCheck PTflash = 2 And PTDark And PTtop = 0 And OreState = 0, "the right half too, and the cart does not tip: " & PTflash
			PTi = 0 : PTTo "many", 0
		Case "many"                 'every part of the front, from both sides, soft and hard
			If PTi = 40 Then PTCheck PTstuck = 0, "40 shots along the front of the cart, " & PTstuck & " balls stuck" : PTCheck PTtop = 0 And PTDark, "and none of them tips it" : PTTo "load", 1500 : PTPut 450, 700, 0, 0 : Exit Sub
			PTsince = 0 : PTShoot -70 + 14 * (PTi Mod 10) + 7 * (PTi \ 20), 120 * ((PTi \ 10) Mod 2) - 60, 8 + 9 * (PTi Mod 5) : PTi = PTi + 1 : PTTo "many", 1300
		Case "load" : PTLoad : PTlow = 9 : PThigh = 0 : PTTo "loaded", 1500
		Case "loaded"
			PTCheck OreLoaded And PTlow = 0 And PThigh = 3 And ShotWheelL.State = 2 And ShotWheelR.State = 2 And ArrowOne(9) = WHITE And ArrowOne(10) = WHITE, "with a load both halves flash together, and both inserts in white: " & PTlow & " " & PThigh
			PTShoot -29, 0, 22 : PTTo "lit", 500
		Case "lit"
			PTCheck OreMask = 1 And OreGlowL.State = 1 And OreTub_CrystalL.BlendDisableLighting > 0.5 And ShotWheelL.State = 1 And ShotWheelR.State = 2, "a ball at the left wheel makes that half and its insert stay lit: " & OreMask
			PTShoot -29, 0, 22 : PTpts = GetPlayerState("score") : PTTo "again", 500
		Case "again"
			PTCheck OreMask = 1 And OreState = 0 And GetPlayerState("score") = PTpts + PTS_TARGET, "a second hit on it only pays a target: " & (GetPlayerState("score") - PTpts)
			PTball = CLng(GetPlayerState("ball")) : PTPut 527, 1780, 0, 8 : PTTo "drained", 9000
		Case "drained"
			PTCheck CLng(GetPlayerState("ball")) = PTball + 1 And PTDark, "the next ball starts with a dark cart: ball " & GetPlayerState("ball")
			PTLoad : PTTo "back", 400
		Case "back"
			PTCheck OreMask = 0 And ShotWheelL.State = 2 And ShotWheelR.State = 2, "a new run starts with neither wheel lit: " & OreMask : PTShoot -29, 0, 22 : PTTo "back2", 700
		Case "back2"
			PTtop = 0 : PTShoot 29, 0, 22 : PTTo "dump", 700          'soon: the ball can be in the drain a second after the hit
		Case "dump"
			PTCheck OreState >= 2 And PTtop > 0 And Not RunOn And CLng(GetPlayerState("ship0")) = 1, "a ball at the right wheel makes it tip and finishes the run: state " & OreState & ", tip " & Round(PTtop)
			PTPut 450, 700, 0, 0 : PTTo "level", 3500
		Case "level"
			PTCheck PTtop = ORE_ANGLE And OreState = 0 And OreTip = 0 And OreTub_Wood.RotX = 0 And Not OreTimer.Enabled, "it tips " & PTtop & " degrees and is level again"
			PTCheck PTDark, "and dark"
			Debug.Print "PT problems " & PTbad : Debug.Print "PT DONE" : PTstate = "done"
	End Select
End Sub
