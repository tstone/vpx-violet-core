' Lets the lantern burn down to nothing, and charges it again with both spinners: score bonus, TOO DARK, general illumination, modes, and the gems that fade away
' while it is dark.
Dim PTstate, PTt, PTbad, PTb, PTpts, PTfrom, PTlamp, PTflameL, PTflameR
PTflameL = False : PTflameR = False
Dim PTdim, PTfade : PTdim = 1 : PTfade = -1
PTstate = "lane" : PTt = 0 : PTbad = 0
Sub PTCheck(ok, what)
	If ok Then Debug.Print "PT ok " & what Else PTbad = PTbad + 1 : Debug.Print "PT FAIL " & what
End Sub
Sub PTHold
	Set PTb = PTLive
	If PTb Is Nothing Then Exit Sub
	PTb.X = 450 : PTb.Y = 700 : PTb.Z = 25 : PTb.VelX = 0 : PTb.VelY = 0 : PTb.VelZ = 0
End Sub
Sub PTTo(s, ms) : PTstate = s : PTt = GameTime + ms : End Sub
Sub PTSet(level) : SetPlayerState "lamp", level : End Sub
Function PTPoints(n) : PTpts = GetPlayerState("score") : AddScore n : PTPoints = GetPlayerState("score") - PTpts : End Function
Function PTNear(a, b) : PTNear = Abs(a - b) < 0.02 : End Function
Sub PTShoot(x, y, vx, vy)
	Set PTb = PTLive : PTb.X = x : PTb.Y = y : PTb.Z = 25 : PTb.VelX = vx : PTb.VelY = vy : PTb.VelZ = 0
	PTb.AngMomX = 0 : PTb.AngMomY = 0 : PTb.AngMomZ = 0
End Sub
Sub PT
	Dim i
	If PTstate = "done" Then Exit Sub
	If LampSpinL.State > 0 Then PTflameL = True
	If LampSpinR.State > 0 Then PTflameR = True
	If PTstate = "fade" And GemFading >= 0 Then If GemSpotLight(GemFading).State < PTdim Then PTdim = GemSpotLight(GemFading).State
	If GameTime > 110000 Then PTCheck False, "stuck at " & PTstate : PTstate = "end" : PTt = 0
	If Not PTReady Then Exit Sub
	If PTstate <> "lane" And PTstate <> "plunger" And PTstate <> "left" And PTstate <> "right" Then PTHold
	If GameTime < PTt Then Exit Sub
	Select Case PTstate
		Case "lane"
			If Not BallAtPlunger Then Exit Sub
			PTCheck LampLevel = LAMP_START And PTNear(GIWarm.State, GI_DARKEST + (1 - GI_DARKEST) * 0.7) And PTNear(gi1.State, GIWarm.State), "starts at " & LampLevel & " and waits at the plunger, light " & GIWarm.State
			PTTo "plunger", 300
		Case "plunger"
			PTCheck PlungeLamp.State = 2 And PlungeLamp.BlinkInterval = PLUNGE_BLINK, "the plunger lane light blinks while the ball waits: " & PlungeLamp.State & " " & PlungeLamp.BlinkInterval & " " & BallAtPlunger
			PTHold : PTTo "burn", 1000 : PTflameL = False : PTflameR = False      'the light show before the game lit them
		Case "burn" : OnBallSaved Array("test") : PlungeLamp_Timer : PTCheck PlungeLamp.State = 2 And PlungeLamp.BlinkInterval = PLUNGE_FAST, "and flashes fast after a save" : PlungeSaved = 0 : PTfrom = GameTime : PTlamp = LampLevel : PTTo "burned", 9000
		Case "burned"
			PTCheck PTNear(PTlamp - LampLevel, (GameTime - PTfrom) / 1000 / LAMP_SECONDS), "burns " & Round(PTlamp - LampLevel, 3) & " in " & (GameTime - PTfrom) & " ms"
			PTCheck PTPoints(1000) = 1000 And ModeMayStart, "normal points, modes may start"
			PTSet 0.85 : PTTo "ten", 150
		Case "ten"
			PTCheck PTPoints(1000) = 1000 And GemsEvery = CLng(GEMS_SLOW - (GEMS_SLOW - GEMS_FAST) * 0.85), "at 85%: no more points, a gem every " & GemsEvery & " hits"
			PTSet 0.89 : LampCharge : PTTo "fifteen", 150
		Case "fifteen"
			PTCheck PTPoints(1000) = 1000 And GemsEvery = CLng(GEMS_SLOW - (GEMS_SLOW - GEMS_FAST) * 0.9), "at 90%: a gem every " & GemsEvery & " hits"
			For i = 1 To 20 : LampCharge : Next : PTCheck LampLevel = 1, "never more than full" : PTSet 0.01 : PTTo "out", 1600
		Case "out"
			PTCheck LampLevel = 0 And LampOut And LampDark.State = 2 And PTNear(GIWarm.State, GI_DARKEST) And PTNear(Spot1.State, SPOT_DARKEST) And LampGlass.State = 0, "empty: too dark, light " & GIWarm.State
			PTCheck Not ModeMayStart And ShotLeftOrbit.State = 2 And ShotRightOrbit.State = 2, "no modes, both spinner arrows flash"
			PTCheck Not HoistOpen, "and no cart run"
			For i = 0 To GEM_SPOTS - 1 : SetPlayerState "gem_n" & i, 0 : Next
			For Each i In Array(1, 3, 6) : SetPlayerState "gem_n" & i, 1 : SetPlayerState "gem_color" & i, 0 : Next
			SetPlayerState "dark_ms", 0 : GemsShow : PTfrom = GameTime : PTdim = 1 : PTTo "fade", 5000
		Case "fade"
			If GemsLit = 3 And GemFading < 0 And GameTime < PTfrom + 9000 Then Exit Sub
			If GemFading >= 0 And PTfade < 0 Then PTfade = GemFading : PTCheck GameTime - PTfrom > 5200 And GameTime - PTfrom < 5900, "after " & (GameTime - PTfrom) & " ms of dark a gem starts to fade"
			If GemsLit = 3 And GameTime < PTfrom + 9000 Then Exit Sub
			PTCheck GemsLit = 2 And GemN(PTfade) = 0 And GameTime - PTfrom > 7700 And GameTime - PTfrom < 8400 And PTdim < 0.25 And GemSpotLight(PTfade).State = 0, "and is gone after " & (GameTime - PTfrom) & " ms; it had dimmed to " & Round(PTdim, 2)
			SetPlayerState "dark_ms", 7000 : PTTo "fade2", 200
		Case "fade2"
			PTCheck GemFading >= 0, "the next one fades" : PTfade = GemFading : SetPlayerState "lamp_out", 0 : PTSet 0.05 : PTTo "fade3", 200
		Case "fade3"
			PTCheck GemFading = -1 And GemsLit = 2 And GemSpotLight(PTfade).State = 1 And CLng(GetPlayerState("dark_ms")) = 0, "light brings it back: " & GemSpotLight(PTfade).State
			PTSet 0 : SetPlayerState "lamp_out", 1 : SetPlayerState "dark_ms", 7900 : PTTo "fade4", 500
		Case "fade4"
			PTCheck GemsLit = 1, "another one goes" : SetPlayerState "dark_ms", 7900 : PTTo "fade5", 500
		Case "fade5"
			PTCheck GemsLit = 1 And GemFading = -1, "but the last one stays"
			PTTo "panel", 500
		Case "panel"
			PTCheck Not PanelMessage.Visible, "the panel says nothing about it, the red insert does"
			For i = 1 To 4 : LampCharge : Next : PTCheck LampOut, "four turns are not enough"
			LampGlass_Timer : PTCheck LampFlame_Lit.Opacity > 150 And LampFlame.State > 0.7, "the lantern flares with a spinner, " & Round(LampFlame_Lit.Opacity) & "%"
			LampCharge : LampCharge : PTTo "back", 150
		Case "back"
			PTCheck LampFlame_Lit.Opacity < 180, "and settles again"
			PTCheck ModeMayStart And LampDark.State = 0 And ShotLeftOrbit.State = 0 And Not LampOut, "back after six"
			PTCheck Not PTflameL And Not PTflameR, "the flames under the spinners are dark" : PTSet 0.3 : PTlamp = 0.3 : PTShoot 148, 985, -5, -40 : PTTo "left", 1500
		Case "left" : PTCheck LampLevel > 0.32, "the left spinner charges it from 0.3 to " & Round(LampLevel, 2) : PTCheck PTflameL And Not PTflameR And LampSpinL.State = 0, "its flame flashed, and is dark again" : PTSet 0.3 : PTShoot 600, 420, -4, -30 : PTTo "right", 1500
		Case "right"
			PTCheck LampLevel > 0.32, "the right spinner from 0.3 to " & Round(LampLevel, 2)
			PTCheck PTflameR And LampSpinR.State = 0, "its flame flashed, and is dark again"
			SetPlayerState "lamp_lows", 1 : SetPlayerState "said_VO_Lantern", 0 : SetPlayerState "lamp_low", 1 : PTSet 0.6 : PTTo "up", 400
		Case "up"
			PTCheck CLng(GetPlayerState("lamp_low")) = 0 And CLng(GetPlayerState("said_VO_Lantern")) = 0, "filled up again after the first callout, and nothing said yet"
			PTSet 0.29 : PTTo "again", 400
		Case "again"
			PTCheck CLng(GetPlayerState("said_VO_Lantern")) = 1 And CLng(GetPlayerState("lamp_lows")) = 2, "low again: keep your lantern lit"
			PTstate = "end"
		Case "end" : Debug.Print "PT problems " & PTbad : Debug.Print "PT DONE" : PTstate = "done"
	End Select
End Sub
