' The outlane saves: the Mana Well lights the right one, the striker and the ore cart together the left one. A ball down a lit outlane
' is saved and the insert goes dark; down a dark one, the ball is over. The striker's short ball save goes first, but only if it lasts until the drain.
Dim PTstate, PTt, PTbad, PTball, PTdead
BallSaveSeconds = 1                  'without ball save the striker has none either
PTstate = "start" : PTt = 0 : PTbad = 0 : PTball = 0 : PTdead = 100000
Sub PTCheck(ok, what)
	If ok Then Debug.Print "PT ok " & what Else PTbad = PTbad + 1 : Debug.Print "PT FAIL " & what
End Sub
Sub PTTo(s, ms) : PTstate = s : PTt = GameTime + ms : End Sub
Function PTNum(key) : PTNum = CLng(GetPlayerState(key)) : End Function
Sub PTMove(x, y, vy)
	Dim b : Set b = PTLive
	b.X = x : b.Y = y : b.Z = 25 : b.VelX = 0 : b.VelY = vy : b.VelZ = 0
	b.AngMomX = 0 : b.AngMomY = 0 : b.AngMomZ = 0
End Sub
Function PTLit : PTLit = LaneLeftOut.State & LaneRightOut.State : End Function
Sub PT
	If PTstate = "done" Or Not PTReady Then Exit Sub
	If GameTime > PTdead Then PTCheck False, "stuck at " & PTstate : PTstate = "end" : PTt = 0
	If PTstate = "right" Or PTstate = "left" Or PTstate = "race" Or PTstate = "racing" Or PTstate = "both" Or PTstate = "bothgo" Or PTstate = "dark" Then PTMove 437, 1250, 0      'parked, out of the magnet's way, until it goes
	If GameTime < PTt Then Exit Sub
	SetPlayerState "lamp", 0.5
	Select Case PTstate
		Case "start" : PTTo "plunge", 1200
		Case "plunge" : PTLive.VelY = -60 : PTTo "light", 2500
		Case "light"
			PTCheck PTLit = "00" And UBound(LaneLights) = 1, "both outlane inserts are dark, and there are only these two: " & PTLit
			ManaMask = 15 : MagnetFire
			PTCheck PTLit = "01" And PTNum("save_right") = 1, "four bolts light the right outlane: " & PTLit
			KickTarget_Slingshot
			PTCheck PTLit = "01", "the striker alone does not light the left one"
			OreHit 0
			PTCheck PTLit = "11" And PTNum("save_striker") + PTNum("save_dump") = 0, "the striker and the ore cart do: " & PTLit
			ManaEnd : AnvilMagnetTimer.Enabled = False : PTTo "right", 6000         'no throw. The saves of the new ball and the striker have to run out
		Case "right"
			PTball = PTNum("ball") : PTMove 823, 1590, 12 : PTTo "rightsaved", 6000
		Case "rightsaved"
			PTCheck PTNum("ball") = PTball And BallLive And PTLit = "10", "a ball down the lit right outlane is saved, and its insert goes dark: ball " & PTNum("ball") & ", " & PTLit
			PTTo "left", 2500
		Case "left"
			PTMove 51, 1590, 12 : PTTo "leftsaved", 6000
		Case "leftsaved"
			PTCheck PTNum("ball") = PTball And BallLive And PTLit = "00", "and so is one down the lit left outlane: ball " & PTNum("ball") & ", " & PTLit
			PTTo "race", 2500
		Case "race"
			SetPlayerState "save_left", 1 : OutlanesShow : SetPlayerState "kick_saves", 0 : KickSave : PTTo "racing", 3500
		Case "racing"            'the striker's save is still on at the switch, and over before the ball gets to the drain
			PTCheck GameTime < KickSaveEnd - 300, "the striker's save is on for another " & (KickSaveEnd - GameTime) & " ms"
			PTMove 51, 1575, 0 : PTTo "raced", 6000
		Case "raced"
			PTCheck PTNum("ball") = PTball And BallLive And PTLit = "00", "a ball down the lit left outlane as the striker's save runs out is saved too: ball " & PTNum("ball") & ", " & PTLit
			If PTNum("ball") <> PTball Then PTTo "end", 0 : Exit Sub
			PTTo "both", 2500
		Case "both"
			SetPlayerState "save_left", 1 : OutlanesShow : SetPlayerState "kick_saves", 0 : KickSave : PTTo "bothgo", 1900
		Case "bothgo"
			PTMove 51, 1575, 0 : PTTo "bothsaved", 6000
		Case "bothsaved"
			PTCheck PTNum("ball") = PTball And BallLive And PTLit = "10", "while the striker's save lasts long enough, that one goes and the insert stays lit: ball " & PTNum("ball") & ", " & PTLit
			PTTo "dark", 500
		Case "dark"
			PTMove 823, 1590, 12 : PTTo "over", 8000
		Case "over"
			PTCheck PTNum("ball") = PTball + 1, "down a dark outlane, the ball is over: ball " & PTNum("ball")
			PTTo "end", 0
		Case "end"
			Debug.Print "PT problems " & PTbad : Debug.Print "PT DONE" : PTstate = "done"
	End Select
End Sub
