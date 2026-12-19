' Earns a gem rush and checks when it starts: after the mode that is running, and only with a ball in play. Then plays it.
Dim PTstate, PTt, PTbad, PTb, PTpts, PTdark, PTbright, PTfirst
PTstate = "plunge" : PTt = 0 : PTbad = 0 : PTdark = 0 : PTbright = 0
Sub PTCheck(ok, what)
	If ok Then Debug.Print "PT ok " & what Else PTbad = PTbad + 1 : Debug.Print "PT FAIL " & what
End Sub
Sub PTHold(x, y)
	Set PTb = PTLive
	If PTb Is Nothing Then Exit Sub
	PTb.X = x : PTb.Y = y : PTb.Z = 25 : PTb.VelX = 0 : PTb.VelY = 0 : PTb.VelZ = 0
End Sub
Sub PTTo(s, ms) : PTstate = s : PTt = GameTime + ms : End Sub
Sub PTGem(color)
	SetPlayerState "gems_lit", 1 : SetPlayerState "gem_color0", color : GemShot 0
End Sub
Sub PTEarn               'the third set
	SetPlayerState "gem_sets", 2 : SetPlayerState "gem_have0", 1 : SetPlayerState "gem_have1", 1 : SetPlayerState "gem_have2", 0
	SetPlayerState "cart", 0 : PTGem 2
	SetPlayerState "gems_lit", 18 : SetPlayerState "gem_color1", 1 : SetPlayerState "gem_color4", 2 : GemsShow
End Sub
Function PTGems(want)    'True if every gem insert is in this state
	Dim l : PTGems = True
	For Each l In GemLights : If l.State <> want Then PTGems = False
	Next
End Function
Sub PT
	If PTstate = "done" Then Exit Sub
	If GameTime > 120000 Then Debug.Print "PT FAIL stuck at " & PTstate : Debug.Print "PT DONE" : PTstate = "done" : Exit Sub
	If PTstate <> "drained" And Not PTReady Then Exit Sub
	If PTstate <> "plunge" And PTstate <> "lane" And PTstate <> "drained" And PTstate <> "next" Then PTHold 450, 700
	If RushCart_Crystal.BlendDisableLighting < 0.1 Then PTdark = PTdark + 1
	If RushCart_Crystal.BlendDisableLighting > 2.9 And RushGlow.State = 1 Then PTbright = PTbright + 1
	If GameTime < PTt Then Exit Sub
	Select Case PTstate
		Case "plunge"
			If Not BallAtPlunger Then Exit Sub
			PTEarn : PTdark = 0 : PTbright = 0 : PTTo "lane", 4500
		Case "lane"
			PTCheck PTNum("rush_ready") = 1 And Not RushOn, "earned with the third set, and waits while the ball is at the plunger"
			PTCheck PTdark > 20 And PTbright > 20 And CartShows = 1, "the crystal in the cart flashes"
			ModeRunning = True : PTTo "mode", 5000
		Case "mode"
			PTCheck MusicLive And Not RushOn And CartShows = 1, "in play, it waits for the mode and keeps flashing"
			ModeRunning = False : PTfirst = GameTime : PTTo "wait", 2700
		Case "wait" : PTCheck Not RushOn, "not yet after 2.7 seconds" : PTTo "start", 0
		Case "start"
			If Not RushOn Then Exit Sub
			PTCheck GameTime - PTfirst < 3300, "starts " & (GameTime - PTfirst) & " ms after the mode"
			PTCheck PTGems(2) And CartShows = 2 And RushGlow.State = 1, "all six gems flash, the crystal is bright"
			PTfirst = GameTime : PTpts = GetPlayerState("score") : GemShot 3 : GemShot 3 : GemShot 5
			PTCheck GetPlayerState("score") = PTpts + 3 * PTS_RUSH And PTGems(2), "three gem shots pay double, also the same one twice"
			PTCheck PTNum("cart") = 4 And PTNum("gem_sets") = 3 And PTNum("gem_have0") + PTNum("gem_have1") + PTNum("gem_have2") = 0, "they fill the cart but not a set"
			GemsDeal GEMS_DIG : PTCheck PTGems(2) And PTNum("gems_lit") <> 18, "D-I-G in between adds gems for later"
			SetPlayerState "gems_lit", 18 : PTTo "panel", 4000
		Case "panel" : PTCheck InStr(PanelMessage.Text, "GEM RUSH  1") = 1, "the panel counts down: " & PanelMessage.Text : PTTo "end", 0
		Case "end"
			If RushOn Then Exit Sub
			PTCheck Abs(GameTime - PTfirst - RUSH_SECONDS * 1000) < 300, "over after " & (GameTime - PTfirst) & " ms"
			PTCheck GemLights(1).State = 1 And GemLights(4).State = 1 And GemLights(0).State = 0 And GemPainted(1) = 1 And GemPainted(4) = 2, "the gems from before are back in their colors"
			PTCheck CartShows = 0 And RushGlow.State = 0, "the crystal rests"
			ModeRunning = True : PTEarn : PTTo "lose", 500
		Case "lose"
			Set PTb = PTLive : PTb.X = 527 : PTb.Y = 1780 : PTb.VelY = 8 : PTstate = "drained" : PTt = GameTime + 1000 : ModeRunning = False
		Case "drained"
			If Not BallAtPlunger Then Exit Sub
			PTTo "next", 4000
		Case "next"
			PTCheck PTNum("rush_ready") = 1 And CartShows = 1 And Not RushOn, "a drain keeps it for the next ball"
			PTTo "again", 3600
		Case "again"
			PTCheck RushOn, "which starts it"
			GemsDeal GEMS_DIG : OnTilt Null : PTCheck Not RushOn And CartShows = 0 And Not PTGems(2), "a tilt ends it"
			Debug.Print "PT problems " & PTbad : Debug.Print "PT DONE" : PTstate = "done"
	End Select
End Sub
Function PTNum(key) : PTNum = CLng(GetPlayerState(key)) : End Function
