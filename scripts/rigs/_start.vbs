' Put in front of every ball test: starts a game and hands over the ball in play. No ball save, no modes, no skill shots, no light shows, no show at the
' end of a ball, and balls for as long as the test runs.
Dim PTgoNext, PTsettled
PTgoNext = 0 : PTsettled = False : BallSaveSeconds = 0 : BallEndShow = False : ModesOn = False : SkillShots = False : GemFlashes = 0 : ShowMs = 0
CreateGlfInput 99        'GLF only takes numbers later that it has seen before it starts
Function PTLive         'the ball in play: not the captive pair, and not under the apron
	Dim b
	Set PTLive = Nothing
	For Each b In GetBalls
		If b.ID <> NewtonBall.ID And b.ID <> CaptiveBall.ID And (b.Y < 1800 Or b.X > 872) Then Set PTLive = b
	Next
End Function
Function PTReady        'false while there is no ball to shoot
	PTReady = False
	If GameTime < 2500 Then Exit Function
	If Not glf_gameStarted Then
		If GameTime > PTgoNext Then glf_game.BallsPerGame = 99 : Glf_KeyUp StartGameKey : PTgoNext = GameTime + 1000
		Exit Function
	End If
	If Not PTsettled Then PTsettled = BallAtPlunger
	If PTsettled Then PTReady = Not (PTLive Is Nothing)
End Function
