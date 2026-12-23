' Ball saves during a gem rush: one ball goes down the lit left outlane and is saved, then the other drains, and the ball must go on.
' Once with the outlane save, once with the multiball's own. GLF's count has to stay right (DrainFixes = 0); last it is set too low on purpose.
BallSaveSeconds = 10
Const PTsaveMs = 12800   'the ball save of a multiball, its hidden 2 seconds, and a little more
Dim PTstate, PTt, PTbad, PTdead, PTa, PTb2, PTgo, PTleft, PThold, PTball, PTmb, PTwas, PTwait
PTstate = "start" : PTt = 0 : PTbad = 0 : PTdead = 150000 : PTgo = -1 : PTleft = True : PThold = False : PTball = 0 : PTmb = 0 : PTwas = 0 : PTwait = 0
Sub PTCheck(ok, what)
	If ok Then Debug.Print "PT ok " & what Else PTbad = PTbad + 1 : Debug.Print "PT FAIL " & what
End Sub
Sub PTTo(s, ms) : PTstate = s : PTt = GameTime + ms : End Sub
Function PTNum(key) : PTNum = CLng(GetPlayerState(key)) : End Function
Sub PTMove(b, x, y, vx, vy)
	b.X = x : b.Y = y : b.Z = 25 : b.VelX = vx : b.VelY = vy : b.VelZ = 0
	b.AngMomX = 0 : b.AngMomY = 0 : b.AngMomZ = 0
End Sub
Function PTCount         'finds the balls on the playfield: PTa and PTb2
	Dim b : PTCount = 0 : Set PTa = Nothing : Set PTb2 = Nothing
	For Each b In GetBalls
		If b.ID <> NewtonBall.ID And b.ID <> CaptiveBall.ID And b.Y < 1800 And (b.X < 872 Or b.Y < 300) Then
			PTCount = PTCount + 1
			If PTCount = 1 Then Set PTa = b Else Set PTb2 = b
		End If
	Next
End Function
Function PTLow           'of the two balls on the playfield, the one that is parked: not the one that has only just been launched
	If PTa.Y > PTb2.Y Then Set PTLow = PTa Else Set PTLow = PTb2
End Function
Sub PTRush               'the gem rush, without the cart run that wins it
	RushOn = True : DispatchPinEvent "vc_gemrush", Null : PTmb = GameTime
End Sub
Sub PTDrain(b) : PTgo = b.ID : PTleft = False : PTMove b, 437, 1780, 0, 15 : End Sub
Sub PTOutlane(b) : PTgo = b.ID : PTleft = False : PTMove b, 51, 1590, 0, 12 : End Sub
Function PTSays : PTSays = "on the playfield " & PTCount & ", in play " & glf_BIP & ", ball " & PTNum("ball") & ", gem rush " & RushOn & ", count put right " & DrainFixes & " time(s)" : End Function
Sub PT
	Dim n, PTc
	If PTstate = "done" Or Not PTReady Then Exit Sub
	For PTc = 0 To 2 : SetPlayerState "cart" & PTc, 0 : Next      'no cart fills by chance and starts a run
	If GameTime > PTdead Then PTCheck False, "stuck at " & PTstate & ": " & PTSays : PTstate = "end" : PTt = 0
	n = PTCount
	If PTgo >= 0 Then            'the ball that was sent away: once it is off the playfield it is like any other, and is caught again if it comes back
		PTleft = True
		If n > 0 Then If PTa.ID = PTgo Then PTleft = False
		If n > 1 Then If PTb2.ID = PTgo Then PTleft = False
		If PTleft Then PTgo = -1
	End If
	If PThold And n > 0 Then If PTa.Y > 1100 And PTa.ID <> PTgo Then PTMove PTa, 400, 1250, 0, 0       'every ball that comes down waits where it cannot drain
	If PThold And n > 1 Then If PTb2.Y > 1100 And PTb2.ID <> PTgo Then PTMove PTb2, 520, 1250, 0, 0
	If GameTime < PTt Then Exit Sub
	SetPlayerState "lamp", 0.5
	Select Case PTstate
		Case "start" : PTTo "plunge", 1200
		Case "plunge" : PTLive.VelY = -60 : PTTo "plunged", 0        'a real plunge: GLF has to see it leave the lane, or it never sends the second ball
		Case "plunged"
			If n = 0 Then Exit Sub
			SetPlayerState "kick_saves", KICK_SAVES : SetPlayerState "save_striker", -1000      'the striker gives no ball save and lights no outlane
			PTball = PTNum("ball") : PThold = True : PTTo "rush1", 1500

		' 1: the multiball's ball save is over, and the outlane save takes the ball
		Case "rush1" : PTRush : PTTo "two1", 200
		Case "two1"
			If n < 2 And GameTime < PTmb + 15000 Then Exit Sub
			PTCheck RushOn And n = 2 And glf_BIP = 2, "a gem rush with two balls: " & PTSays
			If n < 2 Then PTTo "end", 0 : Exit Sub
			PTTo "roll1", PTsaveMs - (GameTime - PTmb)
		Case "roll1"
			If n < 2 Then PTCheck False, "a ball got lost: " & PTSays : PTTo "end", 0 : Exit Sub
			SetPlayerState "save_left", 1 : OutlanesShow
			PTOutlane PTLow : PTTo "saved1", 1500
		Case "saved1"
			If (Not PTleft Or n < 2) And GameTime < PTt + 12000 Then Exit Sub
			PTCheck PTleft And n = 2 And glf_BIP = 2 And PTNum("ball") = PTball And PTNum("save_left") = 0, "a ball down the lit left outlane is saved by the outlane save, and its insert goes dark: " & PTSays
			If n < 2 Then PTTo "end", 0 : Exit Sub
			PTDrain PTLow : PTTo "one1", 2500        'the other ball drains, while the one that came back has only just been launched
		Case "one1"
			PTCheck PTleft And n = 1 And glf_BIP = 1 And BallLive And PTNum("ball") = PTball And Not RushOn, "then the other ball drains: one is left, the gem rush is over, and the ball goes on: " & PTSays
			PTCheck DrainFixes = 0, "GLF's count was right all the way: put right " & DrainFixes & " time(s)"
			If n < 1 Or PTNum("ball") <> PTball Then PTTo "end", 0 : Exit Sub
			PTTo "rush2", 1000

		' 2: the multiball's ball save is still on and takes the ball, and the outlane stays lit
		Case "rush2" : PTRush : PTTo "two2", 200
		Case "two2"
			If n < 2 And GameTime < PTmb + 15000 Then Exit Sub
			PTCheck RushOn And n = 2 And glf_BIP = 2 And GameTime < PTmb + 8000, "a second gem rush with two balls, " & (GameTime - PTmb) & " ms after it started: " & PTSays
			If n < 2 Then PTTo "end", 0 : Exit Sub
			SetPlayerState "save_left", 1 : OutlanesShow
			PTOutlane PTLow : PTTo "saved2", 1500
		Case "saved2"
			If (Not PTleft Or n < 2) And GameTime < PTt + 12000 Then Exit Sub
			PTCheck PTleft And n = 2 And glf_BIP = 2 And PTNum("ball") = PTball And PTNum("save_left") = 1, "during the multiball's ball save that one sends the ball back, and the outlane stays lit: " & PTSays
			If n < 2 Then PTTo "end", 0 : Exit Sub
			PTwait = PTsaveMs - (GameTime - PTmb) : If PTwait < 1500 Then PTwait = 1500
			PTTo "drain2", PTwait
		Case "drain2"
			If n < 2 Then PTCheck False, "a ball got lost: " & PTSays : PTTo "end", 0 : Exit Sub
			PTDrain PTLow : PTTo "one2", 2500
		Case "one2"
			PTCheck PTleft And n = 1 And glf_BIP = 1 And BallLive And PTNum("ball") = PTball And Not RushOn, "then the other ball drains down the middle: one is left, and the ball goes on: " & PTSays
			PTCheck DrainFixes = 0, "GLF's count was right all the way: put right " & DrainFixes & " time(s)"
			If n < 1 Or PTNum("ball") <> PTball Then PTTo "end", 0 : Exit Sub
			SetPlayerState "save_left", 0 : OutlanesShow
			PTTo "rush3", 1000

		' 3: GLF's count is one too low. Without the check in DrainChecked this drain would end the ball with one still on the playfield
		Case "rush3" : PTRush : PTTo "two3", 200
		Case "two3"
			If n < 2 And GameTime < PTmb + 15000 Then Exit Sub
			PTCheck RushOn And n = 2 And glf_BIP = 2, "a third gem rush with two balls: " & PTSays
			If n < 2 Then PTTo "end", 0 : Exit Sub
			PTTo "low", PTsaveMs - (GameTime - PTmb)
		Case "low"
			If n < 2 Then PTCheck False, "a ball got lost: " & PTSays : PTTo "end", 0 : Exit Sub
			glf_BIP = 1 : PTwas = DrainFixes
			PTDrain PTLow : PTTo "fixed", 2500
		Case "fixed"
			PTCheck DrainFixes = PTwas + 1 And PTleft And n = 1 And glf_BIP = 1 And BallLive And PTNum("ball") = PTball And Not RushOn, "a count that is one too low is put right by the drain, and the ball goes on: " & PTSays
			PTwas = glf_BIP : glf_BIP = 0
			PTCheck DrainChecked(1) = 0 And glf_BIP = 0, "a drain while no ball is in play is not passed on to GLF"
			glf_BIP = PTwas
			PTTo "end", 0
		Case "end"
			Debug.Print "PT problems " & PTbad : Debug.Print "PT DONE" : PTstate = "done"
	End Select
End Sub
