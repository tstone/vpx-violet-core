' The ore cart: real shots at both wheels. Each one lights its half, there is no time limit, both together make it dump and come back level,
' it stays lit over a drain, and no ball stays behind at the cart.
Dim PTstate, PTt, PTbad, PTpts, PTi, PTtop, PTstuck, PTsince, PTball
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
Sub PT
	Dim b
	If PTstate = "done" Or Not PTReady Then Exit Sub
	SetPlayerState "lamp", 0.5
	For b = 0 To 8 : SetPlayerState "gem_n" & b, 0 : Next
	If OreTip > PTtop Then PTtop = OreTip
	Set b = PTLive
	If PTstate = "many" And Not b Is Nothing Then
		If Abs(b.X - 676) < 130 And Abs(b.Y - 520) < 130 And Abs(b.VelX) + Abs(b.VelY) < 0.3 Then PTsince = PTsince + 1 Else PTsince = 0
		If PTsince = 100 Then PTstuck = PTstuck + 1 : Debug.Print "PT stuck at " & Round(b.X) & "," & Round(b.Y) & "," & Round(b.Z)
	End If
	If GameTime < PTt Then
		If PTstate = "wait" Then PTPut 450, 700, 0, 0
		Exit Sub
	End If
	Select Case PTstate
		Case "start" : PTPut 450, 700, 0, 0 : PTTo "left", 300
		Case "left" : PTCheck OreMask = 0 And OreGlowL.State + OreGlowR.State = 0, "the cart starts dark" : PTpts = GetPlayerState("score") : PTShoot -29, 0, 22 : PTTo "lit", 500
		Case "lit"
			PTCheck OreMask = 1 And OreGlowL.State = 1 And OreGlowR.State = 0 And OreTub_CrystalL.BlendDisableLighting > 0.5 And OreTub_CrystalR.BlendDisableLighting < 0.2, "a ball at the left wheel lights the left half: " & OreMask
			PTCheck GetPlayerState("score") = PTpts + PTS_SHOT, "and pays a shot: " & (GetPlayerState("score") - PTpts)
			PTShoot -29, 0, 22 : PTpts = GetPlayerState("score") : PTTo "again", 500
		Case "again" : PTCheck OreMask = 1 And OreState = 0 And GetPlayerState("score") = PTpts + PTS_TARGET, "a second hit on it only pays a target: " & (GetPlayerState("score") - PTpts) : PTTo "wait", 14000
		Case "wait" : PTCheck OreMask = 1, "it is still lit after 14 seconds" : PTpts = GetPlayerState("score") : PTtop = 0 : PTShoot 29, 0, 22 : PTTo "dump", 1100
		Case "dump"
			PTCheck OreState >= 2 And PTtop > 0, "a ball at the right wheel makes it dump: state " & OreState & ", tip " & Round(PTtop)
			PTCheck GetPlayerState("score") = PTpts + PTS_SHOT + PTS_DUMP, "and pays: " & (GetPlayerState("score") - PTpts)
			PTPut 450, 700, 0, 0 : PTTo "level", 2600
		Case "level"
			PTCheck PTtop = ORE_ANGLE And OreState = 0 And OreTip = 0 And OreTub_Wood.RotX = 0 And Not OreTimer.Enabled, "it tips " & PTtop & " degrees and is level again"
			PTCheck OreMask = 0 And OreGlowL.State + OreGlowR.State = 0, "and dark"
			PTi = 0 : PTTo "many", 0
		Case "many"                 'every part of the front, from both sides, soft and hard
			If PTi = 40 Then PTCheck PTstuck = 0, "40 shots along the front of the cart, " & PTstuck & " balls stuck" : PTTo "keep", 3500 : PTPut 450, 700, 0, 0 : Exit Sub
			PTsince = 0 : PTShoot -70 + 14 * (PTi Mod 10) + 7 * (PTi \ 20), 120 * ((PTi \ 10) Mod 2) - 60, 8 + 9 * (PTi Mod 5) : PTi = PTi + 1 : PTTo "many", 1300
		Case "keep"
			If OreState > 0 Then Exit Sub
			OreMask = 0 : OreHit 1 : PTball = CLng(GetPlayerState("ball")) : PTPut 527, 1780, 0, 8 : PTTo "drained", 9000
		Case "drained"
			PTCheck CLng(GetPlayerState("ball")) = PTball + 1 And OreMask = 2 And OreGlowR.State = 1, "the right half is still lit on the next ball: " & OreMask & ", ball " & GetPlayerState("ball")
			Debug.Print "PT problems " & PTbad : Debug.Print "PT DONE" : PTstate = "done"
	End Select
End Sub
