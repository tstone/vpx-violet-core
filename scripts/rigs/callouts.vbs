' Checks the callouts: one at the start of a game, the others once per player, never two at a time, and the music goes down under them.
Dim PTstate, PTt, PTbad, PTb, PTsaid, PTwas, PTlow, PTover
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
Sub PTGem : SetPlayerState "gems_lit", 1 : SetPlayerState "gem_color0", 0 : GemsShow : GemShot 0 : End Sub
Sub PT
	If PTstate = "done" Then Exit Sub
	If CalloutEnd <> PTwas Then
		If GameTime < PTwas Then PTover = PTover + 1
		PTwas = CalloutEnd : PTsaid = PTsaid & SfxName & " "
	End If
	If MusicNow <> "" And MusicDuck < PTlow Then PTlow = MusicDuck
	If Not PTReady Then Exit Sub
	If PTstate <> "start" Then
		Set PTb = PTLive : PTb.X = 450 : PTb.Y = 700 : PTb.Z = 25 : PTb.VelX = 0 : PTb.VelY = 0 : PTb.VelZ = 0
	End If
	If PTt = 0 Then PTt = GameTime + 5000
	If GameTime < PTt Then Exit Sub
	Select Case PTstate
		Case "start"
			PTCheck Left(PTsaid, 8) = "VO_Start" And Len(PTsaid) = 10, "the game starts with " & PTsaid
			PTCheck PTlow = CALLOUT_DUCK And MusicDuck = 1, "the music went down to " & PTlow & " and came back to " & MusicDuck
			PTTo "two", 0
		Case "two"
			ModesOn = True : KickTarget_Slingshot : ModeShot 0 : KickTarget_Slingshot : PTTo "said", 9000
		Case "said"
			PTCheck PTsaid = "VO_Coils1 VO_Crystals1 ", "the striker and the first crystals, one after the other: " & PTsaid
			PTCheck PTlow = CALLOUT_DUCK And MusicDuck = 1, "the music went down to " & PTlow & " and came back to " & MusicDuck
			SetPlayerState "lamp", 0.31 : PTTo "lamp", 5500
		Case "lamp"
			PTCheck PTsaid = "VO_Lantern1 ", "the lantern at 30%: " & PTsaid
			PTGem : PTTo "gem", 4500
		Case "gem"
			PTCheck PTsaid = "VO_Gems1 ", "the first gem: " & PTsaid
			SetPlayerState "lamp", 0.001 : PTTo "dark", 4500
		Case "dark"
			PTCheck PTsaid = "VO_Spinners1 " And LampOut, "the empty lantern: " & PTsaid
			PTDrains
			SetPlayerState "lamp_out", 0
			PTGem
			SetPlayerState "lamp", 0.31 : SetPlayerState "mode_ready", 0 : SetPlayerState "mode_free", 2 : ModeShot 2 : KickTarget_Slingshot : PTTo "again", 5000
		Case "again"
			PTCheck PTsaid = "" And PTlow = 1, "nobody says it twice"
			SetPlayerState "extra_lit", 1 : ExtraBall : ExtraBall : PTTo "extra", 4500
		Case "extra"
			PTCheck PTsaid = "VO_ExtraBall1 " And CLng(GetPlayerState("extra_balls")) = 1, "an extra ball: " & PTsaid
			PTCheck PTover = 0, "never two at a time"
			Debug.Print "PT problems " & PTbad : Debug.Print "PT DONE" : PTstate = "done"
	End Select
End Sub
