Dim PTs, PTt, PTn, PTb, PTi, PTzm, PTcap, PTlog, PTx, PTy, PTmag, PTlit
PTi = 0 : PTs = 0 : PTt = 1500 : PTn = 0 : PTlog = 0
Sub PTShoot(x, y, vx, vy)
	PTb.X = x : PTb.Y = y : PTb.Z = 25 : PTb.VelX = vx : PTb.VelY = vy : PTb.VelZ = 0
	PTb.AngMomX = 0 : PTb.AngMomY = 0 : PTb.AngMomZ = 0
End Sub
Function PTAlong(b)
	PTAlong = -(b.X - NewtonSpot.X) * Sin(17 * 3.14159265 / 180) - (b.Y - NewtonSpot.Y) * Cos(17 * 3.14159265 / 180)
End Function
Sub PT
	Dim a, b, d
	If GameTime < 1200 Then Exit Sub
	If PTs = 0 Then
		a = GetBalls
		For Each b In a
			If b.ID <> NewtonBall.ID And b.ID <> CaptiveBall.ID Then Set PTb = b : PTs = 1
		Next
		If PTs = 0 Then Debug.Print "PT no spare ball, total " & (UBound(a) + 1) : Set PTb = Kicker001.CreateBall : Kicker001.Kick 0, 0 : PTs = 1
		Debug.Print "PT captive rests at " & Round(CapS, 1) & " z " & Round(CaptiveBall.Z, 1)
	End If
	d = CapS : If d > PTcap Then PTcap = d
	If PTb.Z > PTzm Then PTzm = PTb.Z
	If MagnetOn Then PTmag = PTmag + 1
	If CaptiveGlow.State = 2 Then PTlit = 1
	If GameTime > PTlog And PTn > 0 Then PTlog = GameTime + 250 : PTx = PTx & " (" & Round(PTb.X) & "," & Round(PTb.Y) & "," & Round(PTb.Z) & ")"
	If PTn > 0 And PTb.Y > 1600 And PTb.X < 855 And PTi = 0 Then PTi = 1 : PTt = GameTime + 200
	If PTi = 1 Then PTShoot 450, 1300, 0, 0
	If GameTime < PTt Then Exit Sub
	If PTn > 0 Then Debug.Print "PT test " & PTn & " maxZ=" & Round(PTzm) & " captiveMax=" & Round(PTcap, 1) & " captiveNow=" & Round(CapS, 1) & " targetLit=" & PTlit & " magnetTicks=" & PTmag & " lift=" & LiftState & " path" & PTx
	PTn = PTn + 1 : PTzm = 0 : PTcap = 0 : PTmag = 0 : PTlit = 0 : PTx = "" : PTlog = 0 : PTt = GameTime + 7000 : PTi = 0
	Select Case PTn
		Case 1 : PTShoot 894,1765,0,-28 : Debug.Print "PT -- plunge soft (tube down)"
		Case 2 : PTShoot 894,1765,0,-38 : Debug.Print "PT -- plunge mid (tube down)"
		Case 3 : PTShoot 894,1765,0,-50 : Debug.Print "PT -- plunge full (tube down)"
		Case Else : Debug.Print "PT DONE" : PTt = 1E9 : PTi = 1
	End Select
End Sub
