Option Explicit

'*****************************************************************************************************
' CREDITS
' Initial table created by fuzzel, jimmyfingers, jpsalas, toxie & unclewilly (in alphabetical order)
' Physics for Violet Core by apophis of VPin Workshop (VPW), with VPW's physics code
' Flipper primitives by zany
' Ball rolling sound script by jpsalas
' Ball shadow by ninuzzu
' Ball control & ball dropping sound by rothbauerw
' DOF by arngrim
' Positional sound helper functions by djrobx
' Plus a lot of input from the whole community (sorry if we forgot you :/)
'*****************************************************************************************************


'First, try to load the Controller.vbs (DOF), which helps controlling additional hardware like lights, gears, knockers, bells and chimes (to increase realism)
'This table uses DOF via the 'SoundFX' calls that are inserted in some of the PlaySound commands, which will then fire an additional event, instead of just playing a sample/sound effect
On Error Resume Next
ExecuteGlobal GetTextFile("controller.vbs")
If Err Then MsgBox "You need the Controller.vbs file in order to run this table (installed with the VPX package in the scripts folder)"
On Error Goto 0

' The Game Logic Framework (GLF) runs the game: players, balls, ball save and tilt. VPX looks for vpx-glf.vbs
' next to the table, or in a folder called scripts there (which is how it works from this project's table folder).
Const cGameName = "VioletCore"  ' also the name of the small file GLF saves the last scores in
Const tnob = 3                  ' balls in the trough
Const lob = 2                   ' balls that never drain: the captive ball and the Newton ball
Dim gBot, tablewidth, tableheight
tablewidth = Table1.Width : tableheight = Table1.Height
Dim GlfLoaded
On Error Resume Next
ExecuteGlobal GetTextFile("vpx-glf.vbs")
GlfLoaded = (Err.Number = 0)
On Error Goto 0
If Not GlfLoaded Then       'stand-ins, so the score box can say what is wrong
	ExecuteGlobal "Dim glf_gameStarted, glf_gameTilted, glf_BIP, glf_currentPlayer : glf_currentPlayer = Null : glf_gameStarted = False : glf_gameTilted = False : glf_BIP = 0" & vbNewLine & _
		"Sub Glf_KeyDown(k) : End Sub" & vbNewLine & "Sub Glf_KeyUp(k) : End Sub"
End If

' Backglass: shows "Violet Core.directb2s", which sits next to the table, or in the backglass folder
' there if this project's table folder is opened in VPX. Without that file nothing happens.
Dim Backglass, BackglassDir
On Error Resume Next
Set Backglass = CreateObject("B2S.Server")
Backglass.B2SName = "Violet Core"
BackglassDir = Backglass.B2SServerDirectory
If Not CreateObject("Scripting.FileSystemObject").FileExists(BackglassDir & "\Violet Core.directb2s") Then
	Backglass.TableName = "Violet Core"
	Backglass.WorkingDir = BackglassDir & "\backglass"
End If
Err.Clear
Backglass.Run
If Err.Number = 0 Then              'it also takes the events for DOF, see "Toys of a cabinet"
	Set Controller = Backglass : B2SOn = True
	DOFeffects(DOFContactors) = CInt(Setting("Controller", "DOFContactors"))       '1 in the settings of VPX: only the toy, without the sound
	DOFeffects(DOFFlippers) = CInt(Setting("Controller", "DOFFlippers"))
End If
Err.Clear
On Error Goto 0

'*****************************************
'   Toys of a cabinet (DOF)
'*****************************************
' The table only says what happens, with a number. Which toy answers, and how, is up to the DOF config of each cabinet: nothing here may know about one.
' DOF.md lists all the numbers. Never give one another meaning: configs depend on them. In the config the table is called "violet core", from B2SName above.
'   ToyHit n         something has just happened
'   ToyHold n, on_   it lasts: only the flippers call it themselves. ToyTick looks at the game for all the others, so none can stay on by mistake
' ToyOn and ToyCount: what is on now, and how often each one came. They also count without DOF, for the ball test "dof".
Const TOY_LAST = 152
Dim ToyOn(152), ToyCount(152)
Sub ToyHit(n)
	ToyCount(n) = ToyCount(n) + 1
	DOF n, DOFPulse
End Sub
Sub ToyHold(n, on_)
	If CBool(ToyOn(n)) = CBool(on_) Then Exit Sub
	ToyOn(n) = CBool(on_)
	If ToyOn(n) Then
		ToyCount(n) = ToyCount(n) + 1
		DOF n, DOFOn
	Else
		DOF n, DOFOff
	End If
End Sub
Sub ToysOff
	Dim n
	For n = 101 To TOY_LAST : ToyHold n, False : Next
End Sub
Sub ToyTick                     'twenty times a second, always
	Dim live, out, c
	live = False : out = False
	If glf_gameStarted Then If Not IsNull(glf_currentPlayer) Then live = Not (glf_gameTilted Or PowerOff)      'when the lights go out, so does the cabinet
	If live Then out = LampOut
	ToyHold 120, live And ManaBig
	ToyHold 130, live And RunOn And ShowAt > 0 And ShowWhich = 4
	ToyHold 140, live
	ToyHold 141, live And ModeNow = 0
	ToyHold 142, live And ModeNow = 1
	ToyHold 143, live And ResOn
	For c = 0 To 2 : ToyHold 144 + c, live And RunOn And RunCart = c : Next
	ToyHold 147, live And RushOn
	ToyHold 148, live And MinerOn
	ToyHold 149, out And Not LodeOn
	ToyHold 150, live And LodeOn And LodeStage < 0
	ToyHold 151, live And LodeOn And LodeStage >= 0 And LodeStage < 5
	ToyHold 152, live And LodeOn And LodeStage = 5
End Sub
Sub Table1_Paused : ToysOff : End Sub
Sub Table1_UnPaused : ToyHold 101, LeftFlipUp : ToyHold 102, RightFlipUp : End Sub


Dim EnableRetractPlunger
EnableRetractPlunger = false 'Change to true to enable retracting the plunger at a linear speed; wait for 1 second at the maximum position; move back towards the resting position; nice for button/key plungers


If Table1.ShowDT = false then
    Scoretext.Visible = false
End If


Dim EnableBallControl
EnableBallControl = false 'Change to true to enable manual ball control (or press C in-game) via the arrow keys and B (boost movement) keys

Const BallSize = 50  'Ball diameter (nFozzy needs 50; was 25 = radius)
Const BallMass = 1   'nFozzy needs 1

'*****************************************
'   Plunger spring - pick a colour
'*****************************************
' Williams/Bally 10-148 colours, weakest to strongest:
'   Brown .026 | White .028 | Black .031 | Green .033 | Silver .035 | Blue .038 | Yellow .040 | Red .042 (wire, inches)
' Silver (medium) = fire speed 100, this table's old value. The rest are estimates scaled by wire size squared.
Const PlungerSpring = "Yellow"

Select Case LCase(PlungerSpring)
	Case "brown"  : Plunger.FireSpeed = 55
	Case "white"  : Plunger.FireSpeed = 64
	Case "black"  : Plunger.FireSpeed = 78
	Case "green"  : Plunger.FireSpeed = 89
	Case "silver" : Plunger.FireSpeed = 100
	Case "blue"   : Plunger.FireSpeed = 118
	Case "yellow" : Plunger.FireSpeed = 131
	Case "red"    : Plunger.FireSpeed = 144
End Select

Sub Table1_KeyDown(ByVal keycode)
	Glf_KeyDown keycode      'Start, flippers, nudge and tilt
	If keycode = LeftFlipperKey Then EndHoldL = True
	If keycode = RightFlipperKey Then EndHoldR = True

	If keycode = PlungerKey Then
        If EnableRetractPlunger Then
            Plunger.PullBackandRetract
        Else
		    Plunger.PullBack
        End If
		PlaySound "plungerpull",0,1,AudioPan(Plunger),0.25,0,0,1,AudioFade(Plunger)
	End If

    ' Manual Ball Control
	If keycode = 46 Then	 				' C Key
		If EnableBallControl = 1 Then
			EnableBallControl = 0
		Else
			EnableBallControl = 1
		End If
	End If
    If EnableBallControl = 1 Then
		If keycode = 48 Then 				' B Key
			If BCboost = 1 Then
				BCboost = BCboostmulti
			Else
				BCboost = 1
			End If
		End If
		If keycode = 203 Then BCleft = 1	' Left Arrow
		If keycode = 200 Then BCup = 1		' Up Arrow
		If keycode = 208 Then BCdown = 1	' Down Arrow
		If keycode = 205 Then BCright = 1	' Right Arrow
	End If
End Sub

Sub Table1_KeyUp(ByVal keycode)
	Glf_KeyUp keycode
	If keycode = LeftFlipperKey Then EndHoldL = False
	If keycode = RightFlipperKey Then EndHoldR = False

	If keycode = PlungerKey Then
		Plunger.Fire
		PlaySound "plunger",0,1,AudioPan(Plunger),0.25,0,0,1,AudioFade(Plunger)
	End If

    'Manual Ball Control
	If EnableBallControl = 1 Then
		If keycode = 203 Then BCleft = 0	' Left Arrow
		If keycode = 200 Then BCup = 0		' Up Arrow
		If keycode = 208 Then BCdown = 0	' Down Arrow
		If keycode = 205 Then BCright = 0	' Right Arrow
	End If
End Sub


'*****************************************
'   Game: players, balls, ball save, tilt, score
'*****************************************
' GLF (vpx-glf.vbs) deals the balls out, takes turns between 1 to 4 players and ends the game. 3 or 5 balls and the tilt
' sensitivity are in the F12 menu. It is free play: Start begins a game, and during ball 1 it adds a player.
' The three balls live in a trough under the apron (swTrough1 to 3) and are never destroyed.
' Everything scores times the playfield multiplier (PlayfieldX): 1X, and 1X more for every crystal a player finishes.
Const PTS_SPIN = 10000
Const PTS_SLING = 50000
Const PTS_TARGET = 100000
Const PTS_LANE = 100000
Const PTS_SHOT = 500000
Const PTS_DIG = 1000000         'the whole D-I-G bank
Const PTS_DIG_RUBBER = 1000000  'the rubber behind it, while the bank is down
Const PTS_GEM = 1000000         'one gem
Const PTS_GEM_COMBO = 3000000   'three gems within COMBO_GEMS_MS
Const PTS_SKILL = 5000000       'a skill shot: the left ramp or the ore cart. The upper loop pays twice as much
Const PTS_RUSH = 2000000        'one gem during a gem rush, instead of PTS_GEM
Const PTS_RUN = 5000000         'every shot of a cart run
Const PTS_SHIP = 20000000       'for a cart that ships: the shot that wins its run
Const PTS_JACKPOT = 2500000     'miner's multiball: a yellow arrow. Green pays twice as much
Const PTS_LODE = 5000000        'one gem of the Mother Lode, the finale
Const PTS_BALL_LEFT = 50000000  'for every ball a player had left when the finale closed their mine, times the playfield multiplier
Const PTS_BONUS = 250000        'at the end of a ball, for every gem of that ball
Const PTS_BONUS_SHIP = 5000000  'and for every cart that shipped in it, all times the playfield multiplier
Const TILT_WARNINGS = 2         'warnings a player gets per ball; the next one tilts
Const KICK_GRACE = 1000         'a little longer than the light shows
Const AUTO_PLUNGE = 60          'speed of a saved ball sent back into play by itself
Const KICK_SAVES = 3            'the kicking target turns on a short ball save this many times per player and game
Const KICK_SAVE_MS = 3000
Const FORK_SAVE_MS = 5000        'and so does the center crystal when it lets go of the only ball: left alone, half of them roll straight down the middle
Dim BallSaveSeconds
BallSaveSeconds = 10            'from the moment the ball is served onto the playfield; 0 = no ball save

Sub ConfigureGlfDevices
	With CreateGlfBallDevice("plunger")
		.BallSwitches = Array("SwShooterLane")
		.EjectTimeout = 2000
		.MechanicalEject = True
		.DefaultDevice = True
		.EjectCallback = "AutoPlunge"
	End With
	With CreateGlfFlipper("left")
		.Switch = "s_left_flipper"
		.ActionCallback = "LeftFlip"
	End With
	With CreateGlfFlipper("right")
		.Switch = "s_right_flipper"
		.ActionCallback = "RightFlip"
	End With

	CreateGlfInput 3 : CreateGlfInput 5         'both F12 choices for balls per game: GLF can't take a number later that it has not seen here
	Glf_SetInitialPlayerVar "tilt_warnings", 0
	Glf_SetInitialPlayerVar "lamp", LAMP_START
	With CreateGlfMode("tilt", 2000)
		.StartEvents = Array("game_start")
		.StopEvents = Array("game_ended")
		With .Tilt
			.WarningsToTilt = TILT_WARNINGS + 1
			.SettleTime = 3000
			.MultipleHitWindow = 500
			.ResetWarningEvents = Array("ball_started")
		End With
	End With

	With CreateGlfMode("base", 100)
		.StartEvents = Array("ball_started")
		.StopEvents = Array("ball_will_end", "tilt")
		With .Multiballs("miner")
			.BallCount = 3
			.ShootAgain = Abs(BallSaveSeconds > 0) * MINER_SAVE_MS
			.GracePeriod = 2000
			.HurryUp = 3000
			.StartEvents = Array("vc_miner")
		End With
		With .Multiballs("gemrush")
			.BallCount = 2
			.ShootAgain = Abs(BallSaveSeconds > 0) * MINER_SAVE_MS
			.GracePeriod = 2000
			.HurryUp = 3000
			.StartEvents = Array("vc_gemrush")
		End With
		With .Multiballs("fork")
			.BallCount = 2
			.ShootAgain = Abs(BallSaveSeconds > 0) * MINER_SAVE_MS
			.GracePeriod = 2000
			.HurryUp = 3000
			.StartEvents = Array("vc_fork")
		End With
		With .Multiballs("lode")
			.BallCount = 3
			.ShootAgain = Abs(BallSaveSeconds > 0) * LodeSaveMs
			.GracePeriod = 1000
			.HurryUp = 3000
			.StartEvents = Array("vc_lode")
		End With
		With .BallSaves("outlane")
			.ActiveTime = OUTLANE_SAVE_MS
			.GracePeriod = 0
			.BallsToSave = 1
			.AutoLaunch = True
			.EnableEvents = Array("vc_outlane_save")
			.DisableEvents = Array("vc_lode_begin", "vc_outlane_off")
		End With
		If BallSaveSeconds > 0 Then
			With .BallSaves("new_ball")
				.ActiveTime = BallSaveSeconds * 1000
				.GracePeriod = 2000         'a little longer than the light shows
				.HurryUpTime = 3000         'the light flashes faster for the last seconds
				.BallsToSave = 1
				.AutoLaunch = True
				.EnableEvents = Array("vc_served")
				.DisableEvents = Array("vc_lode_begin")
				.TimerStartEvents = Array("ball_save_new_ball_enabled")
			End With
			With .BallSaves("kicker")
				.ActiveTime = KICK_SAVE_MS
				.GracePeriod = KICK_GRACE
				.BallsToSave = 1
				.AutoLaunch = True
				.EnableEvents = Array("vc_kick_save")
				.DisableEvents = Array("vc_lode_begin")
				.TimerStartEvents = Array("ball_save_kicker_enabled")
			End With
			With .BallSaves("crystal")
				.ActiveTime = FORK_SAVE_MS
				.GracePeriod = KICK_GRACE
				.HurryUpTime = 3000
				.BallsToSave = 1
				.AutoLaunch = True
				.EnableEvents = Array("vc_fork_let_go")
				.DisableEvents = Array("vc_lode_begin")
				.TimerStartEvents = Array("ball_save_crystal_enabled")
			End With
		End If
	End With

	AddPinEventListener "game_start", "vc_game_start", "OnGameStart", 100, Null
	AddPinEventListener "ball_started", "vc_ball_started", "OnBallStarted", 100, Null
	AddPinEventListener "ball_drain", "vc_drain", "OnDrain", 2000000, Null
	AddPinEventListener "ball_will_end", "vc_ball_will_end", "OnBallWillEnd", 100, Null
	AddPinEventListener "ball_ending", "vc_ball_ending", "OnBallEnding", 15, Null      'after GLF has dealt with a tilt, before it ends the ball
	AddPinEventListener "ball_ended", "vc_ball_ended", "OnBallEnded", 10, Null        'after GLF has dealt with it
	AddPinEventListener "game_ended", "vc_game_ended", "OnGameEnded", 100, Null
	AddPinEventListener "trough_eject", "vc_trough", "OnTroughEject", 100, Null
	AddPinEventListener "tilt_warning", "vc_warning", "OnTiltWarning", 100, Null
	AddPinEventListener "tilt", "vc_tilt", "OnTilt", 100, Null
	AddPinEventListener "ball_save_new_ball_enabled", "vc_save_on", "OnSaveLight", 100, 2
	AddPinEventListener "ball_save_new_ball_hurry_up", "vc_save_hurry", "OnSaveHurry", 100, Null
	AddPinEventListener "ball_save_new_ball_grace_period", "vc_save_grace", "OnSaveLight", 100, 0
	AddPinEventListener "ball_save_new_ball_saving_ball", "vc_saved", "OnBallSaved", 100, "new_ball"
	AddPinEventListener "ball_save_kicker_enabled", "vc_kick_on", "OnKickSave", 100, Null
	AddPinEventListener "ball_save_kicker_grace_period", "vc_kick_grace", "OnSaveLight", 100, 0
	AddPinEventListener "ball_save_kicker_saving_ball", "vc_kick_saved", "OnBallSaved", 100, "kicker"
	AddPinEventListener "ball_save_crystal_enabled", "vc_crystal_on", "OnForkSave", 100, Null
	AddPinEventListener "ball_save_crystal_hurry_up", "vc_crystal_hurry", "OnSaveHurry", 100, Null
	AddPinEventListener "ball_save_crystal_grace_period", "vc_crystal_grace", "OnSaveLight", 100, 0
	AddPinEventListener "ball_save_crystal_saving_ball", "vc_crystal_saved", "OnBallSaved", 100, "crystal"
	AddPinEventListener "ball_save_outlane_saving_ball", "vc_outlane_saved", "OnBallSaved", 100, "outlane"
	AddPinEventListener "ball_save_miner_timer_start", "vc_miner_save", "OnMinerSave", 100, Null
	AddPinEventListener "multiball_miner_hurry_up", "vc_miner_hurry", "OnSaveHurry", 100, Null
	AddPinEventListener "multiball_miner_grace_period", "vc_miner_grace", "OnSaveLight", 100, 0
	AddPinEventListener "multiball_miner_ended", "vc_miner_ended", "OnMinerEnded", 100, Null
	AddPinEventListener "ball_save_gemrush_timer_start", "vc_rush_save", "OnMinerSave", 100, Null
	AddPinEventListener "multiball_gemrush_hurry_up", "vc_rush_hurry", "OnSaveHurry", 100, Null
	AddPinEventListener "multiball_gemrush_grace_period", "vc_rush_grace", "OnSaveLight", 100, 0
	AddPinEventListener "multiball_gemrush_ended", "vc_rush_ended", "OnRushEnded", 100, Null
	AddPinEventListener "ball_save_fork_timer_start", "vc_fork_save", "OnMinerSave", 100, Null
	AddPinEventListener "multiball_fork_hurry_up", "vc_fork_hurry", "OnSaveHurry", 100, Null
	AddPinEventListener "multiball_fork_grace_period", "vc_fork_grace", "OnSaveLight", 100, 0
	AddPinEventListener "multiball_fork_ended", "vc_fork_ended", "OnForkEnded", 100, Null
	AddPinEventListener "ball_save_lode_timer_start", "vc_lode_save", "OnLodeSave", 100, Null
	AddPinEventListener "multiball_lode_hurry_up", "vc_lode_hurry", "OnSaveHurry", 100, Null
	AddPinEventListener "multiball_lode_grace_period", "vc_lode_grace", "OnSaveLight", 100, 0
End Sub

Sub Table1_Exit
	ToysOff
	On Error Resume Next        'GLF writes its file here, which fails in a folder that is read-only
	If PanelUp Then Panel.Run = False
	Glf_Exit
End Sub

Sub Table1_OptionEvent(ByVal eventId)
	If GlfLoaded Then
		If Not IsEmpty(glf_game) Then Glf_Options eventId
	End If
End Sub

' GLF calls these when things happen. args(1) is what it passes along the line, so it must be handed back.
Function OnGameStart(args) : PowerOn : LodeOn = False : LodeRestore : AttractTimer.Enabled = False : ClearInserts : CrystalsRest : GameMessage "" : CalloutQueue = "" : Callout "VO_Start", 4, 3100, 500 : OnGameStart = args(1) : End Function
Function OnTroughEject(args)
	ToyHit 106
	PlaySound SoundFX("ballrelease",DOFContactors), 0,1,AudioPan(swTrough1),0.25,0,0,1,AudioFade(swTrough1)
End Function
Function OnDrain(args)
	If Not TiltDrain Then PlaySound "drain",0,1,AudioPan(Drain),0.25,0,0,1,AudioFade(Drain)
	If glf_gameStarted And Not glf_gameTilted Then ToyHit 137
	OnDrain = DrainChecked(args(1))
End Function
' GLF ends the ball when its count of balls in play (glf_BIP) reaches 0. Every drain checks that count against the balls that are
' really out there, and a drain while no ball is in play is not passed on. DrainFixes: how often the count was put right.
Dim DrainFixes, CountStuck : DrainFixes = 0 : CountStuck = 0
' A tilt waits until as many balls have drained as GLF had in play. At the start of a multiball that includes balls that the tilt keeps in the
' trough. So when all are back there, it gets the missing ones without a ball, one at a time, until it is over.
Dim TiltStuck, TiltDrain : TiltStuck = 0 : TiltDrain = False
Const TILT_STUCK_MS = 2000
Sub TiltWatch
	If swTrough1.BallCntOver + swTrough2.BallCntOver + swTrough3.BallCntOver < tnob Then TiltStuck = 0 : Exit Sub
	If TiltStuck = 0 Then TiltStuck = GameTime + TILT_STUCK_MS
	If GameTime < TiltStuck Then Exit Sub
	Debug.Print "VC tilt: all balls are in the trough, but GLF waits for more"
	TiltDrain = True : DispatchRelayPinEvent "ball_drain", 1 : TiltDrain = False
End Sub
Sub CountWatch                  'ten times a second. GLF waits for a ball, but all are in the trough and none comes: the count is too high, and the ball is over
	If glf_gameStarted And glf_gameTilted Then CountStuck = 0 : TiltWatch : Exit Sub
	TiltStuck = 0
	If Not glf_gameStarted Or glf_gameTilted Or glf_BIP <= 0 Or swTrough1.BallCntOver + swTrough2.BallCntOver + swTrough3.BallCntOver < tnob Then CountStuck = 0 : Exit Sub
	If CountStuck = 0 Then CountStuck = GameTime + COUNT_STUCK_MS : Exit Sub
	If GameTime < CountStuck Then Exit Sub
	CountStuck = 0 : DrainFixes = DrainFixes + 1
	Debug.Print "VC count: GLF had " & glf_BIP & " ball(s) in play, but all are in the trough: the ball is over"
	glf_BIP = 1 : DispatchRelayPinEvent "ball_drain", 1
End Sub
Const COUNT_STUCK_MS = 6000     'a ball that is on its way out of the trough takes a second or two
Function DrainChecked(balls)
	Dim b, out
	DrainChecked = balls
	If Not glf_gameStarted Or glf_gameTilted Then Exit Function         'a tilt collects the balls itself
	If glf_BIP <= 0 Then Debug.Print "VC drain with no ball in play: not passed on" : DrainChecked = 0 : Exit Function
	out = 0
	For Each b In GetBalls
		If b.ID <> NewtonBall.ID And b.ID <> CaptiveBall.ID And (b.Y < 1800 Or b.X > 872) Then out = out + 1
	Next
	If glf_BIP > out Then Exit Function
	DrainFixes = DrainFixes + 1
	Debug.Print "VC drain: GLF had " & glf_BIP & " ball(s) in play, but " & out & " more are out there besides this one: now " & (out + 1)
	glf_BIP = out + 1
End Function
Function OnBallStarted(args) : PowerOn : If LodeOver Then LodeRestore
	 CoilsOff 0 : Served = False : MusicRest = False : NewBall
End Function
Function OnBallWillEnd(args) : LaunchForget : MusicLive = False : SkillOn = False : SkillFlash = 0 : LodeStop : SaveOver : LoopN = 0 : GemOneAt = 0 : GemTwoAt = 0 : RunStop : RushOn = False : MinerOn = False : ForkForget : GateForget : ModeStop : CalloutQueue = "" : BallEnd : End Function
Function OnGameEnded(args) : SpireLevel "C", 1 : PowerOn : If LodeOver Then LodeRestore
	GemsMixed : ArrowsRest : AttractTimer.Enabled = True : CoilsOff 0 : GameMessageNext "GAME OVER"
End Function
Sub LaunchForget                'GLF can still have an order to launch a saved or an extra ball when the ball is over, and would shoot out the next one by itself
	Dim n
	For Each n In Array("multiball_miner", "multiball_gemrush", "multiball_fork", "multiball_lode", "ball_save_new_ball", "ball_save_kicker", "ball_save_crystal", "ball_save_outlane")
		RemoveDelay n & "_queued_release" : RemoveDelay n & "_auto_launch"
	Next
End Sub
Function OnTiltWarning(args) : GameMessage "WARNING" : End Function
Function OnTilt(args) : CoilsOff 1 : GateForget : SkillOn = False : SkillFlash = 0 : LodeStop : LoopN = 0 : GemOneAt = 0 : GemTwoAt = 0 : RunStop : RushOn = False : MinerOn = False : ForkForget : ModeStop : ShootAgain.State = 0 : MessageQueue = "" : GameMessage "TILT" : End Function
' Ball save begins when a new ball drops out of the helix (SwServed), or at the first points if it got onto the playfield some other way.
' The ball that it sends back does not get another one.
Dim Served
Served = False
Sub SwServed_Hit : ForkWaitEnd = 0 : BallServed : End Sub
Sub BallServed
	If Not GlfLoaded Then Exit Sub
	If Served Or Not BallLive Then Exit Sub
	Served = True
	DispatchPinEvent "vc_served", Null
End Sub
Function OnSaveLight(args)      'Shoot Again flashes as long as ball save is on
	If args(0) = 0 Then
		If GameTime >= SaveUntil - 60 Then ShootAgainRest       'the other ball save may still be on
	Else
		ShootAgain.BlinkInterval = 250 : ShootAgain.State = args(0)
		SaveUntil = GameTime + BallSaveSeconds * 1000
	End If
End Function
' The first KICK_SAVES hits on the kicking target give a short ball save. One that comes while there is a longer one anyway does not use any up.
Dim SaveUntil, KickSaveEnd, MultiSaveUntil      'SaveUntil: until when Shoot Again flashes. KickSaveEnd: until when the kicker's save, or the center crystal's, is on. MultiSaveUntil: the same for a multiball's
SaveUntil = 0 : KickSaveEnd = 0 : MultiSaveUntil = 0
Sub KickSave
	If Not GlfLoaded Or BallSaveSeconds = 0 Then Exit Sub
	If Not BallLive Or LodeOn Then Exit Sub
	If SaveUntil > GameTime + KICK_SAVE_MS Or GameTime < KickSaveEnd Then Exit Sub
	If CLng(GetPlayerState("kick_saves")) >= KICK_SAVES Then Exit Sub
	PlayerAdd "kick_saves", 1
	KickSaveEnd = GameTime + KICK_SAVE_MS + KICK_GRACE + 100
	DispatchPinEvent "vc_kick_save", Null
End Sub
Function OnKickSave(args)
	ShootAgain.BlinkInterval = 100 : ShootAgain.State = 2
	SaveUntil = GameTime + KICK_SAVE_MS
End Function
Sub ForkSave                    'the center crystal lets go of the only ball
	If Not GlfLoaded Or BallSaveSeconds = 0 Then Exit Sub
	If Not BallLive Or LodeOn Or SaveUntil > GameTime + FORK_SAVE_MS Then Exit Sub
	KickSaveEnd = GameTime + FORK_SAVE_MS + KICK_GRACE + 100
	DispatchPinEvent "vc_fork_let_go", Null
End Sub
Function OnForkSave(args)
	ShootAgain.BlinkInterval = 250 : ShootAgain.State = 2
	SaveUntil = GameTime + FORK_SAVE_MS
End Function
Function OnMinerSave(args)
	ShootAgain.BlinkInterval = 250 : ShootAgain.State = 2
	SaveUntil = GameTime + MINER_SAVE_MS : MultiSaveUntil = SaveUntil
End Function
Function OnLodeSave(args)
	ShootAgain.BlinkInterval = 250 : ShootAgain.State = 2
	SaveUntil = GameTime + LodeSaveMs : MultiSaveUntil = SaveUntil
End Function
Function OnSaveHurry(args) : If ShootAgain.State = 2 Then ShootAgain.BlinkInterval = 100
End Function
Sub ShootAgainRest              'without ball save the light means: this player has an extra ball
	ShootAgain.State = Abs(CLng(GetPlayerState("extra_balls")) > 0)
End Sub
Function OnBallSaved(args) : ToyHit 136 : GameMessage "BALL SAVED" : PlayClip 11, "SFX_Saved", 1, SavedVolume, 0 : PlungeSaved = GameTime + PLUNGE_SAVED_MS : SaveForget args(0) : OutlaneSaved args(0) : If GameTime >= SaveUntil Then ShootAgainRest
End Function
Sub SaveOver : MultiSaveUntil = 0 : SaveForget "new_ball" : SaveForget "kicker" : SaveForget "crystal" : SaveForget "outlane" : ShootAgainRest : End Sub
' Outlane saves. The right one is lit by lighting all four bolts of the Mana Well, the left one by OUTLANE_HITS hits on the
' striker since it was last used. Every time a player lights one, the next one on that side takes more. A lit one stays lit, from ball to ball, until a ball rolls down its outlane: then that
' ball is saved, unless another ball save takes it first (it stays lit then). Their small diamond inserts show which ones are lit.
Const OUTLANE_HITS = 3          'for the first left one, and one more every time after that
Const OUTLANE_WELLS = 3         'the first right one takes all four bolts once, the second one twice, and from then on this many times
Const OUTLANE_SAVE_MS = 4000    'from the outlane switch: time enough for the ball to reach the drain
Const OUTLANE_ROLL_MS = 1500    'with the hidden second that every ball save has on top, more than any ball needs from there to the drain
Const SAVE_COLOR = &HC8F0FF     'warm white
Sub OutlanesShow
	LaneLeftOut.Color = SAVE_COLOR : LaneRightOut.Color = SAVE_COLOR : LaneLeftOut_Lit.Color = SAVE_COLOR : LaneRightOut_Lit.Color = SAVE_COLOR
	LaneLeftOut.State = Abs(CLng(GetPlayerState("save_left")) > 0)
	LaneRightOut.State = Abs(CLng(GetPlayerState("save_right")) > 0)
End Sub
Sub OutlaneLight(side)          '"left" or "right"
	If CLng(GetPlayerState("save_" & side)) > 0 Then Exit Sub
	SetPlayerState "save_" & side, 1 : PlayerAdd "saves_" & side, 1 : OutlanesShow
	GameMessageNext UCase(side) & " OUTLANE SAVE"
End Sub
Sub OutlaneStep                 'a hit on the striker, towards the left outlane save
	If Not BallLive Or glf_gameTilted Or LodeOn Then Exit Sub
	If CLng(GetPlayerState("save_left")) > 0 Then Exit Sub
	If PlayerAdd("save_striker", 1) < OUTLANE_HITS + CLng(GetPlayerState("saves_left")) Then Exit Sub
	SetPlayerState "save_striker", 0 : OutlaneLight "left"
End Sub
Sub OutlaneWell                 'all four bolts of the Mana Well, towards the right outlane save
	Dim need : need = 1 + CLng(GetPlayerState("saves_right")) : If need > OUTLANE_WELLS Then need = OUTLANE_WELLS
	If CLng(GetPlayerState("save_right")) > 0 Then Exit Sub
	If PlayerAdd("save_well", 1) < need Then Exit Sub
	SetPlayerState "save_well", 0 : OutlaneLight "right"
End Sub
Sub OutlaneRolled(side)
	If Not GlfLoaded Or Not BallLive Or glf_gameTilted Or LodeOn Then Exit Sub
	If CLng(GetPlayerState("save_" & side)) = 0 Then Exit Sub
	If GameTime < OutlaneOnUntil Then Exit Sub        'the outlane save is on already and takes one ball: this insert stays lit
	OutlaneSpare = ""
	If SaveUntil > GameTime + OUTLANE_ROLL_MS Then Exit Sub       'another ball save is on for long enough
	If SaveUntil > GameTime Or GameTime < KickSaveEnd Then
		OutlaneSpare = side                 'another ball save is on, but it can run out before the ball is in the drain: OnBallSaved sees which one it took
	Else
		OutlaneUse side
	End If
	OutlaneOnUntil = GameTime + OUTLANE_SAVE_MS
	DispatchPinEvent "vc_outlane_save", Null
End Sub
Dim OutlaneSpare, OutlaneOnUntil : OutlaneSpare = "" : OutlaneOnUntil = 0      'OutlaneOnUntil: until when the outlane save is on
Sub OutlaneUse(side) : SetPlayerState "save_" & side, 0 : OutlanesShow : End Sub
Sub OutlaneSaved(name)          'name: the ball save that took a ball
	If OutlaneSpare = "" Then Exit Sub
	If name = "outlane" Then
		OutlaneUse OutlaneSpare
	Else
		DispatchPinEvent "vc_outlane_off", Null : OutlaneOnUntil = 0
		RemoveDelay "ball_save_outlane_disable"
	End If
	OutlaneSpare = ""
End Sub
Sub SaveForget(name)            'GLF does not say when a save is used up, and its old timer could end the next one
	SaveUntil = 0 : If MultiSaveUntil > GameTime Then SaveUntil = MultiSaveUntil      'a multiball's ball save goes on
	If name = "kicker" Or name = "crystal" Then KickSaveEnd = 0
	If name = "outlane" Then OutlaneOnUntil = 0
	RemoveDelay "ball_save_" & name & "_disable" : RemoveDelay "ball_save_" & name & "_grace_period" : RemoveDelay "ball_save_" & name & "_hurry_up_time"
End Sub

Sub CoilsOff(off)               'a tilt also switches off the slingshots and the striker
	LeftSlingShot.Disabled = off : RightSlingShot.Disabled = off : KickTarget.Disabled = off
End Sub

' The way from the drain into the trough is shut until a ball sits in the drain. Otherwise a ball that rolls in from the
' left would slip past the drain, and the game would never know that it was lost.
Dim DoorShuts
DoorShuts = 0
Sub TroughDoorUpdate
	If Drain.BallCntOver > 0 Then DoorShuts = GameTime + 300
	TroughDoor.Collidable = (GameTime > DoorShuts)
End Sub

Sub AutoPlunge(ball)
	If Not IsObject(ball) Then Exit Sub
	ball.VelX = 0 : ball.VelY = -AUTO_PLUNGE
	ToyHit 107
	PlaySound SoundFX("plunger",DOFContactors),0,1,AudioPan(Plunger),0.25,0,0,1,AudioFade(Plunger)
End Sub

' GLF switches the flippers on with the ball and off between balls, after a tilt and after the game.
Dim LeftFlipUp, RightFlipUp
LeftFlipUp = False : RightFlipUp = False
Sub LeftFlip(on_)
	If CBool(on_) = LeftFlipUp Then Exit Sub
	LeftFlipUp = CBool(on_) : ToyHold 101, on_
	If LeftFlipUp Then
		FlipperActivate LeftFlipper, LFPress
		LF.Fire 'nFozzy: replaces LeftFlipper.RotateToEnd
		PlaySound SoundFX("fx_flipperup",DOFFlippers), 0, .67, AudioPan(LeftFlipper), 0.05,0,0,1,AudioFade(LeftFlipper)
	Else
		FlipperDeactivate LeftFlipper, LFPress
		LeftFlipper.RotateToStart
		PlaySound SoundFX("fx_flipperdown",DOFFlippers), 0, 1, AudioPan(LeftFlipper), 0.05,0,0,1,AudioFade(LeftFlipper)
	End If
End Sub

Sub RightFlip(on_)
	If CBool(on_) = RightFlipUp Then Exit Sub
	RightFlipUp = CBool(on_) : ToyHold 102, on_
	If RightFlipUp Then
		FlipperActivate RightFlipper, RFPress
		RF.Fire 'nFozzy: replaces RightFlipper.RotateToEnd
		FlipperActivate RightFlipper001, RFPress1
		RightFlipper001.RotateToEnd
		PlaySound SoundFX("fx_flipperup",DOFFlippers), 0, .67, AudioPan(RightFlipper), 0.05,0,0,1,AudioFade(RightFlipper)
	Else
		FlipperDeactivate RightFlipper, RFPress
		RightFlipper.RotateToStart
		FlipperDeactivate RightFlipper001, RFPress1
		RightFlipper001.RotateToStart
		PlaySound SoundFX("fx_flipperdown",DOFFlippers), 0, 1, AudioPan(RightFlipper), 0.05,0,0,1,AudioFade(RightFlipper)
	End If
End Sub

Sub AddScore(points)
	If Not glf_gameStarted Or glf_gameTilted Or glf_BIP = 0 Then Exit Sub
	BallServed
	SkillOn = False             'whatever scores first ends the skill shots, also the skill shot itself
	SetPlayerState "score", GetPlayerState("score") + WithX(points)
End Sub

' The score panel: a full DMD of 1280x720, drawn by VPX's own FlexDMD with the pictures and fonts in the dmd folder. VPX shows
' it on the ScoreView display (the third screen of a cabinet). If that is off, ScoreText shows the same picture on the desktop view.
' Without the dmd folder, ScoreText shows the score as plain text.
Dim Panel, PanelUp, PanelGame, PanelAttract, PanelPlayer, PanelBall, PanelCart, PanelGemOn(2), PanelGemOff(2), PanelScore, PanelMessage, PanelNames(3), PanelScores(3)
Dim PlayersSeen : PlayersSeen = 0
Dim ScoreShown, MessageText, MessageEnd, MessageQueue
MessageQueue = ""
ScoreShown = "" : MessageText = "" : MessageEnd = 0 : PanelUp = False
PanelStart

Sub PanelStart
	Dim folder, i, f
	On Error Resume Next
	folder = BackglassDir & "\dmd\"
	If Not CreateObject("Scripting.FileSystemObject").FileExists(folder & "game.png") Then Exit Sub
	Set Panel = CreateObject("FlexDMD.FlexDMD")
	If Err Then Exit Sub
	Panel.GameName = cGameName
	Panel.RenderMode = 2 : Panel.Width = 1280 : Panel.Height = 720 : Panel.Clear = True        '2 = full colour
	Panel.Run = True : Panel.Show = True
	Panel.LockRenderThread
	Set PanelAttract = Panel.NewImage("attract", folder & "attract.png") : Panel.Stage.AddActor PanelAttract
	Set PanelGame = Panel.NewImage("game", folder & "game.png") : Panel.Stage.AddActor PanelGame
	For i = 0 To 2
		Set PanelGemOff(i) = Panel.NewImage("gemoff" & i, folder & "gem_off.png") : Panel.Stage.AddActor PanelGemOff(i)
		Set PanelGemOn(i) = Panel.NewImage("gemon" & i, folder & Array("gem_yellow.png", "gem_green.png", "gem_white.png")(i)) : Panel.Stage.AddActor PanelGemOn(i)
		PanelGemOff(i).SetAlignedPosition 560 + 80 * i, 130, 4 : PanelGemOn(i).SetAlignedPosition 560 + 80 * i, 130, 4
	Next
	Set f = Panel.NewFont(folder & "label.fnt", RGB(255, 255, 255), RGB(0, 0, 0), 0)
	Set PanelPlayer = PanelLabel("player", f) : Set PanelBall = PanelLabel("ball", f) : Set PanelCart = PanelLabel("cart", f)
	For i = 0 To 3 : Set PanelNames(i) = PanelLabel("name" & i, f) : Next
	Set f = Panel.NewFont(folder & "label_small.fnt", RGB(255, 255, 255), RGB(0, 0, 0), 0)
	For i = 0 To 3 : Set PanelScores(i) = PanelLabel("score" & i, f) : Next
	Set PanelScore = PanelLabel("score", Panel.NewFont(folder & "score.fnt", RGB(255, 255, 255), RGB(0, 0, 0), 0))
	Set PanelMessage = PanelLabel("message", Panel.NewFont(folder & "message.fnt", RGB(255, 255, 255), RGB(0, 0, 0), 0))
	Panel.UnlockRenderThread
	PanelUp = (Err.Number = 0)
	If Not PanelUp Then Panel.Run = False : Exit Sub
	ScoreText.DMD = True
	If Setting("ScoreView", "ScoreViewOutput") <> "" And Setting("ScoreView", "ScoreViewOutput") <> "0" Then ScoreText.Visible = False        'VPX shows the panel itself: once is enough
End Sub

Function PanelLabel(name, font)
	Set PanelLabel = Panel.NewLabel(name, font, " ")
	Panel.Stage.AddActor PanelLabel
End Function

' Writes a label at a spot: 3 = x is the left edge, 4 = the middle, 5 = the right edge. An empty text hides it.
Sub PanelWrite(label, text, x, y, align)
	label.Visible = (text <> "")
	If text = "" Then Exit Sub
	label.Text = text : label.SetAlignedPosition x, y, align
End Sub

Sub GameMessage(text)
	MessageText = text : MessageEnd = GameTime + 3000
	If text = "" Then MessageQueue = ""
End Sub

Sub GameMessageNext(text)        'shows it after the message that is up now; messages that have to wait make the others shorter
	If MessageText = "" Then GameMessage text : Exit Sub
	MessageQueue = MessageQueue & text & "|"
	If MessageEnd > GameTime + 1500 Then MessageEnd = GameTime + 1500
End Sub

Function ScoreString(n) : ScoreString = FormatNumber(n, 0, -1, 0, -1) : End Function

Sub ScoreTimer_Timer
	If GlfLoaded Then RushTick : EndTick : CountWatch
	Dim playing, player, ball, cart, have, message, count, scores(3), i, t
	If GameTime > MessageEnd Then
		MessageText = ""
		If MessageQueue <> "" Then
			i = InStr(MessageQueue, "|")
			MessageText = Left(MessageQueue, i - 1) : MessageQueue = Mid(MessageQueue, i + 1)
			If MessageQueue = "" Then MessageEnd = GameTime + 3000 Else MessageEnd = GameTime + 1500
		End If
	End If
	message = MessageText : player = 0 : ball = "" : cart = "" : have = "" : count = 0 : playing = False
	If Not GlfLoaded Then
		message = "CAN'T START"
	ElseIf glf_gameStarted And Not IsNull(glf_currentPlayer) Then
		playing = True : ball = GetPlayerState("ball") : count = UBound(glf_playerState.Keys()) + 1
		For i = 0 To count - 1
			scores(i) = ScoreString(GetPlayerStateForPlayer(i, "score"))
			If glf_currentPlayer = "PLAYER " & (i + 1) Then player = i + 1
		Next
		If count > PlayersSeen And PlayersSeen > 0 Then Callout "VO_Miner", 1, 1500, 200
		PlayersSeen = count
		If EndStep > 0 And player > 0 Then scores(player - 1) = ScoreString(EndScore) : message = EndText
	Else
		PlayersSeen = 0
		If glf_machine_vars.Exists("last_game_players") Then count = glf_machine_vars("last_game_players").Value
		For i = 0 To count - 1 : scores(i) = ScoreString(glf_machine_vars("player" & (i + 1) & "_score").Value) : Next
		If message = "" And (Not PanelUp Or GameTime Mod 1800 < 1200) Then message = "PRESS START"       'the panel blinks it
	End If

	If RushOn And message = "" Then message = "GEM RUSH"
	t = playing & "|" & player & "|" & ball & "|" & cart & have & "|" & message & "|" & Join(scores, "|")
	If t = ScoreShown Then Exit Sub
	ScoreShown = t
	If PanelUp Then
		PanelDraw playing, player, ball, cart, have, message, count, scores
	Else
		t = message
		If playing Then t = "BALL " & ball & "  " & cart
		For i = 0 To count - 1
			If player = i + 1 Then t = t & vbNewLine & "> " Else t = t & vbNewLine & "   "
			t = t & "P" & (i + 1) & "  " & scores(i)
		Next
		If playing And message <> "" Then t = t & vbNewLine & message
		If Not GlfLoaded Then t = t & vbNewLine & "vpx-glf.vbs is missing." & vbNewLine & "Put it next to the table."
		ScoreText.Text = t
	End If
End Sub

Sub PanelDraw(playing, player, ball, cart, have, message, count, scores)
	Dim i, x, score
	Panel.LockRenderThread
	PanelGame.Visible = playing : PanelAttract.Visible = Not playing
	If player > 0 Then
		score = scores(player - 1)
		PanelWrite PanelPlayer, "PLAYER " & player, 50, 60, 3
		PanelWrite PanelBall, "BALL " & ball, 1230, 60, 5
		PanelWrite PanelCart, cart, 640, 50, 4
	Else
		score = ""
		PanelWrite PanelPlayer, "", 0, 0, 3 : PanelWrite PanelBall, "", 0, 0, 5 : PanelWrite PanelCart, "", 0, 0, 4
	End If
	For i = 0 To 2
		PanelGemOff(i).Visible = playing And Mid(have, i + 1, 1) = "0" : PanelGemOn(i).Visible = playing And Mid(have, i + 1, 1) = "1"
	Next
	PanelWrite PanelScore, score, 640, 280, 4
	If playing Then PanelWrite PanelMessage, message, 640, 455, 4 Else PanelWrite PanelMessage, message, 640, 510, 4
	For i = 0 To 3                       'everybody's score along the bottom; a single player only sees it after the game
		x = 640 + (i - (count - 1) / 2) * 245
		If i < count And (count > 1 Or Not playing) Then
			PanelWrite PanelNames(i), "P" & (i + 1), x, 608, 4 : PanelWrite PanelScores(i), scores(i), x, 658, 4
		Else
			PanelWrite PanelNames(i), "", 0, 0, 4 : PanelWrite PanelScores(i), "", 0, 0, 4
		End If
	Next
	If Not GlfLoaded Then
		PanelWrite PanelNames(0), "VPX-GLF.VBS IS MISSING.", 640, 608, 4
		PanelWrite PanelNames(1), "PUT IT NEXT TO THE TABLE.", 640, 660, 4
	End If
	Panel.UnlockRenderThread
End Sub

'*****GI Lights On
dim xx

For each xx in GI:xx.State = 1: Next

'**********Sling Shot Animations
' Rstep and Lstep  are the variables that increment the animation
'****************
Dim RStep, Lstep

Sub RightSlingShot_Slingshot
	RS.VelocityCorrect(ActiveBall)
	HitScore PTS_SLING : ToyHit 104
    PlaySound SoundFX("right_slingshot",DOFContactors), 0,1, 0.05,0.05 '0,1, AudioPan(RightSlingShot), 0.05,0,0,1,AudioFade(RightSlingShot)
    RSling.Visible = 0
    RSling1.Visible = 1
    sling1.rotx = 20
    RStep = 0
    RightSlingShot.TimerEnabled = 1
	gi1.State = 0:Gi2.State = 0
End Sub

Sub RightSlingShot_Timer
    Select Case RStep
        Case 3:RSLing1.Visible = 0:RSLing2.Visible = 1:sling1.rotx = 10
        Case 4:RSLing2.Visible = 0:RSLing.Visible = 1:sling1.rotx = 0:RightSlingShot.TimerEnabled = 0:gi1.State = 1:Gi2.State = 1
    End Select
    RStep = RStep + 1
End Sub

Sub LeftSlingShot_Slingshot
	LS.VelocityCorrect(ActiveBall)
	HitScore PTS_SLING : ToyHit 103
    PlaySound SoundFX("left_slingshot",DOFContactors), 0,1, -0.05,0.05 '0,1, AudioPan(LeftSlingShot), 0.05,0,0,1,AudioFade(LeftSlingShot)
    LSling.Visible = 0
    LSling1.Visible = 1
    sling2.rotx = 20
    LStep = 0
    LeftSlingShot.TimerEnabled = 1
	gi3.State = 0:Gi4.State = 0
End Sub

Sub LeftSlingShot_Timer
    Select Case LStep
        Case 3:LSLing1.Visible = 0:LSLing2.Visible = 1:sling2.rotx = 10
        Case 4:LSLing2.Visible = 0:LSLing.Visible = 1:sling2.rotx = 0:LeftSlingShot.TimerEnabled = 0:gi3.State = 1:Gi4.State = 1
    End Select
    LStep = LStep + 1
End Sub


'*****************************************
'   The diverter in the clear ramp
'*****************************************
' The clear ramp around the Mana Well ends in the right inlane. A flag of boards stands in it (GateFlag_*), on a shaft. Down, it lies along the right wall,
' and the ball rolls past. Up, it stands across the ramp, and the ball leaves through the opening in the left wall and crosses to the left flipper.
' The target beside the ramp's mouth (GateTarget) swings it up for GATE_MS. Another hit in that time starts the time again.
' It never moves while a ball is in the ramp near it: it waits until that one is through.
' In a real game: a flag diverter, with its coil below the board (strong to swing, weak to hold), and one standup target.
' art/props/scripts/diverter.py makes its parts. GateUp and GateDown are what the ball hits.
Const GATE_MS = 15000
Const GATE_UP = 141              'which way the flag points, clockwise from the right
Const GATE_DOWN = 102
Const GATE_SWING_MS = 60
Dim GateWanted, GateEnd, GateV    'GateV: 0 down, 1 up
GateWanted = False : GateEnd = 0 : GateV = 0
GateTarget.TimerInterval = 10 : GateTarget.TimerEnabled = False
GateMove 0

Sub GateMove(v)
	GateV = v
	GateFlag_Iron.RotZ = GATE_DOWN + (GATE_UP - GATE_DOWN) * v : GateFlag_Boards.RotZ = GateFlag_Iron.RotZ
	GateDown.Collidable = (v = 0) : GateUp.Collidable = (v = 1)
End Sub
Function GateBusy                'a ball is in its way, or about to be
	Dim b
	GateBusy = False
	For Each b In GetBalls
		If b.Z > 40 And b.X > 755 And b.Y > 1060 And b.Y < 1345 Then GateBusy = True
	Next
End Function
Sub GateTarget_Hit
	PlaySoundAt "target", GateTarget_Face
	HitScore PTS_TARGET
	If Not BallLive Or PowerOff Then Exit Sub
	GateEnd = GameTime + GATE_MS : GateWanted = True : GateTarget.TimerEnabled = True
End Sub
Sub GateTarget_Timer
	Dim v
	If GateWanted And GameTime > GateEnd Then GateWanted = False
	If GateWanted Then v = 1 Else v = 0
	If GateV = v Then
		If v = 0 Then GateTarget.TimerEnabled = False
		Exit Sub
	End If
	If GateV = 0 Or GateV = 1 Then
		If GateBusy Then Exit Sub
		PlayClip 13, "SFX_Creak", v - 2, CreakVolume, AudioPan(GateFlag_Iron)
		If v = 1 Then ToyHit 110 : PlaySound SoundFX("fx_Flipperup",DOFContactors), 0, 0.4, AudioPan(GateFlag_Iron), 0.05, 0, 0, 1, AudioFade(GateFlag_Iron)
	End If
	If v = 1 Then GateMove Min1(GateV + 10 / GATE_SWING_MS) Else GateMove Max0(GateV - 10 / GATE_SWING_MS)
End Sub
Sub GateForget : GateWanted = False : End Sub         'the ball is over, or tilted: it swings back
Function Min1(v) : If v > 0.999 Then Min1 = 1 Else Min1 = v
End Function
Function Max0(v) : If v < 0.001 Then Max0 = 0 Else Max0 = v
End Function

'*****************************************
'   The ball lock of the center crystal
'*****************************************
' A target (CrystalTarget) at the back of the lane in front of the center crystal. In front of it is the fork: two pins (Fork1, Fork2) on one
' coil, which come up through the board behind a ball and hold it there. The gap between them is smaller than a ball, so it stays, but a ball that
' is shot up the lane still touches it between the pins and knocks it into the target. When the pins drop, the ball rolls out.
' Normally the pins are down, and it is a target like any other. They hold a ball:
'   at the start of a crystal mode  while the light show runs and the miner talks. Then it is let go, and the mode begins (ModeGo)
'   in Resonance                   the shot that starts it (see "Resonance"). If the ball gets away before the pins are up, nothing has happened. GLF then serves
'                                  another ball (vc_fork, a multiball of two), and ForkOn is True until only one is left. If the ball in play drains, the
'                                  held one is let go, so the game goes on with it. After the last jackpot it is let go too, and both are in play
'   at the start of the finale     until the well bursts
' In a real game: one coil for the pins, one standup target, and an optical switch between the pins and the target.
Const FORK_Y = 345               'the line of the pins: art/props/scripts/fork.py has their sizes
Const FORK_CLEAR = 19            'a ball whose middle is this far behind it is behind the pins
Const FORK_UP = 0                'height of the pins when they are up, and down: below the board, with their points
Const FORK_DOWN = -56
Const FORK_RISE_MS = 30          'from the hit on the target until they are up, as long as a real coil takes
Const FORK_REST_MS = 700         'the ball that was caught still rattles for this long: no hits
Const FORK_HIT_MS = 400          'and after every hit
Const FORK_SERVE_MS = 700        'then the next ball is sent out
Const FORK_WAIT_MS = 10000       'the lantern waits for it, but not longer than this
Const FORK_RES = 0, FORK_LODE = 1, FORK_MODE = 2
Dim ForkState, ForkOn, ForkFor, ForkSent, ForkAt, ForkHitAt, ForkWaitEnd      'ForkState: 0 down, 1 coming up, 2 up with a ball behind it. ForkFor: what it holds the ball for
ForkState = 0 : ForkOn = False : ForkFor = FORK_RES : ForkSent = False : ForkAt = 0 : ForkHitAt = 0 : ForkWaitEnd = 0
CrystalTarget.TimerInterval = 10 : CrystalTarget.TimerEnabled = False
ForkMove 0 : Fork1.Collidable = False : Fork2.Collidable = False

Sub ForkMove(v) : Fork1.Z = FORK_DOWN + (FORK_UP - FORK_DOWN) * v : Fork2.Z = Fork1.Z : End Sub
Function ForkWaits : ForkWaits = (ForkState > 0 And GameTime < ForkWaitEnd) : End Function      'a ball is held, and no other one is in play yet
Function ForkBehind              'how many balls are behind the line of the pins
	Dim b : ForkBehind = 0
	For Each b In GetBalls
		If b.Y < FORK_Y - FORK_CLEAR + 1 And b.Y > 200 And b.X > 350 And b.X < 445 And b.Z < 100 Then ForkBehind = ForkBehind + 1
	Next
End Function

Sub CrystalTarget_Hit
	PlaySoundAt "target", CrystalTarget_Face
	If GameTime < ForkHitAt + FORK_HIT_MS Or ForkState = 1 Then Exit Sub
	If ForkState = 2 And GameTime < ForkAt + FORK_REST_MS Then Exit Sub
	ForkHitAt = GameTime
	HitScore PTS_SHOT
	PulseStart
	If WellCalls Then
		LodeStart
		ForkFor = FORK_LODE : ForkCatch
	ElseIf ModeCalls Then
		ForkFor = FORK_MODE : ForkCatch           'ModeStart, once the ball is held
	Else
		ModeShot 6
		ResHit
	End If
End Sub

' Every hit on the target sends a pulse of light up through the center crystal, with a sound: it goes dark, a bright band climbs from its foot to its tip and lights
' up what is around it, and then the crystal goes on with what it was doing. SpireLevel keeps what the game wants of it in the meantime.
Const PULSE_MS = 650             'from the foot to the tip and out
Const PULSE_DIM = 0.04           'how bright the rest is meanwhile
Dim PulseAt, PulseLevel : PulseAt = -1 : PulseLevel = 1      'PulseAt: when it started, -1 = not now. PulseLevel: how full the game wants the crystal
Sub PulseStart
	PulseAt = GameTime : PulseTick : CrystalTarget.TimerEnabled = True
	PlayClip 12, "SFX_Crystal", 1, CrystalVolume, AudioPan(CrystalTarget_Face)
End Sub
Sub PulseTick
	Dim i, t, v, z : If PulseAt < 0 Then Exit Sub
	t = (GameTime - PulseAt) / PULSE_MS : z = Array(SpireC_B, SpireC_M, SpireC_T, SpireC_Spill)
	If t >= 1 Or t < 0 Then
		PulseAt = -1 : SpireLevel "C", PulseLevel : Exit Sub
	End If
	For i = 0 To 3                  'the bands light one after the other, and what is around the crystal goes with the tip
		v = 1 - Abs(t - Array(0.08, 0.32, 0.6, 0.62)(i)) / 0.3 : If v < 0 Then v = 0
		z(i).State = PULSE_DIM + (1 - PULSE_DIM) * v
	Next
End Sub

Sub ForkCatch
	ForkState = 1 : ForkAt = GameTime : ForkSent = False : ForkWaitEnd = GameTime + FORK_WAIT_MS
	CrystalTarget.TimerEnabled = True
	ToyHit 109
	PlaySound SoundFX("fx_Flipperup",DOFContactors), 0, 0.6, AudioPan(CrystalTarget_Face), 0.05, 0, 0, 1, AudioFade(CrystalTarget_Face)
End Sub

Sub CrystalTarget_Timer
	Dim v
	PulseTick
	If ForkState = 0 Then
		If PulseAt < 0 Then CrystalTarget.TimerEnabled = False
		Exit Sub
	End If
	If ForkState = 1 Then
		v = (GameTime - ForkAt) / FORK_RISE_MS : If v > 1 Then v = 1
		ForkMove v
		If v < 1 Then Exit Sub
		If ForkBehind = 0 Then ForkDrop : Exit Sub             'it got away: the next one, then
		Fork1.Collidable = True : Fork2.Collidable = True : ForkState = 2
		If ForkFor = FORK_RES Then ResBegin
		If ForkFor = FORK_MODE Then ModeStart NextCrystal
	End If
	v = ForkBehind
	If ForkFor = FORK_LODE Then
		If v = 0 Or Not LodeOn Or LodeStage >= 0 Then ForkDrop
		Exit Sub
	End If
	If ForkFor = FORK_MODE Then
		If v = 0 Or ShowAt = 0 Then ForkDrop : ModeGo
		Exit Sub
	End If
	If Not ForkSent And (v = 0 Or GameTime >= ForkAt + FORK_SERVE_MS) Then        'also when the held ball has jumped out: Resonance is on
		ForkSent = True : ForkOn = True
		DispatchPinEvent "vc_fork", Null
	End If
	If v = 0 Or v > 1 Then ForkDrop                 'the ball in play has jumped over the pins: both come out, or none would be in play
End Sub

Sub ForkDrop
	If ForkState = 0 Then Exit Sub
	ForkState = 0 : ForkWaitEnd = 0 : ToyHit 109
	Fork1.Collidable = False : Fork2.Collidable = False : ForkMove 0
	PlaySound SoundFX("fx_Flipperdown",DOFContactors), 0, 0.6, AudioPan(CrystalTarget_Face), 0.05, 0, 0, 1, AudioFade(CrystalTarget_Face)
End Sub

Sub ForkForget : ForkOn = False : ResOn = False : ForkSaveAt = 0 : ForkDrop : End Sub        'the ball is over, or tilted
Function OnForkEnded(args)      'only one ball is left: if that is the held one, it comes out
	ForkOn = False
	If ForkState > 0 Then ForkSaveAt = GameTime + 100       'not now: GLF is still busy with the ball that has just drained
	ResEnd
End Function
Dim ForkSaveAt : ForkSaveAt = 0

'*****************************************
'   Resonance, the mode of the center crystal
'*****************************************
' It runs beside the gems, and has nothing to do with the white arrows. But as soon as those have the next crystal ready, the target starts that one
' instead (ModeCalls): Resonance keeps its charge and waits, and hits do not charge it, until that mode has begun.
'   charge   RES_HITS hits on the target, and one more every time the mode has been played (res_hits, res_done). The crystal fills up with them. Not in a
'            multiball or a cart run
'   start    a charged crystal pulses while the lantern is at RES_LAMP or above and nothing else is on. A hit then starts it: the fork holds the ball, and
'            another one is served
'   play     every RES_EACH hits on the held ball pay a jackpot (RES_PTS). With the lantern below RES_LAMP the crystal is dim and hits do nothing
'   reward   every jackpot makes a full lantern last RES_LAMP_MORE seconds longer for the rest of the game (lamp_extra), RES_LAMP_MOST times at most. The
'            RES_CRYSTAL-th jackpot of the game (prog2) activates the crystal, for the playfield multiplier
'   end      after the last jackpot, with both balls in play, or when one of the two is lost
' When the crystal needs light, the arrows at the two spinner lanes flash amber.
Const RES_HITS = 3
Const RES_LAMP = 0.5
Const RES_EACH = 2
Const RES_JACKPOTS = 5
Const RES_CRYSTAL = 2
Const RES_LAMP_MORE = 15
Const RES_LAMP_MOST = 5
Dim RES_PTS, ResOn, ResCount     'ResOn: it runs. ResCount: hits on the held ball since it started
RES_PTS = Array(0, 3000000, 6000000, 9000000, 12000000, 30000000)
ResOn = False : ResCount = 0
Function ResNeed : ResNeed = RES_HITS + CLng(GetPlayerState("res_done")) : End Function
Function ResCharged : ResCharged = (CLng(GetPlayerState("res_hits")) >= ResNeed) : End Function
Function ResLight : ResLight = (LampLevel >= RES_LAMP) : End Function
Function ResBusy : ResBusy = ResOn Or ForkOn : End Function          'it runs, or its two balls are still in play
Function ResReady : ResReady = (ModesOn And BallLive And glf_BIP = 1 And ResCharged And ResLight And Not ModeReady And ModeMayStart) : End Function
Function ResWantsLight : ResWantsLight = (ModesOn And Not ResLight And (ResOn Or (ResCharged And Not ModeReady And ModeMayStart))) : End Function

Sub ResHit                      'a hit on the target, or on the ball that the fork holds in front of it
	If Not GlfLoaded Then Exit Sub
	If Not ModesOn Or Not BallLive Or RunOn Or LodeOn Or ShowAt > 0 Then Exit Sub
	If ResOn Then
		If Not ResLight Then Exit Sub
		ResCount = ResCount + 1
		If ResCount Mod RES_EACH = 0 Then ResJackpot ResCount \ RES_EACH
	ElseIf ResReady Then
		If ForkState = 0 Then ForkFor = FORK_RES : ForkCatch            'ResBegin, once the ball is held
	ElseIf Not (MinerOn Or RushOn Or ForkOn Or ResCharged Or ModeReady) Then
		PlayerAdd "res_hits", 1
	End If
End Sub

Sub ResBegin
	ResOn = True : ResCount = 0
	SetPlayerState "res_hits", 0 : PlayerAdd "res_done", 1
	PlayClip 7, "SFX_ModeStart", 1, ModeStartVolume, 0
	If CrystalsDone = 0 Then CalloutOnce "VO_CrystalStart", 3200, 900
	If CrystalsDone = 1 And Tier(2) = 0 Then StoryCallout 5, 900
	GameMessage "RESONANCE"
	MessageEnd = GameTime + ShowMs + 600
	ModeShow
	ShowStart 2
End Sub

Sub ResJackpot(n)               'the n-th since it started
	AddScore RES_PTS(n) : ToyHit 126
	PlayClip 9, "SFX_Jackpot", 1, JackpotVolume, 0
	If CLng(GetPlayerState("lamp_extra")) < RES_LAMP_MOST Then PlayerAdd "lamp_extra", 1
	If n = RES_JACKPOTS Then GameMessage "RESONANCE  " & ScoreString(WithX(RES_PTS(n))) : ResEnd
	If PlayerAdd("prog2", 1) = RES_CRYSTAL Then CrystalDone 2 Else JackpotSay 4
End Sub

Sub ResEnd                      'the held ball comes out
	ResOn = False
	ForkDrop
	ModeShow
End Sub

Function ResLevel               'how full the crystal is: its charge, or how far the mode has come
	If ResOn Then
		If ResLight Then ResLevel = 0.25 + 0.75 * ResCount / (RES_EACH * RES_JACKPOTS) Else ResLevel = 0.1
	ElseIf ResReady Then
		ResLevel = 0.15 + 0.85 * (0.5 + 0.5 * Cos(6.28319 * GameTime / 900))
	ElseIf ResCharged Then
		ResLevel = 1
	Else
		ResLevel = 0.1 + 0.9 * CLng(GetPlayerState("res_hits")) / ResNeed
	End If
End Function
Sub ResShow                     'twenty times a second while somebody plays
	If Not ModesOn Or ShowAt > 0 Or LodeOn Or PowerOff Or SpiresFlash > 0 Then Exit Sub
	If ModeFlash > 0 And ModeFlashCrystal = 2 Then Exit Sub
	SpireLevel "C", ResLevel
	StartShow
End Sub

' While the target can start the next crystal's mode, light climbs the center crystal from its foot to its tip, over and over, and the crystal that
' it would start swells every time the light gets there.
Const START_MS = 900             'one climb
Dim StartShown : StartShown = -1        'the crystal that swells, -1 = none
Sub StartShow
	Dim c, i, t, v, z
	c = -1 : If ModeCalls Then c = NextCrystal
	If StartShown >= 0 And StartShown <> c Then SpireLevel ModeSpires(StartShown), 1
	StartShown = c
	If c < 0 Then Exit Sub
	t = (GameTime Mod START_MS) / START_MS : z = Array(SpireC_B, SpireC_M, SpireC_T, SpireC_Spill)
	SpireLevel ModeSpires(c), 0.25 + 0.75 * (0.5 + 0.5 * Cos(6.28319 * (t - 0.75)))
	If PulseAt >= 0 Then Exit Sub
	For i = 0 To 3
		v = 1 - Abs(t - Array(0.15, 0.4, 0.65, 0.7)(i)) / 0.3 : If v < 0 Then v = 0
		z(i).State = 0.08 + 0.92 * v
	Next
End Sub

'*****************************************
'   Newton ball and the captive ball tube
'*****************************************
' NewtonBall is clamped at NewtonSpot, in front of the tube. When something hits it, the hit is passed
' on to CaptiveBall, the loose ball resting behind it inside the tube (CapTube_ parts). The loose ball
' runs up the tube to the purple target at the far end; CaptiveGlow flashes when it gets there.
' The tube is fixed. The steel guides on both sides (Ramp023 and HoistGuide) keep other balls out of it.
' The loose ball is moved by the script along the tube.
Const NewtonTransfer = 0.85    'share of the hit passed to the loose ball (0 to 1)
Const NewtonBounce = 0.25      'how much the hitting ball bounces back (0 = stops dead, 1 = full bounce)
Const CAP_REST = 50.5          'loose ball's place along the tube when it touches the Newton ball
Const CAP_END = 156            'and when it touches the target
Const CAP_AXIS = 27            'height of the ball's track

Dim NewtonBall, CaptiveBall, NewtonHitter, NewtonSpeed, NewtonNX, NewtonNY
Dim CapS, CapV, CapLast, CapUX, CapUY
NewtonSpeed = 0 : CapS = CAP_REST : CapV = 0 : CapLast = 0
CapUX = -Sin(17 * 3.14159265 / 180) : CapUY = -Cos(17 * 3.14159265 / 180)     'direction up the tube
CaptiveGlow.Color = RGB(150, 70, 255) : CaptiveGlow.State = 1

Sub NewtonInit
	Set NewtonBall = NewtonSpot.CreateBall
	NewtonSpot.Kick 0, 0
	NewtonBall.Mass = 1000
	NewtonTimer.Enabled = True
End Sub

Sub NewtonCollide(ball1, ball2, velocity)
	Dim other, dx, dy, d
	If Not IsObject(NewtonBall) Then Exit Sub
	If ball1.ID = NewtonBall.ID Then
		Set other = ball2
	ElseIf ball2.ID = NewtonBall.ID Then
		Set other = ball1
	Else
		Exit Sub
	End If
	If other.ID = CaptiveBall.ID Or Abs(velocity) < 1 Then Exit Sub
	dx = NewtonSpot.X - other.X : dy = NewtonSpot.Y - other.Y
	d = Sqr(dx * dx + dy * dy) : If d < 1 Then Exit Sub
	Set NewtonHitter = other
	NewtonNX = dx / d : NewtonNY = dy / d
	NewtonSpeed = Abs(velocity)
End Sub

Sub NewtonTimer_Timer
	Dim v, share, dt
	dt = (GameTime - CapLast) / 10 : CapLast = GameTime
	If dt > 3 Then dt = 3
	NewtonBall.X = NewtonSpot.X : NewtonBall.Y = NewtonSpot.Y : NewtonBall.Z = 25
	NewtonBall.VelX = 0 : NewtonBall.VelY = 0 : NewtonBall.VelZ = 0
	If NewtonSpeed > 0 Then
		'the hitting ball gives up most of its speed along the line of the hit
		v = NewtonHitter.VelX * NewtonNX + NewtonHitter.VelY * NewtonNY
		NewtonHitter.VelX = NewtonHitter.VelX - (v + NewtonBounce * NewtonSpeed) * NewtonNX
		NewtonHitter.VelY = NewtonHitter.VelY - (v + NewtonBounce * NewtonSpeed) * NewtonNY
		'the loose ball takes it, if it is resting against the fixed ball
		share = CapUX * NewtonNX + CapUY * NewtonNY
		If CapS < CAP_REST + 3 And share > 0 Then CapV = NewtonSpeed * share * NewtonTransfer : If CapV > 3 Then GemShot 6 : ModeShot 7
		NewtonSpeed = 0
	End If
	'loose ball: rolls along the tube, slowed by the table's slope (6 degrees)
	If CapV <> 0 Or CapS > CAP_REST Then
		CapV = CapV - 1.26 * 0.1045 * dt      '1.26 = gravity for a rolling ball, 5/7 of 1.763
		CapS = CapS + CapV * dt
		If CapS >= CAP_END And CapV > 0 Then
			CapS = CAP_END
			If CapV > 2 Then PlaySoundAt "target", CapTube_Face : Target012_Hit
			CapV = -0.35 * CapV
		ElseIf CapS <= CAP_REST Then
			CapS = CAP_REST
			CapV = -0.25 * CapV
			If CapV < 0.5 Then CapV = 0
		End If
	End If
	CaptiveBall.X = NewtonSpot.X + CapUX * CapS : CaptiveBall.Y = NewtonSpot.Y + CapUY * CapS : CaptiveBall.Z = CAP_AXIS
	CaptiveBall.VelX = 0 : CaptiveBall.VelY = 0 : CaptiveBall.VelZ = 0
End Sub

Sub Target012_Hit
	CaptiveGlow.BlinkInterval = 70
	CaptiveGlow.Duration 2, 1200, 1
End Sub

'*****************************************
'   Mine hoist (VUK that feeds the left wireform)
'*****************************************
' The ball goes into the mine under the shed: MineKicker is the hole there, and the steel hood behind it (MineHood) turns the ball down.
' It rolls below the playfield to the shaft in LIFT_ROLL_MS. LiftKicker is the foot of the shaft, below the headframe (Hoist_ parts). After
' LIFT_HOLD_MS its coil kicks the ball straight up; the curved steel scoop at the top (HoistScoop is its hidden collision shape)
' turns it onto the wireform, Ramp017. A ball that does not make it drops back in the shaft and is kicked again.
' In the real game: a standard vertical up-kicker under the playfield, open at its back for the ball, and a small motor for the wheel.
' art/props/scripts/mine_entry.py makes the parts of the entrance.
Const LIFT_ROLL_MS = 450     ' from the hole to the shaft
Const LIFT_HOLD_MS = 350     ' at the foot of the shaft
Const LIFT_DEPTH = -45       ' how low the ball is while it is below the playfield
Const LIFT_FORCE = 34        ' kick strength, straight up
Dim LiftState, LiftTime, LiftSpin, LiftTurn, LiftBall   ' LiftState: 0 empty, 1 holding, 2 a ball is on its way to the shaft. LiftBall: which ball it held last
Dim LiftHeld, MineBall, MineTime                         ' the ball in the shaft, the one on its way, and since when
LiftBall = -1 : LiftState = 0 : LiftSpin = 0 : LiftTurn = 0 : LiftTime = -10000
Set LiftHeld = Nothing : Set MineBall = Nothing

Sub MineKicker_Hit
	Set MineBall = ActiveBall
	MineTime = GameTime
	LiftBall = MineBall.ID
	If LiftState = 0 Then LiftState = 2
	PlaySoundAt "target", MineKicker
	MineKicker.TimerInterval = 10
	MineKicker.TimerEnabled = 1
	HitScore PTS_SHOT : GemShot 1 : ModeShot 1       'only here: a ball that drops back in the shaft is not a new shot
End Sub

Sub MineKicker_Timer
	Dim t : t = GameTime - MineTime
	If t < 110 Then
		MineBall.Z = 25 + (LIFT_DEPTH - 25) * (t / 110) ^ 2
		Exit Sub
	End If
	t = (t - 110) / (LIFT_ROLL_MS - 110) : If t > 1 Then t = 1
	MineBall.Z = LIFT_DEPTH
	MineBall.X = MineKicker.X + (LiftKicker.X - MineKicker.X) * t
	MineBall.Y = MineKicker.Y + (LiftKicker.Y - MineKicker.Y) * t
	If t < 1 Or LiftState = 1 Or GameTime - LiftTime < 900 Then Exit Sub       'another ball is in the shaft, or just left it
	MineKicker.TimerEnabled = 0
	MineKicker.Kick 0, 0
	MineBall.VelX = 0 : MineBall.VelY = 0 : MineBall.VelZ = 0
	MineBall.X = LiftKicker.X : MineBall.Y = LiftKicker.Y : MineBall.Z = 25    'LiftKicker takes it from here
	Set MineBall = Nothing
End Sub

Sub LiftKicker_Hit
	Set LiftHeld = ActiveBall
	LiftBall = LiftHeld.ID
	LiftState = 1
	LiftTime = GameTime
	LiftHeld.Z = LIFT_DEPTH                  ' out of sight, until the coil kicks it
	PlaySoundAt "target", LiftKicker
	LiftKicker.TimerInterval = 10
	LiftKicker.TimerEnabled = 1
End Sub

Sub LiftKicker_Timer
	If LiftState = 1 And GameTime - LiftTime >= LIFT_HOLD_MS And ShowAt = 0 Then       'it waits for the light show of a cart run
		LiftState = 0 : If Not MineBall Is Nothing Then LiftState = 2
		LiftSpin = 9 : ToyHit 108
		PlaySound SoundFX("left_slingshot",DOFContactors), 0, 1, AudioPan(LiftKicker), 0.05, 0, 0, 1, AudioFade(LiftKicker)
		PlayClip 8, "SFX_Chain", 1, ChainVolume, AudioPan(LiftKicker)
		LiftHeld.Z = 25
		LiftKicker.Kick 0, LIFT_FORCE, 1.5707
		Set LiftHeld = Nothing
		LiftKicker.Enabled = 0                ' otherwise the hole grabs the ball again as it leaves
		LiftTime = GameTime
	ElseIf LiftState <> 1 And GameTime - LiftTime > 250 Then
		LiftKicker.Enabled = 1
	End If
	LiftSpin = LiftSpin * 0.99               ' the wheel coasts to a stop
	If LiftSpin < 0.15 Then
		LiftSpin = 0
		If LiftState <> 1 And GameTime - LiftTime > 300 Then LiftKicker.TimerEnabled = 0
	End If
	LiftTurn = LiftTurn + LiftSpin : If LiftTurn >= 360 Then LiftTurn = LiftTurn - 360
	HoistWheel_Iron.RotX = LiftTurn
	HoistWheel_Enamel.RotX = LiftTurn
	HoistWheel_Grips.RotX = LiftTurn
End Sub

'*****************************************
'   Boarded-up mine shaft in the back wall
'*****************************************
' Cave_ parts are the rock wall, planks and sign; CaveBlock is its hidden collision wall, behind every ball path.
' CaveShaft_Crystal is the crystal deep in the shaft. It breathes slowly, and CaveGlow lights the floor in front.
Const SHAFT_DIM = 0.35       'crystal glow at its lowest (0 to 1)
Const SHAFT_BRIGHT = 1.0     'and at its highest
Const SHAFT_SECONDS = 5      'length of one breath
CaveGlow.Color = RGB(150, 70, 255) : CaveGlow.State = 1

Sub CaveGlow_Timer
	If AttractTimer.Enabled Or PowerOff Or LodeOn Then Exit Sub      'the light show has it, or the mine is dark after a drain, or the finale has it
	CaveShaft_Crystal.BlendDisableLighting = SHAFT_DIM + (SHAFT_BRIGHT - SHAFT_DIM) * (0.5 + 0.5 * Sin(GameTime * 0.0062832 / SHAFT_SECONDS))
End Sub
'*****************************************
'   Spotlights and shot inserts
'*****************************************
' Spot1 to Spot6 are the mine lamps. ScoopLED is the light inside the center crystal's lane, under its foot (it was a scoop once), MagnetLED over the magnet.
' Each lamp is a Light. The surfaces it lights are Spotn_ parts that follow it, so turning the Light
' off, fading it or blinking it does the same to everything it shines on.
'   Spot1 tube and hoist | Spot2 ore cart | Spot3 magnet targets | Spot4 D-I-G targets
'   Spot5 center crystal | Spot6 boarded-up shaft | Spot7 upper flipper | Spot8, Spot9 lower flippers, on the apron
' Shot lights are clear inserts with an RGB light below. During a game ArrowsShow sets them all; see "The arrows".
' Between games they are teal (main shots) and violet (secondary shots).
' GIWarm and GIViolet are the general illumination, with gi1 to gi4: GIState 0 is off, GIState 1 is full. The lantern sets it all the time.
' What colors mean: red is always bad (outlanes, TOO DARK), white is about your ball (Shoot Again) and the shots towards a crystal,
' orange gold is the lantern, green is what brings gems (D-I-G), teal, purple and cobalt are the gems and their carts,
' and blue turning pink is the crystals (their arrows, the status by the slings, the playfield multiplier).
' Lit means: shoot here. What is hit goes dark. An arrow with more than one thing to say takes turns between their colors.
' Lantern: LampGlass, LampFlame, LampDark (TOO DARK); LampSpinL, LampSpinR, the flames under the spinners, flash as they turn.
'   Main:      ShotLeftOrbit, ShotHoist, ShotLeftRamp, ShotUpperLoop,
'              ShotScoop, ShotRightOrbit, ShotRightLane, ScoopLED
'   Secondary: ShotCaptive, ShotWheelL, ShotWheelR (gem inserts), MagnetLED. ShotKicker has no insert: a hidden light that keeps its place
' Playfield multiplier: Bonus2X-4X, clear RGB inserts on the plank, a crystal printed behind each.
'   Each finished crystal lights the next one; the next one flashes while a crystal mode runs.
' Gems: GemLeftOrbit, GemHoist, GemLeftRamp, GemUpperLoop, GemRightOrbit, GemRightLane, behind the large arrows. Gems also wait at the
'   captive ball and at the two wheels of the ore cart: there the clear gem inserts ShotCaptive, ShotWheelL, ShotWheelR show them.
' Their colors are in GemColors; GemPaint gives a gem one of them. The carts: CartTeal1-6, CartPurple1-6, CartCobalt1-6, bottom row first.
' Miner: MinerDot1 to MinerDot3, clear RGB inserts behind the captive ball's gem insert; the third one is the closest to it. MinerPaint sets their color.
' The vein: Vein1 to Vein12, the crack from the headframe to the Mana Well. No insert to see: it lights up through the print (see "The vein").
' Others: DigD DigI DigG, LaneLeftOut LaneRightOut (the outlane saves: small clear diamonds), ShootAgain.
Const SPOTS_AT_START = 1     '0 = off, 1 = on
Dim SpotLights, ShotLights, GemLights, ManaLights, DigLights, BonusLights, LaneLights, MinerLights, CartLights, VeinLights
SpotLights = Array(Spot1, Spot2, Spot3, Spot4, Spot5, Spot6, Spot7, Spot8, Spot9)
ShotLights = Array(ShotLeftOrbit, ShotHoist, ShotLeftRamp, ShotUpperLoop, ShotScoop, ShotRightOrbit, ShotRightLane, ScoopLED, _
	ShotCaptive, ShotKicker, ShotWheelL, ShotWheelR, MagnetLED)
CartLights = Array(CartTeal1, CartTeal2, CartTeal3, CartTeal4, CartTeal5, CartTeal6, CartPurple1, CartPurple2, CartPurple3, _
	CartPurple4, CartPurple5, CartPurple6, CartCobalt1, CartCobalt2, CartCobalt3, CartCobalt4, CartCobalt5, CartCobalt6)
DigLights = Array(DigD, DigI, DigG)
BonusLights = Array(Bonus2X, Bonus3X, Bonus4X)
MinerLights = Array(MinerDot1, MinerDot2, MinerDot3)
VeinLights = Array(Vein1, Vein2, Vein3, Vein4, Vein5, Vein6, Vein7, Vein8, Vein9, Vein10, Vein11, Vein12)
Const VEIN_VIOLET = 16733590      'RGB(150, 85, 255)
LaneLights = Array(LaneLeftOut, LaneRightOut)
ManaLights = Array(ManaBolt1, ManaBolt2, ManaBolt3, ManaBolt4)
GemLights = Array(GemLeftOrbit, GemHoist, GemLeftRamp, GemUpperLoop, GemRightOrbit, GemRightLane)
Dim GemBlink : For Each GemBlink In GemLights : GemBlink.BlinkInterval = 70 : Next
Dim GemColors, GemPainted(5)
GemColors = Array(RGB(0, 140, 150), RGB(140, 30, 255), RGB(10, 40, 255))         'teal, purple, cobalt: the gems and their carts. Deep, or they wash out to mint and sky blue when lit
Dim MinerColors : MinerColors = Array(RGB(255, 235, 20), RGB(40, 255, 60))        'yellow and green: the miner's multiball
GemsMixed
SetLights SpotLights, SPOTS_AT_START
GIState 1
SpireLevel "L", 1 : SpireLevel "C", 1 : SpireLevel "R", 1
Spot4.TimerInterval = 15 : Spot4.TimerEnabled = True

Sub ArrowColor(n, c)
	Eval(n).Color = c : Eval(n).ColorFull = c : Eval(n & "_Lit").Color = c
End Sub

Sub GIState(s)
	Dim l
	GIWarm.State = s : GIViolet.State = s
	For Each l In GI : l.State = s : Next
End Sub

' The three big spires: "L" = left (teal), "C" = center (cobalt), "R" = right (purple).
' SpireColor "C", bottom, middle, tip   tints its three bands; their lightmaps are painted blue to pink already (art/spires/gradient.py),
' so white shows them as they are. SpireSpill "C", color   colors the light it throws around. SpireLevel "C", 0 to 1   fills it with light
' from the bottom up.
Sub SpireColor(n, b, m, t)
	Dim z, c, i : z = Array("B", "M", "T") : c = Array(b, m, t)
	For i = 0 To 2 : Eval("Spire" & n & "_" & z(i)).Color = c(i) : Eval("Spire" & n & "_" & z(i) & "_Lit").Color = c(i) : Next
End Sub
Sub SpireSpill(n, c)
	Eval("Spire" & n & "_Spill").Color = c
	Select Case n
		Case "L" : SpireL_Spill_Fixed.Color = c : SpireL_Spill_Floor.Color = c : SpireL_Spill_Tube.Color = c
		Case "C" : SpireC_Spill_Fixed.Color = c : SpireC_Spill_Floor.Color = c
		Case "R" : SpireR_Spill_Fixed.Color = c : SpireR_Spill_Floor.Color = c
	End Select
End Sub

Sub SpireLevel(n, v)
	Dim z, i, q : z = Array("B", "M", "T")
	If n = "C" Then
		PulseLevel = v : If PulseAt >= 0 Then Exit Sub         'a pulse is running up through it: it gets there when that is over
	End If
	For i = 0 To 2
		q = v * 3 - i : If q < 0 Then q = 0
		If q > 1 Then q = 1
		Eval("Spire" & n & "_" & z(i)).State = q
	Next
	Eval("Spire" & n & "_Spill").State = v
End Sub

' The small crystals around the table, each a part that glows by itself.
' CrystalLevel p, 0 to 1   sets how bright one is, for example: CrystalLevel Hoist_Crystal, 1
' CrystalsRest puts these and the spires back to how they look during play.
Const CRYSTAL_DARK = 0.04
Const CRYSTAL_BRIGHT = 1.4
Dim Crystals, CrystalRest(11), CrystalN
Crystals = Array(CaveShaft_Crystal, Cave_Crystal, OreTub_CrystalL, OreTub_CrystalR, Hoist_Crystal, MagMill_Crystal, _
	SlingRubbleL_Crystal, SlingRubble_Crystal, Trestle_Crystal, TrestleLow_Crystal, Apron_Crystal, RushCart_Crystal)
For CrystalN = 0 To 11 : CrystalRest(CrystalN) = Crystals(CrystalN).BlendDisableLighting : Next

Sub CrystalLevel(p, v)
	p.BlendDisableLighting = CRYSTAL_DARK + (CRYSTAL_BRIGHT - CRYSTAL_DARK) * v
End Sub

Sub CrystalsRest
	Dim i
	For i = 0 To 11 : Crystals(i).BlendDisableLighting = CrystalRest(i) : Next
	OreShow
	SpireLevel "L", 1 : SpireLevel "C", 1 : SpireLevel "R", 1
	CaveGlow.State = 1 : RushGlow.State = 0
End Sub

Const TEAL = &HEBE13C            'the main shots
Const COBALT = &HFF6E28
Const VIOLET = &HFF55AA
Const AMBER = &H148CFF           'the lantern: an orange gold
Const GREEN = &H3CFF28           'what brings gems: D-I-G (never a gem insert); the switchback
Const CYAN = &HFFF05A             'the skill shots, and nothing else: icy, so it is no teal gem
Const WHITE = &HFFFFFF           'shots towards the next mode, and the ball: Shoot Again
Const BLUE = &HFF6E28            'a crystal: blue at its foot
Const PINK = &HC846FF            'and pink at its tip
Dim ColorN
For Each ColorN In Array("DigD", "DigI", "DigG") : ArrowColor ColorN, GREEN : Next
For Each ColorN In Array("Bonus2X", "Bonus3X", "Bonus4X") : ArrowColor ColorN, PINK : Next
ArrowColor "ShootAgain", WHITE
CartsPaint
For Each ColorN In Array("L", "C", "R") : SpireColor ColorN, RGB(255, 255, 255), RGB(255, 255, 255), RGB(255, 255, 255) : SpireSpill ColorN, RGB(95, 70, 255) : Next
Sub GemPaint(i, color)          'color: a place in GemColors
	GemPainted(i) = color
	ArrowColor GemLights(i).Name, GemColors(color)
End Sub

Sub CartsPaint                  'the cart inserts are clear RGB: every cart in its own color. Light shows paint them for a while
	Dim i
	For i = 0 To 17 : ArrowColor CartLights(i).Name, GemColors(i \ 6) : Next
End Sub

Sub GemsMixed                   'all three colors, for the light show
	Dim i
	For i = 0 To 5 : GemPaint i, i Mod 3 : Next
End Sub

Sub SetLights(group, s)
	Dim l
	For Each l In group : l.State = s : Next
End Sub

' All inserts dark. Every game starts like this; from there the rules light what they need. GI, spires and mine lamps stay on.
Sub ClearInserts
	SetLights ShotLights, 0 : SetLights CartLights, 0 : SetLights DigLights, 0 : SetLights BonusLights, 0
	SetLights LaneLights, 0 : SetLights ManaLights, 0 : SetLights GemLights, 0 : SetLights MinerLights, 0 : ShootAgain.State = 0
	VeinStop
	ManaMask = 0
	LampDark.State = 0 : LampSpinL.State = 0 : LampSpinR.State = 0
	ArrowsForget
End Sub

'*****************************************
'   Attract mode: the light show
'*****************************************
' Runs while nobody plays. The scenes take turns, and each one fades in and out:
'   0 rings spread from the core | 1 a band sweeps up and down the table | 2 a beam turns around the core
'   3 the crystals fill up one after the other, and then everything flashes | 4 twinkles
' The inserts, the three spires and the small crystals all take part. In scene 3 the light runs down each spire.
' A light's State can be anything from 0 to 1 here: that is how bright it is.
Const ATTRACT_SCENE = 8         'seconds per scene
Const ATTRACT_FADE = 0.5
Dim AttractLights(), AttractFar(), AttractHigh(), AttractAngle(), AttractCrystal(), AttractTwinkle()
Dim AttractCount, AttractSpires, AttractTotal       'in the lists: first the inserts, then the spires' zones, then the small crystals
Const SPIRE_DARK = 0.2          'the spires never go out completely
AttractTotal = 0
AttractAdd Array(ShotLeftOrbit, ShotHoist, ShotLeftRamp, ShotUpperLoop, ShotScoop, ShotRightOrbit, ShotRightLane, ScoopLED), 0
AttractAdd Array(ShotCaptive, ShotWheelL, ShotWheelR, MagnetLED), 1 : AttractAdd MinerLights, 1
AttractAdd ManaLights, 1 : AttractAdd CartLights, 3 : AttractAdd VeinLights, 3
AttractAdd GemLights, 3 : AttractAdd DigLights, 3 : AttractAdd BonusLights, 3 : AttractAdd LaneLights, 3 : AttractAdd Array(ShootAgain, LampDark, LampSpinL, LampSpinR, PlungeLamp), 3
AttractCount = AttractTotal
AttractSpire "L", 142, 557, 0 : AttractSpire "C", 376, 262, 2 : AttractSpire "R", 773, 296, 1
AttractSpires = AttractTotal
AttractPlace CaveShaft_Crystal, 598, 53, 0 : AttractPlace Cave_Crystal, 679, 99, 2 : AttractPlace OreTub_CrystalL, 655, 498, 0 : AttractPlace OreTub_CrystalR, 721, 521, 1
AttractPlace Hoist_Crystal, 224, 708, 1 : AttractPlace MagMill_Crystal, 748, 1007, 0
AttractPlace SlingRubbleL_Crystal, 222, 1569, 2 : AttractPlace SlingRubble_Crystal, 671, 1572, 0 : AttractPlace Trestle_Crystal, 145, 300, 1
AttractPlace TrestleLow_Crystal, 131, 1468, 0 : AttractPlace RushCart_Crystal, 83, 22, 1 : AttractPlace Apron_Crystal, 780, 1880, 2

Sub AttractSpire(n, x, y, crystal)          'the higher zones count as farther up the table, so the light climbs the spire
	AttractPlace Eval("Spire" & n & "_B"), x, y, crystal
	AttractPlace Eval("Spire" & n & "_M"), x, y - 80, crystal
	AttractPlace Eval("Spire" & n & "_T"), x, y - 160, crystal
End Sub

Sub AttractAdd(group, crystal)              'crystal: 0 left, 1 right, 2 center, 3 none
	Dim l
	For Each l In group : AttractPlace l, l.X, l.Y, crystal : Next
End Sub

Sub AttractPlace(l, x, y, crystal)
	Dim n, dx, dy
	n = AttractTotal : AttractTotal = n + 1
	ReDim Preserve AttractLights(n), AttractFar(n), AttractHigh(n), AttractAngle(n), AttractCrystal(n), AttractTwinkle(n)
	Set AttractLights(n) = l
	dx = x - 437 : dy = y - 1325                                    'from the middle of the lower third
	AttractFar(n) = Sqr(dx * dx + dy * dy) / 1000
	AttractHigh(n) = (1950 - y) / 1600                            '0 at the flippers, 1 at the far shots
	If Abs(dx) < 1 Then AttractAngle(n) = Sgn(dy) * 1.5708 Else AttractAngle(n) = Atn(dy / dx)
	If dx < 0 Then AttractAngle(n) = AttractAngle(n) + 3.14159
	AttractTwinkle(n) = 0 : AttractCrystal(n) = crystal
End Sub

Sub AttractTimer_Timer
	Dim t, scene, i, b, level, q
	t = GameTime / 1000 : scene = Int(t / ATTRACT_SCENE) Mod 5 : t = t - Int(t / ATTRACT_SCENE) * ATTRACT_SCENE
	level = 1
	If t < ATTRACT_FADE Then level = t / ATTRACT_FADE
	If t > ATTRACT_SCENE - ATTRACT_FADE Then level = (ATTRACT_SCENE - t) / ATTRACT_FADE
	For i = 0 To AttractTotal - 1
		Select Case scene
			Case 0 : b = (0.5 + 0.5 * Cos(6.28319 * (t * 0.75 - AttractFar(i) * 1.6))) ^ 3
			Case 1 : q = t / 2 - Int(t / 2) : q = 1.3 * (1 - Abs(2 * q - 1)) - 0.15        'up and down in 2 seconds
				b = 1 - Abs(q - AttractHigh(i)) * 4
			Case 2 : b = (0.5 + 0.5 * Cos(2 * (AttractAngle(i) - t * 2))) ^ 2
				If AttractCrystal(i) = 4 Then b = 1
			Case 3 : b = AttractFill(i, t)
			Case 4 : If Rnd < 0.02 Then AttractTwinkle(i) = 1 Else AttractTwinkle(i) = AttractTwinkle(i) * 0.93
				b = AttractTwinkle(i)
		End Select
		If b < 0.02 Then b = 0
		If b > 1 Then b = 1
		b = b * level
		If i < AttractCount Then
			AttractLights(i).State = b
		ElseIf i < AttractSpires Then
			AttractLights(i).State = SPIRE_DARK + (1 - SPIRE_DARK) * b
		Else
			CrystalLevel AttractLights(i), b
			If i = AttractSpires Then CaveGlow.State = b          'the first one is the crystal in the shaft, the last one is in the cart
			If i = AttractTotal - 1 Then RushGlow.State = b
		End If
	Next
	SpireL_Spill.State = SpireL_M.State : SpireC_Spill.State = SpireC_M.State : SpireR_Spill.State = SpireR_M.State
End Sub

' Scene 3: each crystal gets 1.7 seconds, from the far shots down to the core, and stays lit; then everything flashes.
Function AttractFill(i, t)
	AttractFill = 0
	If t > 5.1 Then
		If AttractCrystal(i) = 4 Or t > 5.5 Then AttractFill = 0.5 + 0.5 * Cos((t - 5.5) * 12.566)
	ElseIf AttractCrystal(i) < 3 Then
		AttractFill = (t - AttractCrystal(i) * 1.7) * 2.5 - (1.5 - AttractFar(i)) * 1.8 + 0.5
	End If
End Function

' The light on each drop target goes down and comes up with it.
Sub Spot4_Timer
	FollowDrop Target007, Spot4_DropD : FollowDrop Target006, Spot4_DropI : FollowDrop Target005, Spot4_DropG
End Sub

Sub FollowDrop(t, p)
	If t.IsDropped Then
		If p.Z > -56 Then p.Z = p.Z - 8
	ElseIf p.Z < 0 Then
		p.Z = p.Z + 8
	End If
End Sub


'*****************************************
'   Kicking target (arc-discharge striker)
'*****************************************
' KickTarget is an invisible wall whose front edge is a slingshot: that is what kicks the ball.
' Kick power = KickTarget's "Slingshot Force" in the editor (the regular slingshots are 40).
' A hit slower than its "Slingshot Threshold" just bounces off, like a switch that didn't close.
' Its aim comes from the angle of KickTarget's front edge: it now faces 6 degrees toward the right flipper.
' The striker plate (StrikerF_ parts) jumps out 12 units on a kick; arcs StrikerArc1-3 crackle
' between the coil and the horns, with StrikerGlow, and spark now and then on their own.
Const StrikerIdleSpark = 0.02    'chance per 60 ms of a small idle spark (0 = never)
Dim KTFace, KTStep
KTFace = Array(StrikerF_Face, StrikerF_Rivet, StrikerF_Iron, Spot5_Kick)
KTStep = 99

Sub KickTarget_Slingshot
	HitScore PTS_SLING : ToyHit 105
	PlaySound SoundFX("right_slingshot",DOFContactors), 0, 1, AudioPan(StrikerF_Iron), 0.05, 0, 0, 1, AudioFade(StrikerF_Iron)
	PlaySoundAt "target", StrikerF_Iron
	Zap StrikerF_Iron
	CalloutOnce "VO_Coils", 3200, 450
	KickSave
	OutlaneStep
	If LodeOn Then ModeShot 8
	KTSetFace 12
	KTStep = 0
	KickTarget.TimerEnabled = 1
End Sub

Sub KickTarget_Timer
	KTStep = KTStep + 1
	If KTStep = 2 Then KTSetFace 0
	If KTStep <= 8 Then
		KTArc (KTStep Mod 3) + 1
		StrikerGlow.State = 1
	ElseIf Rnd < StrikerIdleSpark Then
		KTArc Int(Rnd * 2) + 1
	Else
		KTArc 0
		If Not LodeOn Then StrikerGlow.State = 0       'the finale lights it as a shot
	End If
End Sub

Sub KTSetFace(d)
	Dim p
	For Each p In KTFace : p.TransY = d : Next
End Sub

Sub KTArc(n)
	StrikerArc1.Visible = (n = 1) : StrikerArc2.Visible = (n = 2) : StrikerArc3.Visible = (n = 3)
End Sub

'*****************************************
'   Magnet machine (four hazard targets + playfield magnet)
'*****************************************
' Four targets on one arc: AnvilTarget1, AnvilTarget2, Target001, Target002 (top to bottom).
' Mana Well: each target lights its own bolt, ManaBolt1 to ManaBolt4 (ManaMask). The swirl (ManaWell) gets brighter with every bolt, as
' the lantern dims and with every crystal that is activated: that is where all the light goes. It flashes with the magnet. The fourth
' bolt sets off the big throw: stronger, longer and with the mine lamps flashing. Then the meter empties. It also wakes the well for the
' finale, once that is ready (see "The Mother Lode").
' Hitting any of them pulses the magnet on and off at random. While on it pulls the ball in;
' when it lets go as the ball crosses the middle, the ball is thrown. It always ends switched off.
Const MagnetStrength = 30.0         'pull; higher = more violent throws
Const MagnetRange = 130            'how far it reaches (ball = 50 across)
Const MagnetPulses = 5             'on/off pulses per hit, plus 0 to 2 extra at random

Const BigStrength = 52.0            'the same three for the big throw
Const BigRange = 170
Const BigPulses = 10

Dim MagnetOn, MagnetNext, MagnetLeft, MagnetReady, MagnetPull, MagnetReach, MagnetWatch
MagnetWatch = 0

' A ball the magnet lets go of never heads straight for the gap between the flippers: if it would cross the flippers' line between
' DRAIN_LEFT and DRAIN_RIGHT, it is turned at the same speed onto the right flipper, along a line that stays clear of the right
' slingshot (which would kick it across). This watches near the well and down the right half to the slingshots, where the rubbers
' below the well can knock a ball back towards the middle, while the magnet pulses and MAGNET_WATCH_MS after.
Const DRAIN_Y = 1850            'about where the flipper tips are at rest
Const DRAIN_LEFT = 355          'the gap between them, a ball's width wider on each side
Const DRAIN_RIGHT = 520
Const AIM_X = 520               'on the right flipper, left of the slingshot's corner
Const AIM_Y = 1760
Const STEER_LOW = 1460          'below this the slingshots are in the way: no more steering
Const MAGNET_WATCH_MS = 400
Sub MagnetSteer(b)
	Dim dx, dy, x, s, d
	If b.Z > 50 Or b.VelY < 1 Then Exit Sub
	dx = b.X - AnvilMagnet.X : dy = b.Y - AnvilMagnet.Y
	If ManaBig Then d = BigRange Else d = MagnetRange
	If dx * dx + dy * dy > (1.6 * d) ^ 2 And Not (b.X > AIM_X And b.Y > AnvilMagnet.Y And b.Y < STEER_LOW) Then Exit Sub
	If b.Y >= STEER_LOW Then Exit Sub
	x = b.X + b.VelX * (DRAIN_Y - b.Y) / b.VelY
	If x <= DRAIN_LEFT Or x >= DRAIN_RIGHT Then Exit Sub
	s = Sqr(b.VelX ^ 2 + b.VelY ^ 2) : dx = AIM_X - b.X : dy = AIM_Y - b.Y : d = Sqr(dx * dx + dy * dy)
	b.VelX = s * dx / d : b.VelY = s * dy / d
End Sub
Dim ManaBig, ManaN, ManaLamp(5), ManaMask       'ManaMask: the bolts that are lit
ManaBig = False : ManaMask = 0
MagnetOn = False : MagnetNext = 0 : MagnetLeft = 0 : MagnetReady = 0
Randomize
MagnetGlow.Color = RGB(150, 70, 255) : MagnetGlow.State = 0
ManaBolt1.State = 0 : ManaBolt2.State = 0 : ManaBolt3.State = 0 : ManaBolt4.State = 0
ManaWell.State = ManaIdle

' Swirl brightness between throws.
Function ManaIdle
	ManaIdle = 0.2 + 0.1 * ManaCount
	If Not GlfLoaded Then Exit Function
	If Not glf_gameStarted Or IsNull(glf_currentPlayer) Then Exit Function
	ManaIdle = 0.1 + 0.1 * ManaCount + 0.35 * (1 - LampLevel) + 0.12 * CrystalsDone
	If ManaIdle > 1 Then ManaIdle = 1
End Function
Function ManaCount : ManaCount = Bits(ManaMask) : End Function

Sub AnvilTarget1_Hit : ManaHit 0 : End Sub
Sub AnvilTarget2_Hit : ManaHit 1 : End Sub
Sub Target001_Hit : ManaHit 2 : End Sub
Sub Target002_Hit : ManaHit 3 : End Sub
Sub ManaHit(n)
	PlaySoundAt "target", AnvilMagnet : Zap AnvilMagnet
	If Not LodeOn Then ManaMask = ManaMask Or CLng(2 ^ n) : ManaLights(n).State = 1 : CalloutOnce "VO_Whirlpool", 3200, 500
	ModeShot 11
	MagnetFire
End Sub

Sub MagnetFire
	HitScore PTS_TARGET
	If glf_gameTilted Or PowerOff Then Exit Sub
	If Not AnvilMagnetTimer.Enabled Then ManaWell.State = ManaIdle
	If ManaBig Then Exit Sub
	If ManaCount = 4 Then
		ManaBig = True                          'the fourth bolt never waits
		OutlaneWell
		If WellReady And LodeMayStart And Not WellAwake And ModeFlash = 0 Then WellWake       'not by the shot that has just finished a crystal
		For ManaN = 0 To 5 : ManaLamp(ManaN) = SpotLights(ManaN).State : Next
		If SpotFlick >= 0 And SpotFlick < 6 Then ManaLamp(SpotFlick) = SpotBase      'not caught in a flicker
		MagnetLeft = BigPulses + Int(Rnd * 3)
		MagnetReady = GameTime + 4000
	Else
		If GameTime < MagnetReady Then Exit Sub   'already throwing, or just finished
		MagnetLeft = MagnetPulses + Int(Rnd * 3)
		MagnetReady = GameTime + 2500
	End If
	MagnetOn = False : MagnetWatch = 0
	MagnetNext = GameTime
	AnvilMagnetTimer.Enabled = True
End Sub

' Big throw: bolts and mine lamps flash with every pulse, then everything goes back as it was.
Sub ManaShow(s)
	ManaBolt1.State = s : ManaBolt2.State = s : ManaBolt3.State = s : ManaBolt4.State = s
	For ManaN = 0 To 5 : SpotLights(ManaN).State = ManaLamp(ManaN) * (0.15 + 0.85 * s) : Next
End Sub

Sub ManaEnd
	ManaShow 0 : ManaBig = False : ManaMask = 0
	If WellAwake And WellUntil > GameTime + WAKE_MS Then WellUntil = GameTime + WAKE_MS
	For ManaN = 0 To 5 : SpotLights(ManaN).State = ManaLamp(ManaN) : Next
End Sub

Sub AnvilMagnetTimer_Timer
	Dim b, dx, dy, dist, ratio, force
	If GameTime >= MagnetNext Then
		If MagnetOn Then
			MagnetOn = False
			MagnetNext = GameTime + 40 + Int(Rnd * 80)
		ElseIf MagnetLeft > 0 Then
			MagnetOn = True
			MagnetLeft = MagnetLeft - 1
			MagnetNext = GameTime + 60 + Int(Rnd * 120)
		Else
			If MagnetWatch = 0 Then MagnetWatch = GameTime + MAGNET_WATCH_MS : If ManaBig Then ManaEnd
			ManaWell.State = ManaIdle
			For Each b In GetBalls : MagnetSteer b : Next
			If GameTime >= MagnetWatch Then MagnetWatch = 0 : AnvilMagnetTimer.Enabled = False
			Exit Sub
		End If
	End If
	MagnetGlow.State = Abs(MagnetOn)
	If MagnetOn Then ManaWell.State = 1 Else ManaWell.State = 0.1
	If ManaBig Then ManaShow Abs(MagnetOn)
	If Not MagnetOn Then
		For Each b In GetBalls : MagnetSteer b : Next      'let go: not straight down the middle
		Exit Sub
	End If
	If ManaBig Then
		MagnetPull = BigStrength : MagnetReach = BigRange
	Else
		MagnetPull = MagnetStrength : MagnetReach = MagnetRange
	End If
	For Each b In GetBalls
		dx = b.X - AnvilMagnet.X : dy = b.Y - AnvilMagnet.Y
		dist = Sqr(dx * dx + dy * dy)
		If dist < MagnetReach And dist > 1 And b.Z < 50 Then
			ratio = dist / (1.5 * MagnetReach)     'same pull curve as VPX's standard cvpmMagnet
			force = MagnetPull * Exp(-0.2 / ratio) / (ratio * ratio * 56) * 1.5
			b.VelX = (b.VelX - dx * force / dist) * 0.985
			b.VelY = (b.VelY - dy * force / dist) * 0.985
		End If
	Next
End Sub

'*****************************************
'   Effects and cave ambience
'*****************************************
' The clips (SFX_, VO_ and Amb_ sounds) are made from sounds/raw by "vc.py sounds". They play on the backglass speakers,
' the machine's own sounds on the playfield speakers. Volumes go from 0 (off) to 1.
' Three layers, loudest to quietest: effects for something the player did, music (MusicLevel), cave ambience.
' These set a whole layer; the volumes below set the balance inside it.
Const EffectsLevel = 1
Const AmbienceLevel = 0.4

Const ZapVolume = 0.5          'electricity: the four mana targets and the striker
Const PickaxeVolume = 0.6      'DIG targets
Const RockslideVolume = 0.7    'center orbit
Const GemVolume = 0.3          'a gem is collected
Const GemSetVolume = 0.5       'instead of that, when it fills a cart
Const ModeStartVolume = 0.8    'a crystal mode starts
Const ModeShotVolume = 0.4     'a shot of a crystal mode
Const CrystalVolume = 0.5       'a hit on the target of the center crystal, with the pulse of light in it
Const JackpotVolume = 0.4      'a jackpot of the miner's multiball
Const SwitchbackVolume = 0.5   'every shot of a switchback, unless a gem's sound is playing
Const SavedVolume = 0.6       'a ball is saved
Dim GemSoundEnd : GemSoundEnd = 0      'until when the sound of the last gem collected plays

Const SlamVolume = 1           'the ore cart dumps, a crystal is finished
Const ChainVolume = 0.5        'the hoist kicks the ball up
Const CreakVolume = 1          'the boards in the clear ramp swing

Const DripVolume = 0.1         'cave ambience
Const SlideVolume = 0.05
Const FarPickaxeVolume = 0.04

' Wait between ambience sounds, in milliseconds: shortest, longest
Dim DripWait, SlideWait, FarPickaxeWait
DripWait = Array(1200, 6000)
SlideWait = Array(60000, 180000)
FarPickaxeWait = Array(75000, 180000)

Dim SfxLast(13), SfxName, SfxCount      'SfxName and SfxCount: the latest clip and how many so far, for the ball tests
Dim ZapReady, DripNext, SlideNext, FarPickaxeNext, FarPickaxeLeft
SfxCount = 0 : ZapReady = 0 : FarPickaxeLeft = 0
DripNext = 2000 : SlideNext = 45000 : FarPickaxeNext = 45000

' Plays one of the clips name1 to name<n>, never the same one twice in a row. kind: a place in SfxLast, one per name.
Sub PlayClip(kind, name, n, ByVal volume, pan)
	Dim i
	If n < 0 Then
		i = -n                                    'this one and no other
	Else
		i = 1 + Int(Rnd * n)
		If i = SfxLast(kind) Then i = 1 + (i Mod n)
	End If
	SfxLast(kind) = i
	SfxName = name & i : SfxCount = SfxCount + 1
	If Left(name, 4) = "Amb_" Then volume = volume * AmbienceLevel Else volume = volume * EffectsLevel
	PlaySound SfxName, 0, volume, pan, 0.06, 0, 0, 1, 0
End Sub

Sub Zap(where)
	If GameTime < ZapReady Then Exit Sub      'a ball rattling between targets
	ZapReady = GameTime + 150
	PlayClip 0, "SFX_Zap", 9, ZapVolume, AudioPan(where)
End Sub

Sub Rockslide
	PlayClip 1, "SFX_Rockslide", 3, RockslideVolume, 0
End Sub

' DIG targets
Sub Target007_Hit : DigHit 0 : End Sub
Sub Target006_Hit : DigHit 1 : End Sub
Sub Target005_Hit : DigHit 2 : End Sub

Function WaitFrom(range) : WaitFrom = GameTime + range(0) + Int(Rnd * (range(1) - range(0))) : End Function

' Drips all the time; now and then a small rockslide, or somebody far off swinging a pickaxe two or three times.
Sub AmbienceTimer_Timer
	If GameTime >= DripNext Then
		PlayClip 3, "Amb_Drip", 9, DripVolume * (0.4 + 0.6 * Rnd), Rnd * 1.6 - 0.8
		DripNext = WaitFrom(DripWait)
	End If
	If GameTime >= SlideNext Then
		PlayClip 4, "Amb_Slide", 4, SlideVolume * (0.5 + 0.5 * Rnd), Rnd * 1.6 - 0.8
		SpotFlicker 600 + Int(Rnd * 600)          'the dirt shakes a mine lamp
		SlideNext = WaitFrom(SlideWait)
	End If
	If GameTime >= FarPickaxeNext Then
		If FarPickaxeLeft = 0 Then FarPickaxeLeft = 2 + Int(Rnd * 2)
		PlayClip 5, "Amb_Pickaxe", 4, FarPickaxeVolume * (0.8 + 0.2 * Rnd), 0.5
		FarPickaxeLeft = FarPickaxeLeft - 1
		If FarPickaxeLeft = 0 Then FarPickaxeNext = WaitFrom(FarPickaxeWait) Else FarPickaxeNext = GameTime + 1050 + Int(Rnd * 250)
	End If
End Sub

'*****************************************
'   Callouts
'*****************************************
' The VO_ clips. One of the four VO_Start at the start of a game; the others once per player and game: VO_Intro (what the game is
' about, one of INTRO_CLIPS) after INTRO_WAIT_MS of play and INTRO_HITS switch hits, and not at all if the player collects a gem
' first; VO_FirstGem at the first gem (one of FIRST_GEM_CLIPS), VO_Gems at the fourth (GEMS_SAID), VO_Coils at the first hit on the
' striker, VO_Whirlpool at the first on the Mana Well, VO_Spinners when the lantern is empty for the first time. When the lantern gets
' down to LAMP_CALLOUT: VO_LampJoke, the next time VO_Lantern, then VO_LanternAgain (LampLow). VO_Miner greets every player who joins,
' VO_ExtraBall goes with every extra ball, and a VO_Drain with every lost ball. VO_CrystalStart is for the first crystal mode, VO_MidMode
' belongs to all of them, VO_MinerBall to the miner's multiball, VO_Jackpot to that and to Resonance. VO_CartFull (one for each cart), VO_Brake, VO_RunShot
' and VO_GemRush to the cart run.
' VO_Story1 to 7 tell what is wrong with this mine, a piece at a time, each once per player and game:
'   1 the crystals light, at CRYSTAL_GEMS gems, and the three big spires flash as the miner wonders about them; it waits out a multiball, a cart run and a lantern that is out
'   2 the second white arrow towards the first crystal | 3 the first crystal is activated
'   4 the second white arrow towards the next one | 5 the next time the lantern gets low, or else as the second crystal starts
'   6 the second crystal is activated | 7 the third
' And the finale: VO_WellReady when the player could start it, VO_LastBall if they still have not on their last ball, VO_WellAwake when
' the center crystal's target is lit for it, VO_Lode, VO_LodeAll for the last phase, VO_Overload, and VO_MineClosed instead of a VO_Drain.
' Two never talk at the same time: the second one waits. The music goes down to CALLOUT_DUCK while somebody talks.
Const CalloutVolume = 0.9
Const CALLOUT_DUCK = 0.4         'what is left of the music during a callout: 0 to 1
Const CALLOUT_DOWN = 250         'how long the music takes to go down, and to come back up, in milliseconds
Const CALLOUT_UP = 800
Dim CalloutQueue, CalloutEnd, MusicDuck, MusicDuckTime
CalloutQueue = "" : CalloutEnd = 0 : MusicDuck = 1 : MusicDuckTime = 0

Sub Callout(name, clips, ms, wait)      'ms: how long the longest of its clips is; wait: let a sound effect go first
	CalloutQueue = CalloutQueue & name & "|" & clips & "|" & ms & "|" & (GameTime + wait) & ";"
End Sub

Sub CalloutDrop(name)                   'it has waited too long
	Dim c, rest
	For Each c In Split(CalloutQueue, ";") : If c <> "" And Left(c, Len(name) + 1) <> name & "|" Then rest = rest & c & ";"
	Next
	CalloutQueue = rest
End Sub

Sub CalloutOnce(name, ms, wait) : CalloutOnceOf name, 1, ms, wait : End Sub      'once per player and game
Sub CalloutOnceOf(name, clips, ms, wait)        'the same, one of several clips at random
	If Not GlfLoaded Then Exit Sub
	If Not BallLive Or LodeOn Then Exit Sub
	If CLng(GetPlayerState("said_" & name)) > 0 Then Exit Sub
	SetPlayerState "said_" & name, 1
	Callout name, clips, ms, wait
End Sub
Function CalloutsMs             'how long until everybody has said what they have to say
	Dim c, p, t : t = CalloutEnd
	For Each c In Split(CalloutQueue, ";")
		If c <> "" Then
			p = Split(c, "|") : t = t + 300
			If t < CLng(p(3)) Then t = CLng(p(3))
			t = t + CLng(p(2))
		End If
	Next
	CalloutsMs = t - GameTime : If CalloutsMs < 0 Then CalloutsMs = 0
End Function
Const INTRO_CLIPS = 1           'VO_Intro and VO_FirstGem clips to pick from: one more for every recording added to sounds/clips.toml
Const FIRST_GEM_CLIPS = 1
Const INTRO_WAIT_MS = 13000     'play, counted like the lantern burns: not at the plunger, not while the hoist or the spire holds the ball
Const INTRO_HITS = 2
Const GEMS_SAID = 4
Dim StoryMs : StoryMs = Array(0, 4600, 5500, 5100, 5100, 5400, 7500, 4800)         'how long each VO_Story clip is
Function StorySaid(k) : StorySaid = (CLng(GetPlayerState("said_story" & k)) > 0) : End Function
Sub StoryCallout(k, wait)       'the k-th piece of the story
	If Not GlfLoaded Or Not ModesOn Then Exit Sub
	If Not BallLive Then Exit Sub
	If StorySaid(k) Then Exit Sub
	SetPlayerState "said_story" & k, 1
	Callout "VO_Story", -k, StoryMs(k), wait
End Sub
Dim IntroPlay, IntroHits        'since the player's ball came up
IntroPlay = 0 : IntroHits = 0
Sub IntroTick(ms)               'with the lantern, while the ball is in play
	If CLng(GetPlayerState("said_VO_Intro")) > 0 Then Exit Sub
	IntroPlay = IntroPlay + ms
	If IntroPlay < INTRO_WAIT_MS Or IntroHits < INTRO_HITS Then Exit Sub
	SetPlayerState "said_VO_Intro", 1
	Callout "VO_Intro", INTRO_CLIPS, 2800, 0
End Sub

' One of the VO_Drain clips at the end of a ball. A player hears all of them before one comes back, so in a 3-ball game none does.
Const DRAIN_CLIPS = 4
Dim DrainLast : DrainLast = -1  'the last one, whoever lost that ball
Sub DrainCallout
	Dim i, said
	said = CLng(GetPlayerState("drains_said"))
	If Bits(said) >= DRAIN_CLIPS Then said = 0
	Do
		i = Int(Rnd * DRAIN_CLIPS)
	Loop While HasBit(said, i) Or (i = DrainLast And Bits(said) < DRAIN_CLIPS - 1)
	SetPlayerState "drains_said", said + CLng(2 ^ i) : DrainLast = i
	Callout "VO_Drain", -(i + 1), 2000, 0
End Sub

Sub CalloutTick
	Dim c, to_, s, kind
	If CalloutQueue <> "" And GameTime > CalloutEnd + 300 Then
		c = Split(Left(CalloutQueue, InStr(CalloutQueue, ";") - 1), "|")
		If GameTime >= CLng(c(3)) Then
			CalloutQueue = Mid(CalloutQueue, InStr(CalloutQueue, ";") + 1)
			If c(0) = "VO_Start" Then kind = 9 Else kind = 10
			PlayClip kind, c(0), CLng(c(1)), CalloutVolume, 0
			CalloutEnd = GameTime + CLng(c(2))
			If c(0) = "VO_Story" And c(1) = "-1" Then SpiresFlash = GameTime + SPIRES_WAIT_MS + SPIRES_FLASH_MS
		End If
	End If
	If GameTime < CalloutEnd Or ShowAt > 0 Then to_ = CALLOUT_DUCK Else to_ = 1
	s = GameTime - MusicDuckTime : MusicDuckTime = GameTime
	If MusicDuck = to_ Then Exit Sub
	If MusicDuck > to_ Then
		MusicDuck = MusicDuck - (1 - CALLOUT_DUCK) * s / CALLOUT_DOWN : If MusicDuck < to_ Then MusicDuck = to_
	Else
		MusicDuck = MusicDuck + (1 - CALLOUT_DUCK) * s / CALLOUT_UP : If MusicDuck > to_ Then MusicDuck = to_
	End If
	For Each c In Split(MusicNow) : PlaySound c, 0, MusicLevel * MusicDuck, 0, 0, 0, 1, 0, 0 : Next      'these are playing: this only changes their volume
End Sub

'*****************************************
'   Music
'*****************************************
' The Mus_ sounds are 8-bar clips from the Ableton set in music/. They start together and ring out over the next section.
' The music starts with the game and fades out when the game is over; in between games there is only the cave.
' Idle plays until the ball leaves the plunger lane, and then to the end of its phrase. Each time it picks the next of the shuffled MusicOpenings. After that a new section starts every 21.3 seconds: always the bed
' (drone and pulse), the picked guitar unless it rests under the main motif, a lead about half the time (every other lead is the main motif, but never right after an opening with the same riff),
' and now and then the groove (bass and drums). At the end of a ball the music fades out under the callout, and idle starts with the next ball. After a tilt, idle comes back on the next bar.
Const MusicLevel = 0.3          'the whole layer: 0 (off) to 1. Effects are louder, the cave is quieter
Const MUSIC_SECTION = 21333.333 '8 bars at 90 beats per minute, in milliseconds
Const MUSIC_BAR = 2666.667
Const MUSIC_IDLE_BARS = 4       'idle only makes way at the end of a phrase this long, so it always gets at least that much: 2, 4 or 8
Const MUSIC_FADE = 2000         'how long the old music takes to fade when idle and playing change; keep it under one bar
Const MUSIC_END_FADE = 1200     'and at the end of a ball
Dim MusicRest, MusicFadeMs      'MusicRest: no music from the end of a ball until the next one starts
MusicRest = False : MusicFadeMs = MUSIC_FADE
Dim MusicVariations, MusicLive, MusicMode, MusicStart, MusicNow, MusicOld, MusicFadeEnd, MusicCopy
Dim MusicLeadTurn, MusicMotifTurn, MusicLastLead, MusicGroove, MusicCount
MusicVariations = Array("Mus_Spaced", "Mus_Answer", "Mus_LowRiff", "Mus_LongCall")
' What can play while the ball waits. # is for clips that come in two copies. Mus_Idle has its own bed, and the same riff as Mus_Motif and Mus_Spaced.
Dim MusicOpenings, MusicDeck, MusicDeckNext, MusicBusy
MusicOpenings = Array("Mus_Idle#", "Mus_Bed# Mus_Picked#", "Mus_Bed# Mus_LowRiff", "Mus_Bed# Mus_Picked# Mus_LongCall", _
	"Mus_Bed# Mus_Picked# Mus_Answer", "Mus_Bed# Mus_Picked# Mus_Yangqin")
MusicDeck = MusicOpenings : MusicDeckNext = 99 : MusicBusy = ""
Randomize
MusicLive = False               'the ball is in play; OnBallWillEnd sets it back
MusicMode = "" : MusicNow = "" : MusicOld = "" : MusicStart = 0 : MusicFadeEnd = 0 : MusicCopy = 1
MusicLastLead = "" : MusicCount = 0
Dim MusicLastOpening : MusicLastOpening = ""

Sub MusicTimer_Timer
	Dim want, b, phrase
	If GameTime < 500 Then Exit Sub
	CrystalsCallDue
	CalloutTick
	If Not MusicLive And glf_gameStarted And Not glf_gameTilted Then
		For Each b In GetBalls
			If b.ID <> NewtonBall.ID And b.ID <> CaptiveBall.ID Then If b.Y < 1700 And (b.X < 800 Or b.Y < 300) Then MusicLive = True
		Next
	End If
	If MusicLive Then want = "playing" Else want = "idle"
	If Not glf_gameStarted Or MusicRest Then
		If MusicMode <> "" And MusicOld = "" Then      'a change that is still fading gets to finish first
			MusicOld = MusicNow : MusicNow = "" : MusicMode = ""
			If MusicRest Then MusicFadeMs = MUSIC_END_FADE Else MusicFadeMs = MUSIC_FADE
			MusicFadeEnd = GameTime + MusicFadeMs
		End If
	ElseIf MusicMode = "" Then
		MusicStart = GameTime : MusicSection want
	ElseIf GameTime >= MusicStart + MUSIC_SECTION Then
		MusicStart = MusicStart + MUSIC_SECTION : MusicSection want
	ElseIf want <> MusicMode Then
		If MusicMode = "idle" Then phrase = MUSIC_BAR * MUSIC_IDLE_BARS Else phrase = MUSIC_BAR
		b = Int((GameTime - MusicStart) / phrase) * phrase      'where the phrase that is playing began
		If GameTime - MusicStart - b < 25 And b > 0 Then
			MusicStart = MusicStart + b : MusicOld = MusicNow : MusicFadeMs = MUSIC_FADE : MusicFadeEnd = GameTime + MUSIC_FADE
			MusicSection want
		End If
	End If
	If MusicOld <> "" Then
		If GameTime >= MusicFadeEnd Then
			For Each b In Split(MusicOld) : StopSound b : Next
			MusicOld = ""
		Else
			For Each b In Split(MusicOld) : PlaySound b, 0, MusicLevel * MusicDuck * (MusicFadeEnd - GameTime) / MusicFadeMs, 0, 0, 0, 1, 0, 0 : Next
		End If
	End If
End Sub

' Clips that still ring from the last section can't start again: that would cut off their echo, or fade the new one.
Function MusicFree(clip)
	MusicFree = (InStr(MusicBusy, clip) = 0)
	If clip = "Mus_Motif" Or clip = "Mus_Spaced" Or clip = "Mus_Idle" Then MusicFree = (InStr(MusicBusy, "Mus_Motif") + InStr(MusicBusy, "Mus_Spaced") + InStr(MusicBusy, "Mus_Idle") = 0)
End Function

' Deals the openings like cards: all of them come by before the pile is shuffled again.
Function MusicOpening
	Dim i, j, k, s, ok
	For k = 1 To 2 * (UBound(MusicDeck) + 1)
		If MusicDeckNext > UBound(MusicDeck) Then
			For i = UBound(MusicDeck) To 1 Step -1
				j = Int(Rnd * (i + 1)) : s = MusicDeck(i) : MusicDeck(i) = MusicDeck(j) : MusicDeck(j) = s
			Next
			MusicDeckNext = 0
		End If
		For i = MusicDeckNext To UBound(MusicDeck)         'the next card that has nothing still ringing
			ok = True
			For Each s In Split(MusicDeck(i))
				If InStr(s, "#") = 0 Or s = "Mus_Idle#" Then If Not MusicFree(Replace(s, "#", "")) Then ok = False
			Next
			If MusicDeck(i) = MusicLastOpening Then ok = False
			If ok Then
				s = MusicDeck(i) : MusicDeck(i) = MusicDeck(MusicDeckNext) : MusicDeck(MusicDeckNext) = s
				MusicDeckNext = MusicDeckNext + 1 : MusicLastOpening = s
				MusicOpening = Replace(s, "#", MusicCopy) : Exit Function
			End If
		Next
		MusicDeckNext = 99
	Next
	MusicOpening = "Mus_Bed" & MusicCopy & " Mus_Picked" & MusicCopy
End Function

' Starts the next 8 bars.
Sub MusicSection(mode)
	Dim lead, s, first
	first = (MusicMode <> "playing")
	MusicBusy = MusicNow & " " & MusicOld
	If mode = "playing" And MusicMode <> "playing" Then MusicLeadTurn = True : MusicMotifTurn = (Rnd < 0.5) : MusicGroove = -2 - Int(Rnd * 2)
	MusicMode = mode : MusicCount = MusicCount + 1
	MusicCopy = 3 - MusicCopy                 'clips that follow themselves come in two copies, so a fade never catches the echo of the last one
	If mode = "idle" Then
		MusicNow = MusicOpening
	Else
		lead = ""
		If MusicLeadTurn Then
			If MusicMotifTurn And MusicFree("Mus_Motif") Then
				lead = "Mus_Motif"
			Else
				MusicMotifTurn = False
				Do : lead = MusicVariations(Int(Rnd * 4)) : Loop While lead = MusicLastLead Or Not MusicFree(lead)
				MusicLastLead = lead
			End If
			MusicMotifTurn = Not MusicMotifTurn
		ElseIf Rnd < 0.4 And MusicFree("Mus_Yangqin") Then
			lead = "Mus_Yangqin"
		End If
		MusicLeadTurn = Not MusicLeadTurn
		MusicGroove = MusicGroove + 1         'below 0: sections until it comes in; 0 and 1: it plays
		If MusicGroove > 1 Then MusicGroove = -2 - Int(Rnd * 3)
		If LodeOn Then MusicGroove = 0       'the finale has no music of its own yet: this at least keeps the drums in
		MusicNow = "Mus_Bed" & MusicCopy
		' the guitar only rests under the main motif: the other parts are too sparse to carry a section alone
		If lead <> "Mus_Motif" Or first Or MusicGroove >= 0 Or Rnd > 0.3 Then MusicNow = MusicNow & " Mus_Picked" & MusicCopy
		If MusicGroove >= 0 Then MusicNow = MusicNow & " Mus_Groove" & MusicCopy
		If lead <> "" Then MusicNow = MusicNow & " " & lead
	End If
	For Each s In Split(MusicNow) : PlaySound s, 0, MusicLevel * MusicDuck, 0, 0, 0, 0, 1, 0 : Next
End Sub

'*****************************************
'   D-I-G, the gems and the mine carts
'*****************************************
' Gems light up behind the six large arrows and at the captive ball and the wheels of the ore cart. Each player has gem_n0 to gem_n8 (0 none,
' 1 a gem) and gem_color0 to gem_color8 (0 teal, 1 purple, 2 cobalt, at random).
' A new gem goes to a random spot without one. When every spot has a gem, no more come. New gems come from:
'   knocking down D, I and G: GEMS_DIG of them. The bank then stays down for DIG_OPEN_MS while its letters flash: the first ball that
'   hits the rubber behind it gets GEMS_RUBBER more and brings the bank back up
'   switch hits: one every GemsEvery hits, from GEMS_SLOW with an empty lantern to GEMS_FAST with a full one. A spinner counts
'   once for a pass through its lane, however often it turns
'   having none: when the last one is collected, a new one is there at once
' With all three carts full there are none to give, and the playfield stays without gems until one ships.
' While the lantern is out (TOO DARK) no gems come at all. When it is back at LAMP_BACK and none is lit, one comes at once.
' Every player starts the game with three gems, one of each color: one at START_GEM (the left ramp), the others anywhere else.
' A shot with a gem collects it into the mine cart of its color (cart0 to cart2), which holds CART_GEMS. When that cart is full,
' all other gems of its color go away, and no new ones come until it has shipped. The first gem and the second of a game get a short light show in their color, out from where they were.
' A full cart waits at the hoist (the headframe), which flashes in its color, and the hoist starts its cart run (see "The cart run").
' Gem numbers: 0 left orbit, 1 hoist, 2 left ramp, 3 upper loop, 4 right orbit, 5 right lane, then 6 captive ball, 7 and 8 the wheels of the ore cart.
' Carts: 0 teal, 1 purple, 2 cobalt.
Const DIG_OPEN_MS = 8000         'from the last target to the bank coming back up: the time for a shot at the rubber behind it
Const DIG_HURRY_MS = 2500        'the last part of it, when the letters flash faster
Const DIG_GRACE_MS = 500         'the rubber does not count yet: the ball that hit the last target can still bounce there
Const DIG_UP_MS = 500            'from a hit on the rubber to the bank coming back up
Const GEMS_RUBBER = 1
Const START_GEM = 2              'the shot that always has one of the three gems at the start of a game
Const GEMS_DIG = 3
Const GEMS_SLOW = 14             'switch hits for a gem with an empty lantern
Const GEMS_FAST = 5              'and with a full one
Const CART_GEMS = 6
Dim DigTargets, DigDown(2), SpinLast(1), CartNames
DigTargets = Array(Target007, Target006, Target005)
Target007.TimerInterval = 50
Dim DigFrom, DigUntil : DigFrom = 0 : DigUntil = 0      'the rubber counts from DigFrom (0: it does not), and the bank comes up at DigUntil
CartNames = Array("TEAL", "PURPLE", "COBALT")
SpinLast(0) = 0 : SpinLast(1) = 0

Function BallLive : BallLive = glf_gameStarted And Not glf_gameTilted And glf_BIP > 0 : End Function

Sub DigHit(n)
	If DigDown(n) Then Exit Sub
	DigDown(n) = True
	HitScore PTS_TARGET
	PlayClip 2, "SFX_Pickaxe", 4, PickaxeVolume, -0.3
	If Not BallLive Or LodeOn Then Exit Sub
	DigLights(n).State = 0
	If DigDown(0) And DigDown(1) And DigDown(2) Then
		AddScore PTS_DIG
		GemsDeal GEMS_DIG
		DigFrom = GameTime + DIG_GRACE_MS : DigUntil = GameTime + DIG_OPEN_MS
		DigBlink 250 : SetLights DigLights, 2
		Target007.TimerEnabled = True
	End If
End Sub

Sub DigBlink(ms) : Dim l : For Each l In DigLights : l.BlinkInterval = ms : Next : End Sub

Sub zCol_Rubber_Band012_Hit      'the rubber behind the bank, with one switch in the middle on the real table
	If DigFrom = 0 Or GameTime < DigFrom Or Not BallLive Or LodeOn Then Exit Sub
	DigFrom = 0 : DigUntil = GameTime + DIG_UP_MS
	AddScore PTS_DIG_RUBBER
	GemsDeal GEMS_RUBBER
	SetLights DigLights, 1
	PlayClip 7, "SFX_Gem", -2, GemVolume, -0.3 : GemSoundEnd = GameTime + 1600
End Sub

Function DigClear               'no ball where the targets come up
	Dim b : DigClear = True
	For Each b In GetBalls
		If Abs(b.Y - Target006.Y) < 100 And (b.X - Target006.X) * 0.984 + (b.Y - Target006.Y) * 0.18 < 36 And b.X > 40 Then DigClear = False
	Next
End Function

Sub Target007_Timer             'the bank is down
	If LodeOn Then
		DigRaise                                  'the finale has the lights
	ElseIf BallLive Then                          'else it waits for the next ball
		If DigFrom > 0 And DigUntil - GameTime < DIG_HURRY_MS Then DigBlink 100
		If GameTime >= DigUntil And DigClear Then DigReset
	End If
End Sub

Sub DigRaise
	Dim i
	Target007.TimerEnabled = False : DigFrom = 0 : DigBlink 500
	For i = 0 To 2 : DigTargets(i).IsDropped = False : DigDown(i) = False : Next
End Sub
Sub DigReset : DigRaise : SetLights DigLights, 1 : End Sub

' Gem spots 0 to 5 are the large arrows, with the shot numbers of ModeShot. 6 is the captive ball, 7 and 8 the left and the right wheel
' of the ore cart (shots 7, 9 and 10): ArrowsShow shows those, as one more color of their insert.
Const GEM_SPOTS = 9
Dim GemSpotShots : GemSpotShots = Array(0, 1, 2, 3, 4, 5, 7, 9, 10)
Function GemSpotOf(shot)        'the gem spot of a shot, or -1
	Dim g : GemSpotOf = -1
	For g = 0 To GEM_SPOTS - 1 : If GemSpotShots(g) = shot Then GemSpotOf = g
	Next
End Function
Function GemSpotLight(g)
	If g < 6 Then Set GemSpotLight = GemLights(g) Else Set GemSpotLight = Arrows(GemSpotShots(g))
End Function
Function GemN(i) : GemN = CLng(GetPlayerState("gem_n" & i)) : End Function
Function GemColor(i) : GemColor = CLng(GetPlayerState("gem_color" & i)) : End Function
Function GemIsLit(i) : GemIsLit = (GemN(i) > 0) : End Function
Function GemsLit                'how many are waiting
	Dim i : GemsLit = 0
	For i = 0 To GEM_SPOTS - 1 : GemsLit = GemsLit + GemN(i) : Next
End Function
Function GemsEvery : GemsEvery = CLng(GEMS_SLOW - (GEMS_SLOW - GEMS_FAST) * LampLevel) : End Function

' Points for a switch: it also counts towards the next gem.
Sub HitScore(points) : AddScore points : GemTick : IntroHits = IntroHits + 1 : End Sub

Sub GemTick
	If Not GlfLoaded Then Exit Sub
	If Not BallLive Or LampOut Or RunOn Or LodeOn Then Exit Sub
	If PlayerAdd("gem_hits", 1) < GemsEvery Then Exit Sub
	SetPlayerState "gem_hits", 0
	GemsDeal 1
End Sub

Sub GemsShow
	Dim i
	ArrowsShow                                                    'the gems at the captive ball and the ore cart
	If ShowAt > 0 Or GemFlashAt > 0 Or LodeOn Then Exit Sub       'they are shown again afterwards
	If RunOn Then SetLights GemLights, 0 : Exit Sub              'and after a cart run
	For i = 0 To 5
		GemPaint i, GemColor(i)
		GemLights(i).State = GemN(i)
	Next
End Sub

Function GemPick                'the color of a new gem: any whose cart is not full, or -1 when all three carts are
	Dim c, n : n = 0 : GemPick = -1
	For c = 0 To 2
		If Not CartFull(c) Then
			n = n + 1 : If Rnd * n < 1 Then GemPick = c
		End If
	Next
End Function

Sub GemsGone(c)                 'the cart of this color is full: its gems on the playfield flash with it and are gone, and no new ones come until it has shipped
	Dim i
	For i = 0 To GEM_SPOTS - 1
		If GemN(i) > 0 And GemColor(i) = c Then
			SetPlayerState "gem_n" & i, 0
			If HasBit(GemNew, i) Then GemNew = GemNew - CLng(2 ^ i)
			If i < 6 And Not (ShowAt > 0) Then GemLights(i).Duration 2, 700, 0
		End If
	Next
End Sub

Sub GemsDeal(many)              'this many new gems, as far as there is room
	Dim k, i, c, free, pick
	If LampOut Or LodeOn Then Exit Sub
	For k = 1 To many
		free = 0
		For i = 0 To GEM_SPOTS - 1 : If GemN(i) = 0 Then free = free + 1
		Next
		c = GemPick
		If free = 0 Or c < 0 Then Exit For
		pick = Int(Rnd * free)
		For i = 0 To GEM_SPOTS - 1
			If GemN(i) = 0 Then
				If pick = 0 Then Exit For
				pick = pick - 1
			End If
		Next
		SetPlayerState "gem_color" & i, c : SetPlayerState "gem_n" & i, 1
		GemNew = GemNew Or CLng(2 ^ i)
	Next
	GemsDealt
End Sub

Sub GemsStart                   'one gem of each color, in random order: the first at START_GEM, the others where there is none yet
	Dim k, i, c, free, pick
	c = Int(Rnd * 3)
	For k = 0 To 2
		i = START_GEM
		If k > 0 Then
			free = 0
			For i = 0 To GEM_SPOTS - 1 : If GemN(i) = 0 Then free = free + 1
			Next
			pick = Int(Rnd * free)
			For i = 0 To GEM_SPOTS - 1
				If GemN(i) = 0 Then
					If pick = 0 Then Exit For
					pick = pick - 1
				End If
			Next
		End If
		SetPlayerState "gem_color" & i, (c + k) Mod 3 : SetPlayerState "gem_n" & i, 1
		GemNew = GemNew Or CLng(2 ^ i)
	Next
	GemsDealt
End Sub

Sub GemsDealt                   'show the new gems: they flash first
	GemFlashAt = 0 : GemsShow
	If GemFlashes = 0 Or RunOn Or ShowAt > 0 Or GemNew = 0 Then GemNew = 0 : Exit Sub
	GemFlashAt = GameTime                      'the new ones flash first
End Sub

Dim GemFlashes, GemFlashAt, GemNew      'GemFlashes: how often a new gem flashes before it stays. GemNew: the shots with a new one
GemFlashes = 2 : GemFlashAt = 0 : GemNew = 0
Const GEM_BLINK_MS = 500        'one blink of a new gem: on for the first half, dark for the second. Then it stays lit
Sub GemsFlash
	Dim t, i
	If GemFlashAt = 0 Then Exit Sub
	t = GameTime - GemFlashAt
	If t >= GemFlashes * GEM_BLINK_MS Then GemFlashAt = 0 : GemNew = 0 : ArrowsForget : GemsShow : Exit Sub
	For i = 0 To GEM_SPOTS - 1 : If HasBit(GemNew, i) And Not ((SkillOn Or OreLoaded) And i > 6) Then GemSpotLight(i).State = Abs(t Mod GEM_BLINK_MS < GEM_BLINK_MS / 2)
	Next                        'the captive ball and the wheels too: ArrowsShow leaves a light alone while its colors stay the same
End Sub

Sub GemShot(i)                  'i: a gem spot
	Dim n, c, k, full, run, was
	If Not GlfLoaded Then Exit Sub
	If Not BallLive Or LodeOn Then Exit Sub
	If i < 6 Then
		run = RunOn
		CartsShot i
		If run Or RunOn Then Exit Sub          'the cart run has the shots, also the one that wins it or the hoist that starts it
	End If
	If RunOn Then Exit Sub
	n = GemN(i)
	If n = 0 Then Exit Sub
	c = GemColor(i)
	SetPlayerState "gem_n" & i, 0 : ToyHit 131 + c
	was = CLng(GetPlayerState("gems_game"))
	GemsGot n
	If RushOn Then AddScore (PTS_RUSH - PTS_GEM) * n
	GemCombo
	full = False
	For k = 1 To n : If CartAdd(c) Then full = True
	Next
	If full Then
		GemsGone c
		PlayClip 7, "SFX_GemSet", 1, GemSetVolume, 0 : GemSoundEnd = GameTime + 1900
		If HoistOpen Then Callout "VO_CartFull", -(c + 1), 2900, 600 Else SetPlayerState "cart_call", 1      'while the hoist waits, so does its callout
	Else
		PlayClip 7, "SFX_Gem", -(c + 1), GemVolume, AudioPan(GemSpotLight(i)) : GemSoundEnd = GameTime + 1600
	End If
	If was = 0 Then
		SetPlayerState "said_VO_Intro", 1        'the player has found out already
		GemCheer i, c, CHEER_MS : CalloutOnceOf "VO_FirstGem", FIRST_GEM_CLIPS, 2200, 400
	ElseIf was = 1 Then
		GemCheer i, c, CHEER_MS * 0.7
	End If
	If was < GEMS_SAID And was + n >= GEMS_SAID Then CalloutOnce "VO_Gems", 2300, 400
	If GemNew And CLng(2 ^ i) Then GemNew = GemNew - CLng(2 ^ i)
	If i < 6 Then GemLights(i).Duration 2, 700, 0 Else ArrowsShow     'a quick flash, then dark
	If GemsLit = 0 Then GemsDeal 1             'there is always one to shoot for
	CartsShow
	If full Then ArrowsShow
End Sub

' A gem combo: three gems within COMBO_GEMS_MS pay PTS_GEM_COMBO. Then it counts from nothing again.
Const COMBO_GEMS_MS = 8000
Dim GemOneAt, GemTwoAt          'when the last gem and the one before it were collected, 0 for none since the last combo
GemOneAt = 0 : GemTwoAt = 0
Sub GemCombo
	If GemTwoAt > 0 And GameTime - GemTwoAt <= COMBO_GEMS_MS Then
		GemOneAt = 0 : GemTwoAt = 0
		AddScore PTS_GEM_COMBO : GameMessageNext "GEM COMBO  " & ScoreString(WithX(PTS_GEM_COMBO))
	Else
		GemTwoAt = GemOneAt : GemOneAt = GameTime
	End If
End Sub

Const CHEER_MS = 1100
Const CHEER_FLASH = 240         'the flashes at the end
Dim CheerAt, CheerFor, CheerCart
CheerAt = 0 : CheerFor = 0 : CheerCart = 0
Sub GemCheer(i, c, ms)          'a short light show on the mine carts only, in the gem's color, out from the cart it went into
	Dim k
	If ShowAt > 0 Or ShowMs = 0 Then Exit Sub
	CheerAt = GameTime : CheerFor = ms : CheerCart = c
	For k = 0 To 17 : ArrowColor CartLights(k).Name, GemColors(c) : Next
	CheerTick
End Sub

Sub CheerTick
	Dim t, k, d, l, x, y
	If CheerAt = 0 Then Exit Sub
	t = GameTime - CheerAt
	If ShowAt > 0 Or t >= CheerFor Then CheerAt = 0 : CartsShow : Exit Sub
	x = 0 : y = 0
	For k = 0 To CART_GEMS - 1 : x = x + CartLights(CheerCart * CART_GEMS + k).X : y = y + CartLights(CheerCart * CART_GEMS + k).Y : Next
	x = x / CART_GEMS : y = y / CART_GEMS
	For k = 0 To 17
		Set l = CartLights(k)
		If t >= CheerFor - CHEER_FLASH Then
			l.State = Abs((t - CheerFor + CHEER_FLASH) Mod 120 < 60)
		Else
			d = Sqr((l.X - x) ^ 2 + (l.Y - y) ^ 2)
			l.State = (0.5 + 0.5 * Cos(6.28319 * (t / 400 - d / 250))) ^ 2
		End If
	Next
End Sub

Function PlayerAdd(key, n)      'adds to a number of the current player and returns it
	PlayerAdd = CLng(GetPlayerState(key)) + n
	SetPlayerState key, PlayerAdd
End Function

Function CartGems(c) : CartGems = CLng(GetPlayerState("cart" & c)) : End Function
Function CartFull(c) : CartFull = (CartGems(c) >= CART_GEMS) : End Function
Function TravelNeed(c) : TravelNeed = CLng(GetPlayerState("ship" & c)) + 1 : End Function       'shots in its run: deeper into the mine every time
Function TravelMade(c) : TravelMade = CLng(GetPlayerState("travel" & c)) : End Function          'the ones made, kept from ball to ball
Function AtHoist(c) : AtHoist = CartFull(c) : End Function
Function HoistOpen : HoistOpen = BallLive And Not (RunOn Or ModeRunning Or LampOut Or MinerOn Or RushOn Or ResBusy Or LodeOn Or WellAwake) : End Function     'a full cart can start its run
Function HoistCart              'the full cart that goes next: the one that filled first, or -1
	Dim c : HoistCart = -1
	For c = 0 To 2
		If CartFull(c) Then
			If HoistCart < 0 Then
				HoistCart = c
			ElseIf CartOrder(c) < CartOrder(HoistCart) Then
				HoistCart = c
			End If
		End If
	Next
End Function
Function CartOrder(c) : CartOrder = CLng(GetPlayerState("order" & c)) : End Function

Function CartAdd(c)             'one gem into the cart of color c. True if that fills it
	Dim n : n = CartGems(c)
	CartAdd = False
	If n >= CART_GEMS Then Exit Function          'can't be: a full cart has no gems on the playfield
	AddScore PTS_GEM
	SetPlayerState "cart" & c, n + 1
	If n + 1 < CART_GEMS Then Exit Function
	CartAdd = True
	SetPlayerState "carts_filled", CLng(GetPlayerState("carts_filled")) Or CLng(2 ^ c)      'for the finale
	SetPlayerState "travel" & c, 0
	SetPlayerState "order" & c, PlayerAdd("orders", 1)
End Function

Sub CartsShot(shot)             'a large arrow: the hoist starts the run of a full cart, and in a run the lit shot counts
	Dim c
	If RunOn Then
		If ShowAt > 0 Or RunLast Then Exit Sub
		If shot = RunShot Or (shot = RunWas And GameTime - RunMoved < RUN_GRACE_MS) Then RunHit
		Exit Sub
	End If
	If shot <> 1 Or Not HoistOpen Then Exit Sub
	c = HoistCart
	If c >= 0 Then RunBegin c
End Sub

Sub CartShip(c)
	ToyHit 128
	SetPlayerState "cart" & c, 0 : SetPlayerState "travel" & c, 0
	PlayerAdd "ship" & c, 1
	PlayerAdd "ships_ball", 1
	If PlayerAdd("ships", 1) = 1 Then ExtraBall        'the first cart a player ships
	If OreState = 0 Then PlayClip 6, "SFX_Slam", 1, SlamVolume, 0          'else the ore cart slams when it has tipped
	ShipGlow = GameTime + SHIP_GLOW_MS : RushGlow.Color = GemColors(c)
	AddScore PTS_SHIP : GameMessageNext CartNames(c) & " CART  " & ScoreString(WithX(PTS_SHIP))
	CartsShow
End Sub

' The pyramid of each cart fills with its gems, and flashes fast when the cart is full.
Sub CartsShow
	Dim c, i, l
	If ShowAt > 0 Or CheerAt > 0 Or LodeOn Then Exit Sub
	CartsPaint
	For c = 0 To 2
		For i = 0 To CART_GEMS - 1
			Set l = CartLights(c * CART_GEMS + i)
			If CartFull(c) Then
				l.BlinkInterval = 120
				If l.State <> 2 Then l.State = 2
			Else
				l.State = Abs(i < CartGems(c))
			End If
		Next
	Next
End Sub

'*****************************************
'   The cart run and the gem rush
'*****************************************
' The hoist sends a full cart up and out of the mine. It holds the ball while the lights go down and the cart's color runs over the
' playfield (RUN_SHOW_MS), then lets it go. Everything else goes dark: no gems, no crystal mode, no miner. Only one large arrow is lit,
' in the cart's color, and it moves on every RUN_MOVE_MS, each cart in its own way:
'   teal     left to right and back: left orbit, upper loop, left ramp, right orbit, right lane (RUN_ROW)
'   purple   top to bottom, from side to side, then from the top again: right orbit, left ramp, upper loop, right lane, left orbit (RUN_COLUMN)
'   cobalt   jumps anywhere, never where it was
' The run needs one shot the first time a color ships, two the second time, and so on (PTS_RUN each). A shot that was lit until
' RUN_GRACE_MS ago still counts. The last shot is always the ore cart (RunLast), both of its wheels, and then it dumps: no arrow moves then. So the first run
' of a color is the hoist and then the ore cart. It ships the cart (PTS_SHIP) and starts the gem rush: a multiball with two balls in which
' every gem pays PTS_RUSH, with GEMS_DIG new gems to start with. The gems come back as they were.
' A drain ends the run: the cart stays full at the hoist and keeps the shots it made. The hoist waits while a multiball or a
' crystal mode runs, and while the lantern is out (HoistOpen).
' The crystal in the mine cart at the back left glows in the color of a cart that ships, and flashes during the gem rush.
Const RUN_MOVE_MS = 4000
Const RUN_GRACE_MS = 700
Const RUN_SHOW_MS = 3000
Const RUN_WON_MS = 1500
Const CART_REST = 0.6            'how much the crystal in the cart glows: normally, and in the dark and bright half of a flash
Const CART_DARK = 0.05
Const CART_BRIGHT = 3
Const RUSH_GLOW = &HFF50BE       'the cart's own violet
Const SHIP_GLOW_MS = 2500        'the cart glows in the color of a cart that ships
Dim RushOn, CartShows, ShipGlow  'CartShows: 0 rest, 1 flashing, 2 bright
RushOn = False : CartShows = 0 : ShipGlow = 0
RushGlow.TimerInterval = 30
Dim RUN_ROW, RUN_COLUMN, RunOn, RunCart, RunShot, RunWas, RunMoved, RunNext, RunStep, RunDir
RUN_ROW = Array(0, 3, 2, 4, 5) : RUN_COLUMN = Array(4, 2, 3, 5, 0)
RunOn = False : RunCart = 0 : RunShot = -1 : RunWas = -1 : RunMoved = 0 : RunNext = 0 : RunStep = 0 : RunDir = 1

' True while a crystal mode runs (see "The crystal modes"). A mode may only start if ModeMayStart.
Dim ModeRunning
ModeRunning = False
Function ModeMayStart : ModeMayStart = Not (ModeRunning Or RunOn Or LampOut Or MinerOn Or RushOn Or ResBusy Or LodeOn Or WellAwake) : End Function      'never in a multiball, or while the Mana Well waits for its shot

Sub RushTick                    'ten times a second: the crystal in the cart at the back left
	If Not BallLive Then ShipGlow = 0 : RushGlow.Color = RUSH_GLOW : CartShow 0 : Exit Sub
	If ShipGlow > 0 Then
		If GameTime < ShipGlow Then CartShow 2 : Exit Sub
		ShipGlow = 0 : RushGlow.Color = RUSH_GLOW
	End If
	If RushOn Then CartShow 1 Else CartShow 0
End Sub

Sub RunBegin(c)
	RunCart = c : RunOn = True
	RunWas = -1 : RunMoved = 0 : RunStep = 0 : RunDir = 1
	If OreState = 0 Then OreMask = 0
	GemFlashAt = 0 : GemNew = 0
	Select Case c
		Case 0 : RunShot = RUN_ROW(0)
		Case 1 : RunShot = RUN_COLUMN(0)
		Case Else : RunShot = RUN_ROW(Int(Rnd * 5))
	End Select
	If RunLast Then RunShot = -1
	RunNext = GameTime + RUN_SHOW_MS + RUN_MOVE_MS
	PlayClip 8, "SFX_Chain", 1, ChainVolume, AudioPan(LiftKicker)
	Callout "VO_Brake", 1, 2300, 300
	GameMessage CartNames(c) & " CART"
	VeinPulse GemColors(c), VEIN_WAIT_MS             'the well takes its share
	ShowTint = GemColors(c) : ShowWant = RUN_SHOW_MS
	ShowStart 4
	GemsShow : ArrowsShow
End Sub

Sub RunTick                     'twenty times a second
	If RunOn And ShowAt = 0 And GameTime >= RunNext Then RunMove
End Sub

Function RunLast                'only the ore cart is left to hit
	RunLast = False
	If RunOn Then RunLast = (TravelNeed(RunCart) - TravelMade(RunCart) <= 1)
End Function

Sub RunMove
	Dim k
	If RunLast Then
		If RunShot >= 0 Then RunShot = -1 : RunWas = -1 : ArrowsShow
		Exit Sub
	End If
	RunWas = RunShot : RunMoved = GameTime : RunNext = GameTime + RUN_MOVE_MS
	Select Case RunCart
		Case 0
			RunStep = RunStep + RunDir
			If RunStep > 4 Or RunStep < 0 Then RunDir = -RunDir : RunStep = RunStep + 2 * RunDir
			RunShot = RUN_ROW(RunStep)
		Case 1
			RunStep = (RunStep + 1) Mod 5
			RunShot = RUN_COLUMN(RunStep)
		Case Else
			Do
				k = RUN_ROW(Int(Rnd * 5))
			Loop While k = RunShot
			RunShot = k
	End Select
	ArrowsShow
End Sub

Sub RunHit
	Dim left
	left = TravelNeed(RunCart) - PlayerAdd("travel" & RunCart, 1)
	AddScore PTS_RUN
	PlayClip 8, "SFX_Chain", 1, ChainVolume, 0
	If left <= 0 Then RunWon : Exit Sub
	If left = 1 Then Callout "VO_RunShot", -(2 + Int(Rnd * 2)), 1800, 200 Else Callout "VO_RunShot", -1, 1300, 200
	RunMove                         'and off it goes somewhere else
End Sub

Sub RunWon
	Dim c : c = RunCart
	RunOn = False : RunWas = -1
	CartShip c
	RushOn = True
	DispatchPinEvent "vc_gemrush", Null
	Callout "VO_GemRush", 1, 2700, 500
	GameMessageNext "GEM RUSH"
	GemsDeal GEMS_DIG
	ShowX(4) = ShotHoist.X : ShowY(4) = ShotHoist.Y
	ShowTint = GemColors(c) : ShowWant = RUN_WON_MS
	ShowStart 4
	GemsShow : ModeShow
End Sub

Sub RunStop                     'the ball is over, or tilted: the cart keeps what it made
	RunOn = False : RunWas = -1
End Sub

Function OnRushEnded(args) : RushOn = False : CartShow 0 : ArrowsShow : End Function
Sub CartCallDue                 'twenty times a second: the callout of a cart that filled while the hoist had to wait
	Dim c
	If CLng(GetPlayerState("cart_call")) = 0 Or Not HoistOpen Or Not MusicLive Or ShowAt > 0 Then Exit Sub
	SetPlayerState "cart_call", 0
	c = HoistCart
	If c >= 0 Then Callout "VO_CartFull", -(c + 1), 2900, 600
End Sub

Sub GemsGot(n)                  'gems collected: for the bonus of this ball, and in the game towards lighting the crystals
	Dim was : was = CLng(GetPlayerState("gems_game"))
	PlayerAdd "gems_ball", n : PlayerAdd "gems_game", n
	If ModesOn And was < CRYSTAL_GEMS And was + n >= CRYSTAL_GEMS Then SetPlayerState "crystals_call", 1 : CrystalsCallDue : ArrowsShow
End Sub

Sub CrystalsCallDue             'the story begins once a crystal could start: it waits out a multiball, a cart run and a lantern that is out
	If Not GlfLoaded Then Exit Sub
	If Not glf_gameStarted Or Not BallLive Then Exit Sub
	If CLng(GetPlayerState("crystals_call")) = 0 Or Not ModeMayStart Then Exit Sub
	SetPlayerState "crystals_call", 0
	StoryCallout 1, 450
End Sub

'*****************************************
'   The lantern
'*****************************************
' The lantern in the middle burns down while the ball is in play, and the general illumination dims with it. Both spinners charge it.
' Every player has their own. It only burns down in play: not at the plunger, and not while the hoist or the fork at the center crystal holds the only ball.
' The fuller it is, the sooner a new gem comes (see GemsEvery).
' When it is empty, TOO DARK lights up: no gems come, and no crystal mode, Resonance or cart run can start until it is back at LAMP_BACK. What is
' running goes on. And the gems on the playfield fade away, one after the other (GemsFade).
Const LAMP_START = 0.7          'how full it is when a player starts: 0 to 1
Const LAMP_SECONDS = 90         'from full to empty, and longer after a jackpot of Resonance
Const LAMP_SPIN = 0.02          'what one turn of a spinner adds
Const LAMP_BACK = 0.1
Const LAMP_LOW = 0.25           'below this the flame flickers
Const LAMP_CALLOUT = 0.3        'when it gets this low, there may be a callout
Const LAMP_FLARE = 110          'how much brighter it flares, in percent, with every turn of a spinner
Const GI_DARKEST = 0.04         'the general illumination when it is empty
Const SPOT_DARKEST = 0.25       'and the spotlights
Dim LampTime, LampShown, LampFlare       'LampFlare: 1 when a spinner has just turned, then down to 0 in a third of a second
LampFlare = 0 : LampTime = 0 : LampShown = -1
LampFlame.State = 1
LampDark.BlinkInterval = 300
LampGlass.TimerInterval = 50 : LampGlass.TimerEnabled = True

Function LampLevel : LampLevel = CDbl(GetPlayerState("lamp")) : End Function
Function LampSeconds : LampSeconds = LAMP_SECONDS + RES_LAMP_MORE * CLng(GetPlayerState("lamp_extra")) : End Function
Function LampOut : LampOut = (CLng(GetPlayerState("lamp_out")) > 0) : End Function
Sub LampGlass_Timer
	Dim passed, level
	ToyTick
	passed = GameTime - LampTime : LampTime = GameTime
	level = -1
	If GlfLoaded Then If glf_gameStarted And Not IsNull(glf_currentPlayer) Then level = LampLevel
	If level < 0 Then LampShow 1, False : Exit Sub       'nobody plays: the lantern is full, and the light show has the inserts
	If LodeOn Then LodeTick : Exit Sub                   'the finale has every light
	If BallLive And MusicLive And LiftState = 0 And Not ForkWaits And level > 0 Then
		level = level - passed / 1000 / LampSeconds
		If level < 0 Then level = 0
		SetPlayerState "lamp", level
		If level <= LAMP_CALLOUT Then
			If CLng(GetPlayerState("lamp_low")) = 0 Then SetPlayerState "lamp_low", 1 : LampLow
		ElseIf level > LAMP_CALLOUT + 0.15 Then
			SetPlayerState "lamp_low", 0             'filled up again: the next time counts
		End If
		If level = 0 And Not LampOut Then SetPlayerState "lamp_out", 1 : CalloutOnce "VO_Spinners", 2100, 300
	End If
	If BallLive And MusicLive And LiftState = 0 And Not ForkWaits Then IntroTick passed : GemsFade passed
	LampShow level, LampOut
	If PowerOff Then
	ElseIf LampOut Then
		If LampDark.State <> 2 Then LampDark.State = 2
	Else
		LampDark.State = 0
	End If
	ModesTick
	WellTick
End Sub

Sub LampLow                     'it has just got low
	If StorySaid(4) And Not StorySaid(5) Then StoryCallout 5, 0 : Exit Sub
	Select Case PlayerAdd("lamp_lows", 1)
		Case 1 : CalloutOnce "VO_LampJoke", 4000, 0
		Case 2 : CalloutOnce "VO_Lantern", 3400, 0
		Case 3 : CalloutOnce "VO_LanternAgain", 1700, 0
	End Select
End Sub

' While the lantern is out, a gem on the playfield goes every GEM_FADE_MS: one at random, dimming and flickering for the last GEM_FADING_MS, and it can still be
' collected until then. The last GEMS_KEPT stay, so there is always something to shoot for. Light saves the one that is fading. A cart run and a gem rush stop it.
Const GEM_FADE_MS = 8000
Const GEM_FADING_MS = 2500
Const GEMS_KEPT = 1
Dim GemFading : GemFading = -1      'the gem spot that is fading, -1 = none
Sub GemsFade(ms)                'twenty times a second, while the ball is in play
	Dim t, i, pick
	If RunOn Or RushOn Or ShowAt > 0 Then Exit Sub
	If GemFading >= 0 Then If GemN(GemFading) = 0 Then GemFading = -1 : SetPlayerState "dark_ms", 0       'collected in time
	If Not LampOut Or GemsLit <= GEMS_KEPT Then
		If CLng(GetPlayerState("dark_ms")) > 0 Then SetPlayerState "dark_ms", 0
		If GemFading >= 0 Then GemFading = -1 : ArrowsForget : GemsShow
		Exit Sub
	End If
	t = PlayerAdd("dark_ms", ms)
	If t < GEM_FADE_MS - GEM_FADING_MS Then Exit Sub
	If GemFading < 0 Then
		pick = Int(Rnd * GemsLit)
		For i = 0 To GEM_SPOTS - 1
			If GemN(i) > 0 Then
				If pick = 0 Then GemFading = i : Exit For
				pick = pick - 1
			End If
		Next
	End If
	If t >= GEM_FADE_MS Then
		SetPlayerState "gem_n" & GemFading, 0 : SetPlayerState "dark_ms", 0
		GemFading = -1 : ArrowsForget : GemsShow
		Exit Sub
	End If
	i = GemSpotShots(GemFading)
	If GemFading >= 6 Then If ArrowHow(i) <> 1 Or ArrowOne(i) <> ArrowTwo(i) Then Exit Sub       'that insert shows something else as well
	GemSpotLight(GemFading).State = (GEM_FADE_MS - t) / GEM_FADING_MS * (0.55 + 0.45 * Rnd)
End Sub

Sub LampCharge                  'one turn of a spinner
	Dim level
	If Not GlfLoaded Then Exit Sub
	If Not BallLive Or LodeOn Then Exit Sub
	LampFlare = 1
	level = LampLevel + LAMP_SPIN
	If level > 1 Then level = 1
	SetPlayerState "lamp", level
	If LampOut And level >= LAMP_BACK Then
		SetPlayerState "lamp_out", 0
		If GemsLit = 0 Then GemsDeal 1
	End If
End Sub

Sub LampShow(level, out)
	Dim f
	If PowerOff Then Exit Sub   'the mine is dark after a drain
	If level < 0.35 * LampFlare Then LampGlass.State = 0.35 * LampFlare Else LampGlass.State = level      'the flare shows in an empty lantern too
	If ShowAt = 0 And (Abs(level - LampShown) > 0.003 Or (level <> LampShown And (level = 0 Or level = 1))) Then
		LampShown = level
		GIState GI_DARKEST + (1 - GI_DARKEST) * level
		SetLights SpotLights, SPOT_DARKEST + (1 - SPOT_DARKEST) * level
	End If
	LampFlare = LampFlare * 0.75 : If LampFlare < 0.05 Then LampFlare = 0
	LampFlame_Lit.Opacity = 100 + LAMP_FLARE * LampFlare : LampGlass_Lit.Opacity = LampFlame_Lit.Opacity
	If out And LampFlare < 0.3 Then
		LampFlame_Lit.Color = RGB(255, 70, 50) : f = 0.1 + 0.4 * Rnd
	Else
		LampFlame_Lit.Color = RGB(255, 255, 255)
		If level < LAMP_LOW Then f = 0.2 + 0.6 * Rnd Else f = 0.5 + 0.4 * level + 0.1 * Rnd
	End If
	If f < LampFlare Then f = LampFlare
	LampFlame.State = f
End Sub

' Now and then one of the mine lamps stutters for a moment, as on a loose wire, and comes back; one always does when dirt comes down in
' the cave (Amb_Slide). Not while a light show, the Mana Well's big throw or the dark after a drain has the lamps.
Const SPOT_FLICKER_MIN = 20     'seconds between two flickers, at least
Const SPOT_FLICKER_MAX = 45     'and at most
Dim SpotFlick, SpotFlickEnd, SpotFlickNext       'SpotFlick: the lamp that flickers, -1 = none
SpotFlick = -1 : SpotFlickEnd = 0 : SpotFlickNext = 0
Spot1.TimerInterval = 30 : Spot1.TimerEnabled = True

Sub SpotFlicker(ms)             'one lamp starts to flicker now, for about this long; one that already does goes on longer
	If PowerOff Or ShowAt > 0 Or ManaBig Or LodeOn Then Exit Sub
	If SpotFlick < 0 Then SpotFlick = Int(Rnd * 9)
	If SpotFlickEnd < GameTime + ms Then SpotFlickEnd = GameTime + ms
End Sub

Function SpotBase               'how bright the lamps are meant to be now: the lantern sets it
	SpotBase = 1
	If LampShown >= 0 Then SpotBase = SPOT_DARKEST + (1 - SPOT_DARKEST) * LampShown
End Function

Sub Spot1_Timer
	Dim busy : busy = PowerOff Or ShowAt > 0 Or ManaBig Or LodeOn
	If SpotFlickNext = 0 Then SpotFlickNext = GameTime + 1000 * (SPOT_FLICKER_MIN + Rnd * (SPOT_FLICKER_MAX - SPOT_FLICKER_MIN))
	If SpotFlick < 0 Then
		If GameTime < SpotFlickNext Then Exit Sub
		If busy Then SpotFlickNext = GameTime + 3000 : Exit Sub
		SpotFlicker 250 + Int(Rnd * 500)
	End If
	If busy Or GameTime >= SpotFlickEnd Then
		If Not (PowerOff Or ManaBig Or LodeOn) Then SpotLights(SpotFlick).State = SpotBase      'those two keep what the lamps were before
		SpotFlick = -1 : SpotFlickNext = 0
		Exit Sub
	End If
	If Rnd < 0.4 Then
		If SpotLights(SpotFlick).State < SpotBase * 0.9 Then SpotLights(SpotFlick).State = SpotBase Else SpotLights(SpotFlick).State = SpotBase * (0.05 + 0.45 * Rnd)
	End If
End Sub

Sub CartShow(how)
	If CartShows = how Then Exit Sub
	CartShows = how
	RushGlow.TimerEnabled = (how = 1)
	If how = 2 Then CartLight CART_BRIGHT, 1 Else CartLight CART_REST, 0
End Sub

Sub RushGlow_Timer
	If GameTime Mod 360 < 180 Then CartLight CART_BRIGHT, 1 Else CartLight CART_DARK, 0
End Sub

Sub CartLight(crystal, glow)
	RushCart_Crystal.BlendDisableLighting = crystal : RushGlow.State = glow
End Sub

' Everything scores times this: 1X, and 1X more for every crystal that is done, up to 4X.
Function PlayfieldX : PlayfieldX = 1 + CrystalsDone : End Function
Function WithX(points) : WithX = points * PlayfieldX : End Function

Sub BonusShow                   'the playfield multiplier
	Dim i, x : x = PlayfieldX
	For i = 0 To 2 : BonusLights(i).State = Abs(x >= i + 2) : Next
End Sub

Sub ExtraBall                   'for the first cart that ships and for the second crystal that is finished
	ToyHit 129
	PlayerAdd "extra_balls", 1                  'GLF gives the ball and takes one off when this ball is over
	If ShootAgain.State <> 2 Then ShootAgainRest
	GameMessageNext "EXTRA BALL"
	Callout "VO_ExtraBall", 1, 2400, 300
End Sub

' What the player has of their own comes back with every ball.
Sub NewBall
	GemFlashAt = 0 : GemNew = 0 : GemFading = -1 : SkillOn = SkillShots : SkillFlash = 0
	DigReset : GemsShow : CartsShow : BonusShow : ModeShow : OutlanesShow : OreLoad
	If ShootAgain.State <> 2 Then ShootAgainRest
	SetPlayerState "gems_ball", 0 : SetPlayerState "ships_ball", 0
	If PlayerAdd("balls_started", 1) = 1 Then GemsStart
	IntroPlay = 0 : IntroHits = 0
	If GemsLit = 0 Then GemsDeal 1
	If UBound(glf_playerState.Keys()) > 0 Then GameMessage glf_currentPlayer      'whose turn it is
End Sub

'*****************************************
'   The crystal modes
'*****************************************
' The left and the right crystal have a mode that the white arrows start. The center one has its own, see "Resonance". Finishing one lights the next X of the playfield multiplier for the rest of the game (the X it will
' light flashes while the mode runs). These are stand-ins until the real modes are designed.
' The two go in a fixed order, ModeOrder: left, right. Nothing about them is lit until the player has collected
' CRYSTAL_GEMS gems in the game. Then the large arrows but the hoist are lit white. MODE_SHOTS different ones make the next crystal ready, and then
' the target of the center crystal starts it (ModeCalls): it flashes blue and pink, the fork catches the ball and holds it for the light show and the
' callout, and lets it go. The hoist only starts cart runs. Nothing starts while the lantern is out. A mode ends when it is done, or with the ball. An
' unfinished one keeps its progress: start it again to go on.
'   Left    flow: the four large arrows of the lower flippers are lit, in any order, and each one goes out when it is made
'   Right   combos: after a flowing shot the next one has to come within COMBO_MS. COMBOS_WANTED times. The start counts as the first, from when the ball is let go
' A crystal is 0 left, 1 right or 2 center. Each player has tier0 to tier2 (1 when it is done), prog0 to prog2 (progress; for the center one its jackpots),
' qual (the white arrows that are made), mode_ready and gems_game (gems collected in the game).
' Shot numbers, the same as the gems: 0 left orbit, 1 hoist, 2 left ramp, 3 upper loop, 4 right orbit, 5 right lane,
' then 6 the center crystal's target, 7 captive ball, 8 striker, 9 and 10 the wheels of the ore cart, 11 Mana Well.
Const MODE_SHOTS = 3              'of the five white arrows
Const CRYSTAL_GEMS = 6           'gems a player collects in a game before the crystals can be lit
Const TIERS_BUILT = 1
Const TEAL_SHOTS = 4
Const COMBOS_WANTED = 3
Const MODE_HOLD_MOST = 8000     'the longest the center crystal holds the ball at the start of a mode
Const COMBO_MS = 7000           'from any flowing shot the ball is back at a flipper within 2.6 seconds
Const PTS_MODE = 3000000           'a shot of a mode; in violet the second shot of a combo, and this much more for every shot after it
Dim ModesOn, ModeNow, ModeOrder, ModeNames, ModeSpires, ModeBonus, ModeFlash, ModeFlashCrystal, ComboEnd, ComboLong, ComboLast, ComboAt
ModesOn = True                  'the tests of the other rules switch the modes off
ModeNow = -1                    'the crystal whose mode is running
ModeOrder = Array(0, 1)         'left, right
ModeNames = Array("FLOW", "COMBO") : ModeSpires = Array("L", "R", "C")
ModeBonus = Array(35000000, 60000000)        'for finishing it
ModeFlash = 0 : ModeFlashCrystal = 0 : ComboEnd = 0 : ComboLong = 0 : ComboLast = -1 : ComboAt = 0

Function Tier(c) : Tier = CLng(GetPlayerState("tier" & c)) : End Function
Function Progress(c) : Progress = CLng(GetPlayerState("prog" & c)) : End Function
Function ModeReady : ModeReady = (CLng(GetPlayerState("mode_ready")) > 0) : End Function
Function CrystalOpen(c) : CrystalOpen = (Tier(c) < TIERS_BUILT) : End Function
Function CrystalsOn : CrystalsOn = (CLng(GetPlayerState("gems_game")) >= CRYSTAL_GEMS) : End Function
Function NextCrystal            'the crystal that is next in ModeOrder, or -1 when all are done
	Dim k : NextCrystal = -1
	For k = UBound(ModeOrder) To 0 Step -1 : If CrystalOpen(ModeOrder(k)) Then NextCrystal = ModeOrder(k)
	Next
End Function
Function IsFlow(shot) : IsFlow = (shot = 0 Or (shot >= 2 And shot <= 5)) : End Function
Function IsLow(shot) : IsLow = (shot = 0 Or shot = 1 Or shot = 4 Or shot = 5) : End Function      'large arrows the lower flippers can make
Function HasBit(n, i) : HasBit = ((n And CLng(2 ^ i)) <> 0) : End Function
Function Bits(n)
	Dim i : Bits = 0
	For i = 0 To 5 : If HasBit(n, i) Then Bits = Bits + 1
	Next
End Function
Function ModeCalls              'the target of the center crystal starts the next crystal's mode now
	ModeCalls = False
	If Not GlfLoaded Or Not ModesOn Then Exit Function
	If Not BallLive Then Exit Function
	ModeCalls = (ModeReady And NextCrystal >= 0 And glf_BIP = 1 And ModeMayStart)
End Function

' Every shot and target that matters to the modes comes by here.
Sub ModeShot(shot)
	Dim n
	If Not GlfLoaded Then Exit Sub
	If LodeOn Then LodeShot shot : Exit Sub
	If Not ModesOn Or Not BallLive Or RunOn Then Exit Sub
	If MinerOn Then
		MinerJackpot shot
	ElseIf shot = 7 And MinerCounts Then
		MinerHit
	End If
	If ModeNow >= 0 Then ModeHit shot : Exit Sub
	If ModeReady Then Exit Sub      'CrystalTarget_Hit starts it
	If shot > 5 Or shot = 1 Or NextCrystal < 0 Or Not CrystalsOn Then Exit Sub      'the hoist is no white arrow
	n = CLng(GetPlayerState("qual"))
	If HasBit(n, shot) Then Exit Sub
	n = n + CLng(2 ^ shot)
	PlayClip 2, "SFX_Pickaxe", 4, PickaxeVolume, 0
	If Bits(n) = 2 And CrystalsDone < 2 Then
		If Not StorySaid(2) Then            'Resonance can activate the first crystal before that
			StoryCallout 2, 300
		ElseIf CrystalsDone = 1 Then
			StoryCallout 4, 300
		End If
	End If
	If Bits(n) >= MODE_SHOTS Then
		SetPlayerState "qual", 0 : SetPlayerState "mode_ready", 1
	Else
		SetPlayerState "qual", n
	End If
	ArrowsShow
End Sub

Sub ModeStart(c)                'the fork holds the ball
	SetPlayerState "mode_ready", 0 : StartShown = -1
	ModeNow = c : ModeRunning = True
	ComboEnd = 0 : ComboLong = 0 : ComboLast = -1
	PlayClip 7, "SFX_ModeStart", 1, ModeStartVolume, 0
	If CrystalsDone = 0 Then CalloutOnce "VO_CrystalStart", 3200, 900
	If CrystalsDone = 1 Then StoryCallout 5, 900
	GameMessage ModeNames(c) & " CRYSTAL"
	ShowHold = ShowMs                                 'the light show, and the ball with it, waits for the miner to finish
	If ShowMs > 0 And CalloutsMs + 200 > ShowHold Then ShowHold = CalloutsMs + 200
	If ShowHold > MODE_HOLD_MOST Then ShowHold = MODE_HOLD_MOST
	MessageEnd = GameTime + ShowHold + 600
	ModeShow
	ShowStart c
End Sub

Sub ModeGo                      'the fork has let the ball go
	ForkSave
	If ModeNow = 1 Then ComboLong = 1 : ComboLast = 6 : ComboAt = GameTime : ComboEnd = GameTime + COMBO_MS
	ArrowsShow
End Sub

Sub ModeHit(shot)
	Dim n
	n = Progress(ModeNow)
	Select Case ModeNow
		Case 0
			If Not IsLow(shot) Then Exit Sub
			If HasBit(n, shot) Then Exit Sub
			SetPlayerState "prog0", n + CLng(2 ^ shot)
			ModePay 1
		Case 1
			If Not IsFlow(shot) Then Exit Sub
			If shot = ComboLast And GameTime - ComboAt < 1000 Then Exit Sub      'the same ball rolling back over the switch
			If GameTime <= ComboEnd Then ComboLong = ComboLong + 1 Else ComboLong = 1
			ComboLast = shot : ComboAt = GameTime : ComboEnd = GameTime + COMBO_MS
			If ComboLong = 1 Then ArrowsShow : Exit Sub
			SetPlayerState "prog1", n + 1
			ModePay ComboLong - 1
	End Select
	If ModePart >= 1 Then
		ModeDone
	Else
		ModeShow
		MidMode
	End If
End Sub

Sub ModePay(times)
	AddScore PTS_MODE * times
	PlayClip 7, "SFX_ModeShot", 1, ModeShotVolume, 0
End Sub

Function ModePart               'how much of the running tier is done, 0 to 1
	Select Case ModeNow
		Case 0 : ModePart = Bits(Progress(0)) / TEAL_SHOTS
		Case 1 : ModePart = Progress(1) / COMBOS_WANTED
	End Select
End Function

Sub ModeDone
	Dim c : c = ModeNow
	AddScore ModeBonus(c)
	GameMessage "CRYSTAL BONUS  " & ScoreString(WithX(ModeBonus(c)))
	SetPlayerState "prog" & c, 0
	ModeStop
	CrystalDone c
End Sub

Sub CrystalDone(ByVal c)        'the crystal is activated: 1X more
	PlayerAdd "tier" & c, 1 : ToyHit 121 + c
	GameMessageNext "PLAYFIELD " & PlayfieldX & "X"
	If OreState = 0 Then PlayClip 6, "SFX_Slam", 1, SlamVolume, 0          'else the ore cart slams when it has tipped
	ModeShow
	ModeFlash = GameTime + 2500 : ModeFlashCrystal = c
	CalloutDrop "VO_MidMode"
	c = PlayerAdd("modes_done", 1)
	If c <= 3 Then StoryCallout Array(0, 3, 6, 7)(c), 900
	If c = 2 Then ExtraBall        'the second crystal a player finishes
End Sub

' One callout at a shot in the second half of every mode, at random, and only once for a mode that goes on after a drain.
' A player never hears the same one twice in a game.
Const MODE_CLIPS = 9            'VO_MidMode
Sub MidMode
	Dim steps, made, said, i
	If CLng(GetPlayerState("mid" & ModeNow)) > Tier(ModeNow) Then Exit Sub
	steps = Array(TEAL_SHOTS, COMBOS_WANTED)(ModeNow)
	made = CLng(ModePart * steps)
	If made * 2 < steps Then Exit Sub
	If Rnd * (steps - made) >= 1 Then Exit Sub        'the same chance for every shot that is left, so the last one before the end makes sure of it
	SetPlayerState "mid" & ModeNow, Tier(ModeNow) + 1
	said = CLng(GetPlayerState("mids_said"))
	If said >= CLng(2 ^ MODE_CLIPS) - 1 Then said = 0
	Do
		i = Int(Rnd * MODE_CLIPS)
	Loop While HasBit(said, i)
	SetPlayerState "mids_said", said + CLng(2 ^ i)
	Callout "VO_MidMode", -(i + 1), 2300, 700
End Sub

Sub ModeStop                    'also when the ball is over, and after a tilt
	ShowStop
	ForkDrop
	If ModeNow >= 0 Then SpireLevel ModeSpires(ModeNow), 1
	If ModeFlash > 0 Then SpireLevel ModeSpires(ModeFlashCrystal), 1
	If SpiresFlash > 0 Then SpiresFlash = 0 : SpireLevel "L", 1 : SpireLevel "C", 1 : SpireLevel "R", 1
	ModeNow = -1 : ModeRunning = False : ModeFlash = 0 : ComboEnd = 0
	ModeShow
End Sub

Sub ModeShow                    'the multiplier, with the next X flashing while a crystal mode runs, the spire of the running mode, which fills up with its progress, and the arrows
	BonusShow
	If (ModeNow >= 0 Or (ResOn And Tier(2) = 0)) And PlayfieldX <= 3 Then BonusLights(PlayfieldX - 1).BlinkInterval = 250 : BonusLights(PlayfieldX - 1).State = 2
	If ModeNow >= 0 Then SpireLevel ModeSpires(ModeNow), 0.1 + 0.9 * ModePart
	ArrowsShow
End Sub

' The switchback: the left ramp, which the upper flipper shoots and which brings the ball back to it. The first one makes its arrow flash slowly in green, white when it has no other color. Every next one
' within LOOP_MS pays LOOP_PTS and makes it flash faster. From the LOOP_MAX-th on they all pay the same, the most. It stops when LOOP_MS pass
' without a loop, at the end of the ball, and in a cart run.
Const LOOP_MS = 4000            'the ball is back at the upper flipper about 1.6 s after the switch
Const LOOP_MAX = 5
Const LOOP_CLIPS = 0            'VO_Switchback clips, said at the LOOP_MAX-th: one more for every recording added to sounds/clips.toml
Dim LOOP_PTS, LOOP_BLINK, LoopN, LoopUntil
LOOP_PTS = Array(0, 0, 1000000, 2000000, 3000000, 5000000)    'for loop number 2 to 5, and the last one for every loop after that
LOOP_BLINK = Array(220, 450, 320, 210, 130, 100)               'how fast the arrow flashes after 1 to 5 loops, and more
LoopN = 0 : LoopUntil = 0
Function LoopStep : LoopStep = LoopN : If LoopN > LOOP_MAX Then LoopStep = LOOP_MAX
End Function
Sub LoopShot
	If Not BallLive Or RunOn Or LodeOn Then Exit Sub
	LoopTick
	LoopN = LoopN + 1 : LoopUntil = GameTime + LOOP_MS
	If GameTime >= GemSoundEnd Then PlayClip 10, "SFX_Switchback", 1, SwitchbackVolume, 0      'not over a gem's sound
	If LoopN >= 2 Then AddScore LOOP_PTS(LoopStep) : GameMessageNext "SWITCHBACK " & LoopN & "  " & ScoreString(WithX(LOOP_PTS(LoopStep)))
	If LoopN = LOOP_MAX And LOOP_CLIPS > 0 Then Callout "VO_Switchback", LOOP_CLIPS, 2500, 0
End Sub
Sub LoopTick : If LoopN > 0 And (GameTime > LoopUntil Or RunOn) Then LoopN = 0
End Sub

Const SPIRES_FLASH_MS = 3000     'all three spires, with the first piece of the story (CalloutTick)
Const SPIRES_WAIT_MS = 1000      'from the start of the callout until it gets to "these crystals"
Dim SpiresFlash : SpiresFlash = 0       'until when, 0 = not now
Sub SpiresTick
	Dim v, n : v = Abs(GameTime Mod 300 < 150)
	If GameTime >= SpiresFlash Or ShowAt > 0 Or ModeNow >= 0 Or LodeOn Then SpiresFlash = 0 : v = 1
	If ShowAt > 0 Or LodeOn Then Exit Sub           'they have the spires now
	If SpiresFlash > GameTime + SPIRES_FLASH_MS Then Exit Sub
	For Each n In ModeSpires : SpireLevel n, v : Next
	If v = 1 And ModeNow >= 0 Then ModeShow
End Sub

Sub ModesTick                   'twenty times a second while somebody plays
	If ModeFlash > 0 Then
		If GameTime < ModeFlash Then
			SpireLevel ModeSpires(ModeFlashCrystal), Abs(GameTime Mod 300 < 150)
		Else
			SpireLevel ModeSpires(ModeFlashCrystal), 1 : ModeFlash = 0
		End If
	End If
	If ForkSaveAt > 0 And GameTime >= ForkSaveAt Then ForkSaveAt = 0 : ForkSave
	If SpiresFlash > 0 Then SpiresTick
	ResShow
	CartCallDue
	GemsFlash
	ShowTick
	CheerTick
	RunTick
	LoopTick
	OreTick
	ArrowsShow
End Sub

' A crystal mode starts with a light show, while the fork holds the ball. First, in blue, the general illumination drops, and rings run from all the arrows
' and gems into the center crystal, which fills up. Then, in pink, the light goes over to the crystal of this mode: the center one empties, the other fills, and
' rings spread out from it. At the end everything flashes, and the ball comes out. It takes ShowMs, or as long as the miner talks. Resonance has a
' simpler one in violet, with rings out of the center crystal.
Const SHOW_GATHER = 0.4         'the first part, as a share of what comes before the flashes
Dim ShowHold, ShowGather        'how long the one of a crystal mode takes, and when its first part is over (0: it is, or there is none)
ShowHold = 2400 : ShowGather = 0
Dim ShowMs, ShowAt, ShowColor, ShowX, ShowY, ShowTint, ShowWant, ShowFlash
ShowMs = 2400 : ShowAt = 0      'ShowMs: how long it takes, 0 = no show. ShowAt: when it started, 0 = not now
ShowColor = Array(PINK, PINK, VIOLET) : ShowX = Array(142, 773, 376, 270, 325) : ShowY = Array(557, 296, 262, 1003, 850)
ShowTint = WHITE : ShowWant = 0 : ShowFlash = 720     'for 4, the cart run: its color and length
Const SHOW_FLASH = 720          'the flashes at the end
Const MINER_SHOW_MS = 1500      'the shorter one of the miner's multiball, in the colors of its jackpots, from the captive ball
Dim ShowFor, ShowWhich          'how long this one takes, and whose it is: a crystal, or 3 for the miner
ShowFor = 0 : ShowWhich = 0

Sub ShowStart(which)
	If ShowMs = 0 Then Exit Sub
	ShowAt = GameTime : GemFlashAt = 0
	ShowWhich = which : ShowFlash = SHOW_FLASH : ShowGather = 0
	If which < 2 Then ShowFor = ShowHold : ShowGather = SHOW_GATHER * (ShowFor - SHOW_FLASH)
	If which = 2 Then ShowFor = ShowMs
	If which = 3 Then ShowFor = MINER_SHOW_MS
	If which >= 4 Then ShowFor = ShowWant
	ShowPaint
	ShowTick
End Sub

Sub ShowPaint
	Dim i, c
	For i = 0 To 11
		If ShowWhich < 3 Then c = ShowColor(ShowWhich)
		If ShowGather > 0 Then c = BLUE
		If ShowWhich = 3 Then c = MinerColors(Abs(MinerGear(i) Or i = 9 Or i = 10))
		If ShowWhich >= 4 Then c = ShowTint
		ArrowPaint i, c : Arrows(i).BlinkInterval = 220
		If i < 6 Then ArrowColor GemLights(i).Name, c
		If i = 7 Then MinerPaint c
	Next
	If ShowWhich = 3 Then c = MinerColors(0)
	For i = 0 To 17 : ArrowColor CartLights(i).Name, c : CartLights(i).BlinkInterval = 220 : Next
End Sub

Sub ShowTick
	Dim t, i, pulse, ending, over, v
	If ShowAt = 0 Then Exit Sub
	t = GameTime - ShowAt
	If t >= ShowFor Then ShowStop : Exit Sub
	If ShowGather > 0 And t >= ShowGather Then ShowGather = 0 : ShowPaint
	ending = (t >= ShowFor - ShowFlash)
	If ending Then pulse = Abs((t - ShowFor + ShowFlash) Mod 240 < 120) Else pulse = (0.5 + 0.5 * Cos(6.28319 * t / 600)) ^ 3
	For i = 0 To 11 : ShowLight Arrows(i), t, ending, pulse : Next
	For i = 0 To 5 : ShowLight GemLights(i), t, ending, pulse : Next
	ScoopLED.State = ShotScoop.State
	For i = 0 To 2 : ShowLight MinerLights(i), t, ending, pulse : Next
	For i = 0 To 17 : ShowLight CartLights(i), t, ending, pulse : Next
	If ShowWhich = 3 Then GIState 0.35 + 0.35 * pulse : Exit Sub
	If ShowWhich = 4 Then GIState 0.08 + 0.3 * pulse : Exit Sub       'the lights go down for the cart run
	If PlayfieldX <= 3 And Not (ShowWhich = 2 And Tier(2) > 0) Then ShowLight BonusLights(PlayfieldX - 1), t, ending, pulse     'the X this crystal would light
	For i = 1 To 10 : CrystalLevel Crystals(i), pulse : Next       'not the ones in the shaft and in the cart: those have their own
	v = t / (ShowFor - SHOW_FLASH) : over = 0         'how full the crystal of this show is, and the center one before it gives its light away
	If ShowWhich < 2 Then
		If v < SHOW_GATHER Then over = v / SHOW_GATHER : v = 0.15 Else v = (v - SHOW_GATHER) / (1 - SHOW_GATHER) : over = 1 - v
	End If
	If ending Then v = pulse : over = 0
	For i = 0 To 2
		If i = ShowWhich Then
			SpireLevel ModeSpires(i), v
		ElseIf i = 2 And over > 0.15 Then
			SpireLevel ModeSpires(i), over
		Else
			SpireLevel ModeSpires(i), 0.15
		End If
	Next
	GIState 0.12 + 0.58 * pulse
End Sub

Sub ShowLight(l, t, ending, pulse)
	Dim d
	If ending Then l.State = pulse : Exit Sub
	If ShowGather > 0 Then                             'into the center crystal
		d = Sqr((l.X - ShowX(2)) ^ 2 + (l.Y - ShowY(2)) ^ 2)
		l.State = (0.5 + 0.5 * Cos(6.28319 * (t / 600 + d / 700))) ^ 3
		Exit Sub
	End If
	d = Sqr((l.X - ShowX(ShowWhich)) ^ 2 + (l.Y - ShowY(ShowWhich)) ^ 2)
	l.State = (0.5 + 0.5 * Cos(6.28319 * (t / 600 - d / 700))) ^ 3
End Sub

Sub ShowStop                    'everything back to how the game wants it
	Dim i
	If ShowAt = 0 Then Exit Sub
	ShowAt = 0 : ShowGather = 0
	For i = 1 To 10 : Crystals(i).BlendDisableLighting = CrystalRest(i) : Next
	OreShow
	If ShowWhich < 3 Then For i = 0 To 2 : SpireLevel ModeSpires(i), 1 : Next
	LampShown = -1              'the lantern sets the general illumination again
	ArrowsForget : GemsShow : CartsShow : ModeShow
End Sub

'*****************************************
'   Miner's multiball
'*****************************************
' Hits on the captive ball start a multiball with three balls: MINER_HITS the first time, and MINER_MORE more every time after that.
' They count during a crystal mode too, which then goes on in the multiball: a shot pays for both. They stay with the player from ball to ball (miner_hits, miner_done). The three dots behind the captive ball's
' arrow fill up with yellow, and the arrow flashes when one more hit is enough.
' Each large arrow pays one jackpot and goes dark: green at the three shots with the miner's gear, yellow at the others. When all six
' are made they light again, up to JACKPOT_ROUNDS times in one multiball, so no shot can be made over and over for points.
' GLF sends out the other two balls and saves all for MINER_SAVE_MS. The multiball ends when only one ball is left.
Const MINER_HITS = 4
Const MINER_MORE = 2
Const JACKPOT_ROUNDS = 2
Const MINER_SAVE_MS = 10000     'and a hidden 2 seconds on top
Const MINER_DIM = 0.1           'how bright a dot is that has only just started to fill
Dim MinerOn, MinerSaid, MinerColor, MinerMade, MinerRound      'MinerMade: a bit for each jackpot made in this round
MinerOn = False : MinerSaid = 0 : MinerColor = VIOLET : MinerMade = 0 : MinerRound = 1
Function MinerCounts : MinerCounts = ModesOn And BallLive And Not (MinerOn Or RushOn Or ResBusy Or RunOn Or LodeOn Or WellAwake) : End Function      'hits on the captive ball count
Function MinerPays(shot) : MinerPays = MinerOn And shot < 6 And MinerRound <= JACKPOT_ROUNDS And Not HasBit(MinerMade, shot) : End Function

Function MinerGear(shot) : MinerGear = (shot = 2 Or shot = 3 Or shot = 4) : End Function      'left ramp, upper loop, right orbit
Function MinerLeft : MinerLeft = MINER_HITS + MINER_MORE * CLng(GetPlayerState("miner_done")) - CLng(GetPlayerState("miner_hits")) : End Function

Sub MinerHit
	PlayerAdd "miner_hits", 1
	If MinerLeft > 0 Then PlayClip 2, "SFX_Pickaxe", 4, PickaxeVolume, 0 : ArrowsShow : Exit Sub
	SetPlayerState "miner_hits", 0 : PlayerAdd "miner_done", 1
	MinerOn = True : MinerMade = 0 : MinerRound = 1
	PlayClip 7, "SFX_ModeStart", 1, ModeStartVolume, 0
	Callout "VO_MinerBall", 1, 2000, 400
	DispatchPinEvent "vc_miner", Null
	ArrowsShow
	ShowStart 3
End Sub

Sub MinerPaint(c)               'yellow for the hits, the color of a light show, violet between games
	Dim l
	If c = MinerColor Then Exit Sub
	MinerColor = c
	For Each l In MinerLights : ArrowColor l.Name, c : Next
End Sub

Sub MinerShow(counts)            'the three dots fill up one after the other, and are full with one hit to go. Dark while hits do not count
	Dim i, full
	MinerPaint MinerColors(0)
	full = 3 * CLng(GetPlayerState("miner_hits")) / (MINER_HITS - 1 + MINER_MORE * CLng(GetPlayerState("miner_done")))
	For i = 0 To 2
		If Not counts Or full <= i Then
			MinerLights(i).State = 0
		ElseIf full >= i + 1 Then
			MinerLights(i).State = 1
		Else
			MinerLights(i).State = MINER_DIM + (1 - MINER_DIM) * (full - i)
		End If
	Next
End Sub

Sub MinerJackpot(shot)
	If Not MinerPays(shot) Then Exit Sub
	AddScore PTS_JACKPOT * (1 + Abs(MinerGear(shot))) : ToyHit 125
	MinerMade = MinerMade + CLng(2 ^ shot)
	If Bits(MinerMade) = 6 Then MinerRound = MinerRound + 1 : MinerMade = 0
	ArrowsShow
	PlayClip 9, "SFX_Jackpot", 1, JackpotVolume, 0
	If MinerGear(shot) Then JackpotSay 5 Else JackpotSay 4          'clip 5 is about the gold, and only for green
End Sub

Sub JackpotSay(n)               'one of the first n clips, never the same twice in a row
	Dim i
	If CalloutQueue <> "" Or GameTime < CalloutEnd + 300 Then Exit Sub        'somebody is talking
	Do
		i = 1 + Int(Rnd * n)
	Loop While i = MinerSaid
	MinerSaid = i
	If i = 5 Then Callout "VO_Jackpot", -i, 1900, 250 Else Callout "VO_Jackpot", -i, 1100, 250
End Sub

Function OnMinerEnded(args) : MinerOn = False : ArrowsShow : End Function

'*****************************************
'   The arrows
'*****************************************
' ArrowsShow decides what every arrow looks like, so nothing else should touch them during a game. An arrow can take turns between
' up to three colors, each with its own meaning: white towards a crystal mode, blue and pink for a crystal, amber at the two spinner
' lanes when the lantern is out or the center crystal needs more light, and the color of a full cart at the hoist, flashing fast. In the miner's multiball there is no white,
' and an arrow is lit until its jackpot is made. The captive ball's gem insert flashes when one more hit starts it. In a cart run only its shot is lit.
' The skill shots of a new ball come before all of that, in cyan.
' The lamp over the center crystal's target goes with its arrow. The Mana Well has no arrow: the lamp over the magnet stands in for it.
Dim Arrows, ArrowOne(11), ArrowTwo(11), ArrowThree(11), ArrowHow(11), ArrowRate(11)       'up to three colors that take turns (or the same ones), and 0 off, 1 on, 2 flashing, 3 flashing fast
Arrows = Array(ShotLeftOrbit, ShotHoist, ShotLeftRamp, ShotUpperLoop, ShotRightOrbit, ShotRightLane, ShotScoop, _
	ShotCaptive, ShotKicker, ShotWheelL, ShotWheelR, MagnetLED)
ArrowsForget

Sub ArrowsForget                'something else has changed the lights: set them all again next time
	Dim i : For i = 0 To 11 : ArrowHow(i) = -1 : Next
End Sub

Sub ArrowsRest                  'for the light show between games
	Dim i
	For i = 0 To 11
		If i < 7 Then ArrowPaint i, TEAL Else ArrowPaint i, VIOLET
	Next
	MinerPaint VIOLET
	ArrowsForget
End Sub

Sub ArrowPaint(i, c)
	If i < 11 And i <> 8 Then ArrowColor Arrows(i).Name, c
	If i = 8 Then ShotKicker.Color = c : ShotKicker.ColorFull = c        'a hidden light, no insert
	If i = 11 Then LedColor MagnetLED, Array(MagnetLED_Floor, MagnetLED_Lens), c
	If i = 6 Then LedColor ScoopLED, Array(ScoopLED_Floor, ScoopLED_Fixed), c
End Sub

Sub LedColor(l, glow, c)
	Dim p
	l.Color = c : l.ColorFull = c
	For Each p In glow : p.Color = c : Next
End Sub

Dim ArrowSlot(2), ArrowSlots
Sub ArrowAdd(c)                 'one more color for this arrow to take turns with
	Dim k
	For k = 0 To ArrowSlots - 1 : If ArrowSlot(k) = c Then Exit Sub
	Next
	If ArrowSlots < 3 Then ArrowSlot(ArrowSlots) = c : ArrowSlots = ArrowSlots + 1
End Sub

Sub ArrowsShow
	Dim i, c, g, one, two, three, how, free, made, n, live, wait, light, crystal, crystalgo, hoist, rate
	If ShowAt > 0 Or LodeOn Then Exit Sub
	live = BallLive : free = ModesOn And Not ModeRunning
	wait = LampOut And Not ModeRunning
	light = ResWantsLight : crystalgo = ResReady Or (ResOn And ResLight) Or ModeCalls
	made = CLng(GetPlayerState("qual"))
	If ModeNow >= 0 Then n = Progress(ModeNow)
	hoist = False
	If HoistOpen Then hoist = (HoistCart >= 0)
	For i = 0 To 11
		ArrowSlots = 0 : how = 0 : crystal = False
		Select Case ModeNow
			Case 0 : If IsLow(i) Then If Not HasBit(n, i) Then crystal = True : how = 1
			Case 1
				If IsFlow(i) Then
					crystal = True : how = 1
					If GameTime < ComboEnd Then how = 2
					If GameTime < ComboEnd And GameTime > ComboEnd - 2500 Then how = 3
				End If
			Case Else
				If free And Not ModeReady And i < 6 And i <> 1 And NextCrystal >= 0 And CrystalsOn Then
					If Not HasBit(made, i) Then ArrowAdd WHITE : how = 1
				End If
		End Select
		If i = 6 And crystalgo Then crystal = True : how = 2
		If crystal Then ArrowAdd BLUE : ArrowAdd PINK
		If MinerOn And i < 6 Then
			If ArrowSlots = 1 And ArrowSlot(0) = WHITE Then ArrowSlots = 0 : how = 0
			If MinerPays(i) Then
				ArrowAdd MinerColors(Abs(MinerGear(i)))
				If how = 0 Then how = 1
			End If
		End If
		If light And (i = 0 Or i = 4) Then
			ArrowAdd AMBER : If how = 0 Then how = 2
		End If
		If wait And (i = 0 Or i = 4) Then ArrowSlots = 0 : ArrowAdd AMBER : how = 2
		If i = 1 And hoist Then
			ArrowAdd GemColors(HoistCart)       'only the one that goes next
			how = 3
		End If
		If i = 7 And how = 0 And MinerCounts Then If MinerLeft = 1 Then ArrowAdd MinerColors(0) : how = 2
		g = GemSpotOf(i)
		If g >= 6 And live Then          'a gem at the captive ball or the ore cart
			If GemN(g) > 0 Then
				ArrowAdd GemColors(GemColor(g))
				If how = 0 Then how = 1
			End If
		End If
		rate = 220
		If i = 2 And LoopN > 0 Then         'the switchback, at the left ramp: green, so it is never taken for a white arrow
			If ArrowSlots = 1 And ArrowSlot(0) = WHITE Then ArrowSlots = 0
			ArrowAdd GREEN
			If how < 2 Then how = 2
			rate = LOOP_BLINK(LoopStep)
		End If
		If RunOn Then
			ArrowSlots = 0 : how = 0
			If i = RunShot Then ArrowAdd GemColors(RunCart) : how = 3
		End If
		If i = 9 Or i = 10 Then              'the ore cart holds a load: both wheels flash white, and stay lit when they are hit, until it has tipped
			If OreState = 1 Or OreState = 2 Then
				ArrowSlots = 0 : ArrowAdd WHITE : how = 1
			ElseIf OreLoaded Then
				ArrowSlots = 0 : ArrowAdd WHITE : how = 3
				If HasBit(OreMask, i - 9) Then how = 1
			End If
		End If
		If i = 6 And WellAwake Then          'the Mana Well is awake: the center crystal's target starts the finale
			If WellCalls And GameTime < WellUntil Then ArrowSlots = 0 : ArrowAdd GemColors(0) : ArrowAdd GemColors(1) : ArrowAdd GemColors(2) : how = 3
		End If
		If (SkillOn And IsSkill(i)) Or (GameTime < SkillFlash And (i < 6 Or IsSkill(i))) Then ArrowSlots = 0 : ArrowAdd CYAN : how = 3
		If ArrowSlots = 0 Then ArrowAdd WHITE : how = 0
		one = ArrowSlot(0) : two = one : three = one
		If ArrowSlots > 1 Then two = ArrowSlot(1) : three = two
		If ArrowSlots > 2 Then three = ArrowSlot(2)
		If Not live Then how = 0
		If how <> ArrowHow(i) Or one <> ArrowOne(i) Or two <> ArrowTwo(i) Or three <> ArrowThree(i) Or rate <> ArrowRate(i) Then
			ArrowHow(i) = how : ArrowOne(i) = one : ArrowTwo(i) = two : ArrowThree(i) = three : ArrowRate(i) = rate
			If how > 0 Then ArrowPaint i, one
			If how = 3 Then Arrows(i).BlinkInterval = 90 Else Arrows(i).BlinkInterval = rate
			If how = 3 Then Arrows(i).State = 2 Else Arrows(i).State = how
			If i = 6 Then ScoopLED.BlinkInterval = 220 : ScoopLED.State = how
		End If
		If one <> two And how > 0 Then
			If two = three Then c = 2 Else c = 3
			ArrowPaint i, Array(one, two, three)(Int(GameTime / 350) Mod c)
		End If
	Next
	MinerShow MinerCounts
End Sub

'*****************************************
'   The vein: the crack from the headframe to the Mana Well
'*****************************************
' The crack in the rock is a slot in the playfield, filled with clear resin and printed over: it can't be seen until Vein1 (at the headframe)
' to Vein12 (at the well) light it from below (art/playfield/vein.py). It never asks for a shot and never stands still: energy moves in it.
'   a full cart starts its run     one pulse in the cart's color, from the headframe into the well, which flares up
'   the Mother Lode is ready       a slow trickle into the well, and a fast one in all three gem colors while the well is awake
'   the finale                     out of the well instead, for the first time: with the burst (LodeRings), in the fourth phase and in the overload
Const VEIN_PULSE_MS = 1100       'how long a pulse takes to the well
Const VEIN_TAIL = 3.5            'how many lights long its tail is
Const VEIN_WAIT_MS = 350         'the light show that comes with it starts first
Const VEIN_FLARE_MS = 450        'the well, when a pulse gets there
Const VEIN_TRICKLE = 0.65        'how bright the trickle is
Dim VeinAt, VeinTint, VeinShown, VeinFlare, VeinReady     'VeinAt: when the pulse starts, 0 = none. VeinShown: the color it has now. VeinReady comes from WellTick
VeinAt = 0 : VeinShown = -1 : VeinFlare = 0 : VeinReady = False
Vein1.TimerInterval = 20 : Vein1.TimerEnabled = True

Sub VeinPulse(c, wait)
	VeinTint = c : VeinAt = GameTime + wait
End Sub

Sub VeinColor(c)
	Dim l
	If VeinShown = c Then Exit Sub
	VeinShown = c
	For Each l In VeinLights : ArrowColor l.Name, c : Next
End Sub

Sub VeinStop : VeinAt = 0 : VeinFlare = 0 : VeinReady = False : SetLights VeinLights, 0 : End Sub

Sub VeinFlow(ms, long_, bright, dir)      'waves, one every long_ lights. dir: 1 into the well, -1 out of it
	Dim i
	For i = 0 To 11 : VeinLights(i).State = bright * (0.5 + 0.5 * Cos(6.28319 * (dir * i / long_ - GameTime / ms))) ^ 3 : Next
End Sub

Sub Vein1_Timer
	Dim i, head, b
	If AttractTimer.Enabled Then VeinColor VEIN_VIOLET : Exit Sub       'the light show has it
	If PowerOff Then VeinAt = 0 : Exit Sub                              'it goes dark with the table
	If LodeOn Then
		VeinAt = 0
		If LodeStage < 1 Then VeinColor VEIN_VIOLET : Exit Sub          'LodeSuck and LodeRings have every insert
		If LodeStage < 4 Then SetLights VeinLights, 0 : Exit Sub
		head = -2 - Int(GameTime / 100)                                 'all three gem colors, moving out with the waves
		If VeinShown <> head Then
			VeinShown = head
			For i = 0 To 11 : ArrowColor VeinLights(i).Name, GemColors(Int(GameTime / 400 + i / 4) Mod 3) : Next
		End If
		VeinFlow 520, 5, 1, -1
		Exit Sub
	End If
	If VeinAt > 0 And GameTime >= VeinAt Then
		VeinColor VeinTint
		head = (GameTime - VeinAt) / VEIN_PULSE_MS * 12
		If VeinFlare = 0 And head >= 11 Then VeinFlare = GameTime + VEIN_FLARE_MS
		For i = 0 To 11
			b = head - i
			If b < 0 Then b = 1 + b Else b = 1 - b / VEIN_TAIL
			If b < 0 Then b = 0
			VeinLights(i).State = b
		Next
		If head > 12 + VEIN_TAIL Then VeinAt = 0 : VeinFlare = 0
		Exit Sub
	End If
	If Not BallLive Then
		SetLights VeinLights, 0
	ElseIf WellAwake Then
		VeinColor GemColors(Int(GameTime / 500) Mod 3)
		VeinFlow 500, 6, 1, 1
	ElseIf VeinReady Then
		VeinColor VEIN_VIOLET
		VeinFlow 1700, 8, VEIN_TRICKLE, 1
	Else
		SetLights VeinLights, 0
	End If
End Sub

'*****************************************
'   The Mother Lode: the finale at the Mana Well
'*****************************************
' A player can start it once each cart has been full once (carts_filled) and LODE_CRYSTALS crystals are activated: WellReady. The
' bolts of the well pulse once it is ready. It takes two steps, so that nobody starts it
' by accident: all four bolts wake the well (WellAwake), and then the center crystal's target has to be shot within WAKE_MS. Otherwise the well goes
' back to sleep, and the four bolts wake it again. It can't start during a crystal mode, a cart run or a multiball.
'   the start     every light runs into the well and goes out, dark for a moment, and then it bursts: the lantern is full, three balls
'   phases 1-4    LODE_PHASE_MS each: the left third of the shots, the middle, the right, then all of them. A lit shot always holds
'                 LodeSize gems (2 to 4, by the gems the player has collected in the game), each PTS_LODE. The rest is dark. Balls are saved
'   overload      the general illumination is brighter than ever and flickers. Then the table goes dark from the back to the flippers;
'                 what is still lit still pays. The lantern and the flippers go last, and the balls drain
' That is the end of the game for this player (lode_done), whichever ball it was; the balls they did not use pay PTS_BALL_LEFT each.
' Shots have the numbers of ModeShot. While LodeOn, LodeTick has every light on the table, and nothing else should touch them.
Const LODE_CRYSTALS = 2
Const LODE_MORE = 40             'gems in the game for 3 at every shot
Const LODE_MOST = 60             'and for 4
Const WAKE_MS = 15000            'from the end of the well's big throw
Const WAKE_GRACE_MS = 1000
Const LODE_SUCK_MS = 2200        'the light runs into the well
Const LODE_DARK_MS = 3000        'then nothing, until the burst
Const LODE_GO_MS = 4600          'and the first phase
Const LODE_PHASE_MS = 15000
Const LODE_GRACE_MS = 700        'a shot of the phase before still counts
Const LODE_GLOW_MS = 8000        'overload: bright and flickering
Const LODE_FADE_MS = 6500        'then going dark
Const LODE_BOOST = 1.7           'how much brighter than usual
Const LODE_STUCK_MS = 12000      'a ball that is still somewhere this long after the flippers went is taken to the drain
Dim LodeDeadAt
Dim LodeOn, LodeOver, LodeDead, LodeAt, LodeStage, LodeSince, LodeSize, LodeWon, LodeLeft, LodeStep, LodeHitAt(11), LodeZone, LodeCrystalZone, LodeSpotZone
Dim WellAwake, WellUntil
LodeOn = False : LodeOver = False : LodeDead = False : LodeStage = -1 : LodeSize = 2 : LodeWon = 0 : LodeLeft = 0 : LodeStep = -1       'LodeStage: -1 the start, 0 the burst, 1 to 4 the phases, 5 overload
WellAwake = False : WellUntil = 0
LodeZone = Array(1, 1, 2, 2, 2, 3, 2, 1, 2, 3, 3, 3)               'which third each shot is in: 1 left, 2 middle, 3 right
LodeCrystalZone = Array(2, 3, 3, 3, 1, 3, 1, 3, 1, 1, 3, 1)       'the same for Crystals
LodeSpotZone = Array(1, 3, 3, 1, 2, 2, 2, 0, 0)                    'and for SpotLights; 0 stays on: the flippers

Function CrystalsDone
	Dim c : CrystalsDone = 0
	For c = 0 To 2 : If Tier(c) >= 1 Then CrystalsDone = CrystalsDone + 1
	Next
End Function
Function WellReady
	WellReady = False
	If CLng(GetPlayerState("lode_done")) > 0 Then Exit Function
	WellReady = (CLng(GetPlayerState("carts_filled")) = 7 And CrystalsDone >= LODE_CRYSTALS)
End Function
Function LodeMayStart : LodeMayStart = BallLive And Not (LodeOn Or ModeRunning Or RunOn Or MinerOn Or RushOn Or ResBusy) : End Function
Function WellCalls : WellCalls = WellAwake And LodeMayStart : End Function      'the target of the center crystal starts it
Function LodeSaveMs : LodeSaveMs = LODE_GO_MS - LODE_DARK_MS + 4 * LODE_PHASE_MS + LODE_GLOW_MS + LODE_FADE_MS - 2500 : End Function      'balls are saved until just before the flippers go

Sub WellWake                    'the fourth bolt. ManaEnd starts the clock, when the big throw is over
	WellAwake = True : WellUntil = GameTime + 60000
	CalloutDrop "VO_WellReady" : CalloutDrop "VO_LastBall"
	Callout "VO_WellAwake", 1, 4300, 500
End Sub

Sub WellTick                    'twenty times a second: the bolts and the swirl
	Dim i, s, ready
	If WellAwake And GameTime > WellUntil + WAKE_GRACE_MS Then WellAwake = False
	If PowerOff Or Not BallLive Then Exit Sub
	ready = WellReady : VeinReady = ready
	If ready And LodeMayStart And MusicLive And Not WellAwake Then
		If CLng(GetPlayerState("said_VO_WellReady")) = 0 Then
			SetPlayerState "ready_ball", GetPlayerState("balls_started")
			CalloutOnce "VO_WellReady", 2600, 600
		ElseIf CLng(GetPlayerState("ball")) >= glf_game.BallsPerGame And CLng(GetPlayerState("extra_balls")) = 0 And CLng(GetPlayerState("balls_started")) > CLng(GetPlayerState("ready_ball")) Then
			CalloutOnce "VO_LastBall", 3700, 1500
		End If
	End If
	If Not ManaBig Then
		If Not AnvilMagnetTimer.Enabled Then ManaWell.State = ManaIdle
		If VeinFlare > GameTime Then ManaWell.State = 1
		s = 0
		If ready Then s = 0.05 + 0.45 * (0.5 + 0.5 * Sin(GameTime * 0.005))
		If WellAwake Then s = Abs(GameTime Mod 240 < 120)
		For i = 0 To 3
			If HasBit(ManaMask, i) Then ManaLights(i).State = 1 Else ManaLights(i).State = s
		Next
	End If
End Sub

Sub LodeStart                   'the target of the center crystal, while the well is awake
	Dim i
	WellAwake = False
	ShowStop
	SetPlayerState "lode_done", 1
	LodeOn = True : LodeDead = False : LodeStage = -1 : LodeAt = GameTime : LodeWon = 0 : LodeStep = -1 : LodeSince = GameTime
	LodeSize = 2
	If CLng(GetPlayerState("gems_game")) >= LODE_MORE Then LodeSize = 3
	If CLng(GetPlayerState("gems_game")) >= LODE_MOST Then LodeSize = 4
	For i = 0 To 11 : LodeHitAt(i) = 0 : Next
	GemFlashAt = 0 : GemNew = 0 : CheerAt = 0 : LoopN = 0 : CalloutQueue = "" : MessageQueue = "" : GameMessage ""
	If ManaBig Then ManaEnd
	SaveOver : DispatchPinEvent "vc_lode_begin", Null         'its own ball save takes over; two at once would both send the same ball back
	MusicRest = True
	PlayClip 7, "SFX_ModeStart", 1, ModeStartVolume, 0
End Sub

Sub LodeTick
	Dim t, p
	t = GameTime - LodeAt
	If t < LODE_DARK_MS Then LodeSuck t : Exit Sub
	If LodeStage < 0 Then LodeBurst
	If t < LODE_GO_MS Then LodeRings t - LODE_DARK_MS : Exit Sub
	t = t - LODE_GO_MS
	p = Int(t / LODE_PHASE_MS) + 1 : If p > 5 Then p = 5
	If p <> LodeStage Then LodeNext p
	LodePaint
	If p = 5 Then LodeOverload t - 4 * LODE_PHASE_MS
End Sub

Function LodeFar(l) : LodeFar = Sqr((l.X - ManaWell.X) ^ 2 + (l.Y - ManaWell.Y) ^ 2) : End Function

Sub LodeRoom(level)             'spires, crystals, mine lamps, lantern and the general illumination, all at once
	Dim i
	GIState level
	SetLights SpotLights, level
	SpireLevel "L", level : SpireLevel "C", level : SpireLevel "R", level
	For i = 0 To 11 : CrystalLevel Crystals(i), level : Next
	SetLights OreGlows, 0
	CaveGlow.State = level : LampGlass.State = level : LampFlame.State = level
	LampFlame_Lit.Color = RGB(255, 255, 255)
End Sub

Sub LodeSuck(t)                 'the light runs into the well, the farthest first
	Dim l, q, d, b
	q = t / LODE_SUCK_MS : If q > 1 Then q = 1
	LodeRoom 0.7 * (1 - q)
	For Each l In LodeItems
		d = LodeFar(l)
		b = (1.25 * (1 - q) - d / 1100) * 5
		If b > 1 Then b = 1
		If b < 0 Or q = 1 Then b = 0
		l.State = b * (0.25 + 0.75 * (0.5 + 0.5 * Cos(6.28319 * (t / 420 + d / 330))) ^ 2)
	Next
	ScoopLED.State = ShotScoop.State
	If q = 1 Then b = 0 Else b = 0.3 + 0.7 * q
	ManaWell.State = b : SetLights ManaLights, b : MagnetGlow.State = b * 0.8
	StrikerGlow.State = 0
End Sub

Sub LodeBurst
	Dim i
	LodeStage = 0 : ToyHit 124
	SetPlayerState "lamp", 1 : SetPlayerState "lamp_out", 0
	DispatchPinEvent "vc_lode", Null
	PlayClip 6, "SFX_Slam", 1, SlamVolume, 0
	PlayClip 0, "SFX_Zap", 9, ZapVolume, 0
	PlayClip 1, "SFX_Rockslide", 3, RockslideVolume, 0
	GameMessage "MOTHER LODE"
	Callout "VO_Lode", 1, 2900, 300
	For i = 0 To 11 : ArrowPaint i, GemColors(i Mod 3) : Next
	GemsMixed : CartsPaint : MinerPaint GemColors(1)
	LodeBoost LODE_BOOST
	MagnetGlow.State = 1
End Sub

Sub LodeRings(t)                'the burst: rings out from the well
	Dim l, d
	LodeRoom 1
	For Each l In LodeItems
		d = LodeFar(l)
		If d > t * 2 Then l.State = 0 Else l.State = (0.5 + 0.5 * Cos(6.28319 * (t / 260 - d / 420))) ^ 2
	Next
	ScoopLED.State = ShotScoop.State
	ManaWell.State = 1 : SetLights ManaLights, 1
	LampFlame_Lit.Opacity = 100 + 2 * LAMP_FLARE : LampGlass_Lit.Opacity = LampFlame_Lit.Opacity
End Sub

Sub LodeNext(p)
	LodeStage = p : LodeSince = GameTime
	If p = 1 Then MusicRest = False : LodeBoost 1 : MagnetGlow.State = 0 Else PlayClip 6, "SFX_Slam", 1, SlamVolume, 0
	If p = 4 Then Callout "VO_LodeAll", 1, 2400, 200
	If p = 5 Then Callout "VO_Overload", 1, 3000, 200 : LodeBoost LODE_BOOST
End Sub

Function LodeLit(shot)          'does this shot hold gems now
	LodeLit = False
	Select Case LodeStage
		Case 1, 2, 3 : LodeLit = (LodeZone(shot) = LodeStage)
		Case 4 : LodeLit = True
		Case 5
			LodeLit = True
			If PowerOff Then LodeLit = (GameTime < PowerAt(BandOf(Arrows(shot).Y)) + POWER_STUTTER)
	End Select
End Function

Sub LodeShot(shot)
	Dim ok, wait
	If LodeStage < 1 Then Exit Sub
	ok = LodeLit(shot)
	If LodeStage < 4 And GameTime - LodeSince < LODE_GRACE_MS Then If LodeZone(shot) = LodeStage - 1 Then ok = True
	If Not ok Then Exit Sub
	If shot = 11 Then wait = 1500 Else wait = 400               'the magnet rattles a ball between the well's targets
	If LodeHitAt(shot) > 0 And GameTime < LodeHitAt(shot) + wait Then Exit Sub
	LodeHitAt(shot) = GameTime
	AddScore PTS_LODE * LodeSize
	LodeWon = LodeWon + WithX(PTS_LODE * LodeSize)
	PlayerAdd "gems_ball", LodeSize : ToyHit 131 : ToyHit 132 : ToyHit 133
	PlayClip 7, "SFX_Gem", 3, GemVolume, AudioPan(Arrows(shot))        'all three colors
End Sub

Sub LodePaint
	Dim i, k, new_, lit, pulse, everything, one, two, z
	k = Int(GameTime / 100) : new_ = (k <> LodeStep) : LodeStep = k
	pulse = 0.5 + 0.5 * Sin(GameTime * 0.012)
	For i = 0 To 11                                             'the shots: all three gem colors, never still, white for a moment when hit
		If Not LodeLit(i) Then
			If Arrows(i).State <> 0 Then Arrows(i).State = 0
			If i < 6 Then GemLights(i).State = 0
		Else
			one = GemColors((k + i) Mod 3) : two = GemColors((k + i + 1) Mod 3)
			If LodeHitAt(i) > 0 And GameTime < LodeHitAt(i) + 250 Then one = WHITE : two = WHITE
			If new_ Then ArrowPaint i, one : If i < 6 Then ArrowColor GemLights(i).Name, two
			Arrows(i).State = Abs((k + i) Mod 4 > 0)
			If i < 6 Then GemLights(i).State = Abs((k + i) Mod 4 <> 2)
		End If
	Next
	ScoopLED.State = ShotScoop.State
	LampGlass.State = 1 : LampFlame.State = 0.8 + 0.2 * Rnd
	If LodeDead Then LampGlass.State = 0 : LampFlame.State = 0
	LampFlame_Lit.Opacity = 100 + LAMP_FLARE * (0.7 + 0.3 * pulse) : LampGlass_Lit.Opacity = LampFlame_Lit.Opacity
	If PowerOff Then Exit Sub                                   'PowerDown has the rest: it is going dark
	everything = (LodeStage >= 4)
	For i = 0 To 17 : CartLights(i).State = Abs(everything And (k + i) Mod 3 = 0) : Next
	If everything Then
		BonusShow
	Else
		SetLights BonusLights, 0
	End If
	SetLights LaneLights, 0 : SetLights DigLights, 0 : SetLights MinerLights, 0 : LampDark.State = 0
	lit = LodeLit(11)
	For i = 0 To 3 : ManaLights(i).State = Abs(lit And (k Mod 4) <> i) : Next
	If Not AnvilMagnetTimer.Enabled Then ManaWell.State = 0.3 + 0.7 * Abs(lit)
	StrikerGlow.State = Abs(LodeLit(8)) * pulse
	For i = 0 To 2
		If everything Or i + 1 = LodeStage Then z = 0.45 + 0.55 * pulse Else z = 0.06
		SpireLevel Array("L", "C", "R")(i), z
	Next
	For i = 0 To 11
		If everything Or LodeCrystalZone(i) = LodeStage Then CrystalLevel Crystals(i), 0.3 + 0.7 * pulse Else CrystalLevel Crystals(i), 0.03
	Next
	CaveGlow.State = Abs(everything Or LodeStage = 2)
	For i = 0 To 8
		If everything Or LodeSpotZone(i) = LodeStage Then
			SpotLights(i).State = 1
		ElseIf LodeSpotZone(i) = 0 Then
			SpotLights(i).State = 0.6
		Else
			SpotLights(i).State = 0.05
		End If
	Next
	If LodeStage < 4 Then GIState 0.12
	If LodeStage = 4 Then GIState 0.55 + 0.3 * pulse
End Sub

Sub LodeOverload(t)
	Dim g
	If t < LODE_GLOW_MS Then                                    'brighter than ever, and stuttering more and more
		g = 1 : If Rnd < 0.55 * t / LODE_GLOW_MS Then g = 0.15 + 0.6 * Rnd
		GIState g
		If g < 1 Then SetLights SpotLights, g
		Exit Sub
	End If
	If Not PowerOff Then MusicRest = True : PowerDown LODE_FADE_MS
	If LodeDead Then LodeSweep : Exit Sub
	If t < LODE_GLOW_MS + LODE_FADE_MS Then Exit Sub
	LodeDead = True : LodeDeadAt = GameTime                                             'the lantern, the flippers and the coils: every ball drains
	glf_flippers("left").Disable : glf_flippers("right").Disable
	CoilsOff 1
	PlayClip 6, "SFX_Slam", 1, SlamVolume, 0
End Sub

Sub LodeSweep                   'without flippers nothing frees a ball that got stuck, and the game would never end
	Dim b
	If GameTime < LodeDeadAt + LODE_STUCK_MS Then Exit Sub
	LodeDeadAt = GameTime - LODE_STUCK_MS + 4000               'the next look
	For Each b In GetBalls
		If b.ID <> NewtonBall.ID And b.ID <> CaptiveBall.ID And Not (b.X > 740 And b.X < 872 And b.Y > 1800) Then       'not one in the trough
			If b.X > 872 And b.Y > 1000 Then AutoPlunge b : Exit Sub        'one at the plunger is shot out: taken away from there, its switch would stay on, and GLF would never send a ball again
			b.X = 527 : b.Y = 1990 : b.Z = 25 : b.VelX = 0 : b.VelY = 8 : b.VelZ = 0
			Exit Sub
		End If
	Next
	glf_BIP = 1 : DispatchRelayPinEvent "ball_drain", 1        'they are all back, but GLF has lost count
End Sub

Sub LodeBoost(f)                'the general illumination, times f
	GIWarm_Bulbs.Opacity = 100 * f : GIWarm_Fixed.Opacity = 80 * f : GIWarm_Floor.Opacity = 62 * f : GIWarm_Tube.Opacity = 22.4 * f : Plastics_Glow.Opacity = 95 * f
	GIViolet_Bulbs.Opacity = 100 * f : GIViolet_Fixed.Opacity = 80 * f : GIViolet_Floor.Opacity = 62 * f : GIViolet_Tube.Opacity = 8.6 * f
End Sub

Sub LodeStop                    'the ball is over, or tilted
	WellAwake = False
	If Not LodeOn Then Exit Sub
	LodeOn = False : LodeOver = True
	LodeBoost 1 : ArrowsForget : LampShown = -1
	LodeLeft = glf_game.BallsPerGame - CLng(GetPlayerState("ball")) + CLng(GetPlayerState("extra_balls"))
	If LodeLeft < 0 Then LodeLeft = 0
	SetPlayerState "extra_balls", 0
End Sub

Sub LodeRestore                 'after it, when the lights come back: everything it changed
	LodeOver = False : LodeStage = -1
	LodeBoost 1
	CrystalsRest
	ManaMask = 0 : SetLights ManaLights, 0 : MagnetGlow.State = 0 : VeinStop
	StrikerGlow.State = 0 : ShotKicker.State = 0
	LampShown = -1 : ArrowsForget
End Sub

' GLF has just picked who plays next. A player whose mine has closed is passed over, and when nobody is left the game ends.
Sub PlayersOver
	Dim i, n, me_, who
	If Not glf_gameStarted Or IsNull(glf_currentPlayer) Then Exit Sub
	If CLng(GetPlayerState("lode_done")) = 0 Then Exit Sub
	If CLng(GetPlayerState("ball")) > glf_game.BallsPerGame Then Exit Sub      'GLF is ending the game already
	n = UBound(glf_playerState.Keys()) + 1
	me_ = CLng(Mid(glf_currentPlayer, 8)) - 1
	For i = 1 To n - 1
		who = (me_ + i) Mod n
		If CLng(GetPlayerStateForPlayer(who, "lode_done")) = 0 And CLng(GetPlayerStateForPlayer(who, "ball")) <= glf_game.BallsPerGame Then
			glf_currentPlayer = "PLAYER " & (who + 1)
			Exit Sub
		End If
	Next
	RemoveDelay "end_of_ball_delay"            'as GLF does it
	DispatchPinEvent "game_will_end", Null
	DispatchQueuePinEvent "game_ending", Null
End Sub

Dim LodeItems(), LodeCount : LodeCount = 0       'every insert, for the light that runs into the well and out of it
Sub LodeAdd(group)
	Dim l
	For Each l In group : ReDim Preserve LodeItems(LodeCount) : Set LodeItems(LodeCount) = l : LodeCount = LodeCount + 1 : Next
End Sub
LodeAdd Arrows : LodeAdd GemLights : LodeAdd CartLights : LodeAdd BonusLights : LodeAdd LaneLights : LodeAdd DigLights
LodeAdd MinerLights : LodeAdd VeinLights

'*****************************************
'   The end of a ball
'*****************************************
' After a drain the panel goes through these steps, and GLF waits with the next ball (or the end of the game) until it is done:
'   1 BALL 1 OVER | 2 the gems of this ball | 3 the carts that shipped in it | 4 the playfield multiplier
'   5 the bonus counts down into the score | 6 TOTAL SCORE, or FINAL SCORE after the last ball | 7 SHOOT AGAIN with an extra ball
' After the finale step 1 is what it paid, and step 3 is followed by the balls that player had left. Holding both flippers skips to step 6. A tilt loses the bonus, and the steps with it.
Dim BallEndShow
BallEndShow = True              'the ball tests switch it off: the bonus is added at once then
Const END_COUNT = 1200          'how long the bonus takes to count down, in milliseconds
Const END_TOTAL = 1500          'how long TOTAL SCORE stays, and FINAL SCORE after the last ball
Const END_FINAL = 2000
Const END_LAST = 700            'the last lights go out this long after it comes up, so that the table never just sits there in the dark
Const END_NEXT = 100            'from then to the next ball
Dim EndRan : EndRan = False
Dim EndStep, EndNext, EndText, EndGems, EndShips, EndX, EndPoints, EndFrom, EndHoldL, EndHoldR, EndBalls       'EndStep: 0 when nothing is going on
EndStep = 0 : EndNext = 0 : EndText = "" : EndHoldL = False : EndHoldR = False

Sub BallEnd
	If glf_gameTilted Then Exit Sub
	EndGems = CLng(GetPlayerState("gems_ball")) : EndShips = CLng(GetPlayerState("ships_ball")) : EndX = PlayfieldX
	EndBalls = 0 : If LodeOver Then EndBalls = LodeLeft
	EndPoints = (PTS_BONUS * EndGems + PTS_BONUS_SHIP * EndShips + PTS_BALL_LEFT * EndBalls) * EndX
	EndFrom = GetPlayerState("score")
	If EndPoints > 0 Then SetPlayerState "score", EndFrom + EndPoints      'AddScore does nothing once the ball is gone
	GameMessage ""
	If Not BallEndShow Then Exit Sub
	MusicRest = True
	If Not PowerOff Then PowerDown EndLength         'after the finale it is dark already
	If LodeOver Then
		Callout "VO_MineClosed", 1, 3200, 600
		EndGo 1, "MOTHER LODE  " & ScoreString(LodeWon), 2500
		Exit Sub
	End If
	DrainCallout
	EndGo 1, "BALL " & GetPlayerState("ball") & " OVER", 1500
End Sub

Function OnBallEnding(args)     'makes GLF wait
	Set OnBallEnding = args(1)
	If EndStep > 0 Then OnBallEnding.Add "wait_for", "vc_ball_end_done"
End Function

Function EndLength              'how long the lights take to go out, from the drain to END_LAST into TOTAL SCORE, in milliseconds
	EndLength = 1500 + END_LAST
	If EndGems > 0 Then EndLength = EndLength + 1300
	If EndShips > 0 Then EndLength = EndLength + 1300
	If EndBalls > 0 Then EndLength = EndLength + 1300
	If EndPoints > 0 Then EndLength = EndLength + END_COUNT
	If EndPoints > 0 And EndX >= 2 Then EndLength = EndLength + 1300
	If EndLength < POWER_MIN Then EndLength = POWER_MIN
End Function

Sub EndGo(n, text, ms) : EndStep = n : EndText = text : EndNext = GameTime + ms : End Sub

Sub EndTick
	Dim last, k
	If EndStep = 0 Then Exit Sub
	If EndStep < 6 And EndHoldL And EndHoldR Then EndStep = 5 : EndNext = GameTime
	If EndStep = 5 Then EndText = "BONUS  " & ScoreString(EndFrom + EndPoints - EndScore)
	If GameTime < EndNext Then Exit Sub
	Select Case EndStep
		Case 1
			If EndGems = 0 Then EndGo 2, "", 0 : EndTick : Exit Sub
			If EndGems = 1 Then EndGo 2, "1 GEM  " & ScoreString(PTS_BONUS), 1300 Else EndGo 2, EndGems & " GEMS  " & ScoreString(PTS_BONUS * EndGems), 1300
			PlayClip 2, "SFX_Pickaxe", 4, PickaxeVolume, 0
		Case 2
			If EndShips = 0 Then EndGo 3, "", 0 : EndTick : Exit Sub
			If EndShips = 1 Then EndGo 3, "1 CART  " & ScoreString(PTS_BONUS_SHIP), 1300 Else EndGo 3, EndShips & " CARTS  " & ScoreString(PTS_BONUS_SHIP * EndShips), 1300
			PlayClip 2, "SFX_Pickaxe", 4, PickaxeVolume, 0
		Case 3
			If EndBalls > 0 Then
				k = EndBalls : EndBalls = 0
				If k = 1 Then EndGo 3, "1 BALL LEFT  " & ScoreString(PTS_BALL_LEFT), 1300 Else EndGo 3, k & " BALLS LEFT  " & ScoreString(PTS_BALL_LEFT * k), 1300
				PlayClip 2, "SFX_Pickaxe", 4, PickaxeVolume, 0
				Exit Sub
			End If
			If EndPoints = 0 Then EndGo 5, "", 0 : EndTick : Exit Sub
			If EndX < 2 Then EndGo 5, "BONUS  " & ScoreString(EndPoints), END_COUNT : Exit Sub
			EndGo 4, "BONUS " & EndX & "X  " & ScoreString(EndPoints), 1300
			BonusLights(EndX - 2).BlinkInterval = 125 : BonusLights(EndX - 2).State = 2
			PlayClip 2, "SFX_Pickaxe", 4, PickaxeVolume, 0
		Case 4 : EndGo 5, "BONUS  " & ScoreString(EndPoints), END_COUNT
		Case 5
			last = LodeOver Or (CLng(GetPlayerState("ball")) >= glf_game.BallsPerGame And CLng(GetPlayerState("extra_balls")) = 0)
			If last Then EndGo 6, "FINAL SCORE", END_FINAL Else EndGo 6, "TOTAL SCORE", END_TOTAL
			PlayClip 2, "SFX_Pickaxe", 4, PickaxeVolume, 0
		Case 6
			If CLng(GetPlayerState("extra_balls")) > 0 Then EndGo 7, "SHOOT AGAIN", 1500 Else EndDone
		Case 7 : EndDone
	End Select
End Sub

Sub EndDone
	EndStep = 0 : EndText = "" : EndRan = True : DispatchPinEvent "vc_ball_end_done", Null
End Sub

Function OnBallEnded(args)      'GLF waits another second before the next ball. After the steps above the ball has long settled, so this cuts it short
	PlayersOver
	If EndRan Then If RemoveDelay("end_of_ball_delay") Then SetDelay "end_of_ball_delay", "EndOfBallNextPlayer", Null, END_NEXT
	EndRan = False
End Function

Function EndScore               'the score to show: the bonus runs into it during step 4
	EndScore = EndFrom + EndPoints
	If EndStep < 5 Then EndScore = EndFrom
	If EndStep = 5 And GameTime < EndNext Then EndScore = EndFrom + Int(EndPoints * (1 - (EndNext - GameTime) / END_COUNT) / 10) * 10
End Function

'*****************************************
'   The mine goes dark after a drain
'*****************************************
' While the bonus counts, the table shuts down in POWER_BANDS sections, from the back wall to the flippers. Each section stutters like
' failing power and goes dark; the last one goes out just after the bonus has counted into the score. Every light, spire zone and small crystal
' belongs to the section it is in; the mine lamps go with what they shine on. The multiplier inserts wait until the bonus counts, and
' with an extra ball Shoot Again flashes in the dark. Holding both flippers to skip the count lets the rest go out quickly.
' The lights come back with the next ball (PowerOn, then NewBall), or with the light show after the last ball.
Const POWER_BANDS = 6
Const POWER_STUTTER = 360       'how long a section stutters before it is dark, in milliseconds
Const POWER_MIN = 2400          'the shortest the whole shutdown takes
Const POWER_TOP = 50            'from the back wall
Const POWER_BOTTOM = 1920       'to the Shoot Again insert
Dim PowerItems(), PowerKind(), PowerBand(), PowerLate(), PowerWas(), PowerCount     'kind: 0 a light, 1 a small crystal, 2 a multiplier insert, 3 Shoot Again, 4 the lantern, which the finale keeps lit to the last
Dim PowerAt(5), PowerOff        'PowerAt: when each section starts to stutter. PowerOff: from a drain until the lights come back
PowerCount = 0 : PowerOff = False
GIWarm.TimerInterval = 15

Sub PowerAdd(group, kind)
	Dim l
	For Each l In group : PowerPlace l, l.Y, kind : Next
End Sub

Sub PowerPlace(p, y, kind)
	Dim n
	n = PowerCount : PowerCount = n + 1
	ReDim Preserve PowerItems(n), PowerKind(n), PowerBand(n), PowerLate(n), PowerWas(n)
	Set PowerItems(n) = p : PowerKind(n) = kind
	PowerBand(n) = BandOf(y) : PowerLate(n) = Int(Rnd * 80)          'not all lights of a section in step
End Sub

Function BandOf(y)              'the section a place on the table is in
	BandOf = Int((y - POWER_TOP) / (POWER_BOTTOM - POWER_TOP) * POWER_BANDS)
	If BandOf < 0 Then BandOf = 0
	If BandOf > POWER_BANDS - 1 Then BandOf = POWER_BANDS - 1
End Function

PowerAdd ShotLights, 0 : PowerAdd Array(LampGlass, LampFlame), 4 : PowerAdd CartLights, 0 : PowerAdd DigLights, 0 : PowerAdd BonusLights, 2 : PowerAdd LaneLights, 0
PowerAdd ManaLights, 0 : PowerAdd GemLights, 0 : PowerAdd MinerLights, 0 : PowerAdd VeinLights, 0 : PowerAdd GI, 0
PowerPlace ShootAgain, ShootAgain.Y, 3
PowerAdd Array(LampDark, LampSpinL, LampSpinR, CaveGlow, RushGlow, CaptiveGlow, MagnetGlow, ManaWell, StrikerGlow, _
	OreGlowL, OreGlowR, SpireL_Glow, SpireC_Glow, SpireR_Glow, Lanterns, GIViolet, GIWarm), 0
PowerSpire "L", 557 : PowerSpire "C", 262 : PowerSpire "R", 296
PowerPlace Spot1, 880, 0 : PowerPlace Spot2, 550, 0 : PowerPlace Spot3, 1090, 0 : PowerPlace Spot4, 1110, 0 : PowerPlace Spot5, 330, 0
PowerPlace Spot6, 100, 0 : PowerPlace Spot7, 700, 0 : PowerPlace Spot8, 1800, 0 : PowerPlace Spot9, 1800, 0
PowerPlace CaveShaft_Crystal, 53, 1 : PowerPlace Cave_Crystal, 99, 1 : PowerPlace OreTub_CrystalL, 498, 1 : PowerPlace OreTub_CrystalR, 521, 1 : PowerPlace Hoist_Crystal, 708, 1
PowerPlace MagMill_Crystal, 1007, 1 : PowerPlace SlingRubbleL_Crystal, 1569, 1
PowerPlace SlingRubble_Crystal, 1572, 1 : PowerPlace Trestle_Crystal, 300, 1 : PowerPlace TrestleLow_Crystal, 1468, 1
PowerPlace RushCart_Crystal, 22, 1 : PowerPlace Apron_Crystal, 1880, 1

Sub PowerSpire(n, y)            'a spire goes dark from its tip down
	PowerPlace Eval("Spire" & n & "_T"), y - 160, 0 : PowerPlace Eval("Spire" & n & "_M"), y - 80, 0
	PowerPlace Eval("Spire" & n & "_B"), y, 0 : PowerPlace Eval("Spire" & n & "_Spill"), y, 0
End Sub

Sub PowerDown(ms)               'ms: how long the whole shutdown takes
	Dim i
	For i = 0 To POWER_BANDS - 1 : PowerAt(i) = GameTime + (ms - POWER_STUTTER) * i / (POWER_BANDS - 1) : Next
	For i = 0 To PowerCount - 1 : PowerWas(i) = Empty : Next
	PowerOff = True : GIWarm.TimerEnabled = True
	GIWarm_Timer
End Sub

Sub GIWarm_Timer
	Dim i, t, k
	If EndHoldL And EndHoldR And EndStep > 0 Then         'the count is skipped: the rest goes quickly
		k = 0
		For i = 0 To POWER_BANDS - 1
			If PowerAt(i) > GameTime + 100 * k Then PowerAt(i) = GameTime + 100 * k : k = k + 1
		Next
	End If
	For i = 0 To PowerCount - 1
		t = GameTime - PowerAt(PowerBand(i)) - PowerLate(i)
		If PowerKind(i) = 2 And EndStep > 0 And EndStep < 5 Then t = -1     'the multiplier is still being shown
		If PowerKind(i) = 4 And LodeOn Then t = -1
		If PowerKind(i) = 3 And EndStep = 7 Then t = -1                     'Shoot Again flashes
		If t >= 0 Then
			If IsEmpty(PowerWas(i)) Then
				If PowerKind(i) = 1 Then PowerWas(i) = PowerItems(i).BlendDisableLighting Else PowerWas(i) = PowerItems(i).State
			End If
			PowerSet i, PowerStutter(t)
		End If
	Next
	If EndStep = 7 And ShootAgain.State <> 2 Then ShootAgain.BlinkInterval = 250 : ShootAgain.State = 2
End Sub

Function PowerStutter(t)        'how much light is left, t milliseconds after its section started to go
	Dim f : f = t / POWER_STUTTER
	PowerStutter = 0
	If f < 0.12 Then
		PowerStutter = 0.3          'a brownout
	ElseIf f < 0.3 Then
		PowerStutter = 1
	ElseIf f >= 0.42 And f < 0.58 Then
		PowerStutter = 0.75
	ElseIf f >= 0.72 And f < 0.82 Then
		PowerStutter = 0.35
	End If
End Function

Sub PowerSet(i, m)              'm: 0 = dark, 1 = as it was
	Dim was : was = PowerWas(i)
	If PowerKind(i) = 1 Then
		If PowerItems(i).BlendDisableLighting <> was * m Then PowerItems(i).BlendDisableLighting = was * m
		Exit Sub
	End If
	If m < 1 And was = 2 Then was = 1                  'a blinking light stutters as a lit one
	If m < 1 Then was = was * m
	If PowerItems(i).State <> was Then PowerItems(i).State = was
End Sub

Sub PowerOn                     'everything as it was; the next ball or the light show then sets what it needs
	Dim i
	If Not PowerOff Then Exit Sub
	PowerOff = False : GIWarm.TimerEnabled = False
	For i = 0 To PowerCount - 1
		If Not IsEmpty(PowerWas(i)) Then PowerSet i, 1
	Next
	LampShown = -1 : ArrowsForget
End Sub

'*****************************************
'   Lane and ramp switches
'*****************************************
' A wire rollover switch in every lane. A shot counts only in the direction you would shoot it, so a ball
' that is too slow and rolls back over the wire does not count again.
'   LeftOrbit    around the teal spire and back across the playfield
'   UpperLoop    the same lane the other way round, from the upper flipper
'   CenterOrbit  up around the back and out on the left
'   LeftRamp     counts at the top, once the ball has made it over
'   RightLane    up past the ore cart and around the violet spire; a plunged ball does not count
'   The clear ramp on the right has no switch: it ends in the right inlane, which has one
Dim LastShot
LastShot = ""

Sub SwLeftOrbit_Hit
	If ActiveBall.VelY < 0 Then Shot_LeftOrbit
End Sub

Sub SwUpperLoop_Hit
	If ActiveBall.VelX < 0 Then Shot_UpperLoop
End Sub

Sub SwCenterOrbit_Hit
	If ActiveBall.VelY < 0 Then Shot_CenterOrbit
End Sub

Sub SwLeftRamp_Hit
	If ActiveBall.VelX > 0 Then Shot_LeftRamp
End Sub

Sub SwRightLane_Hit
	If ActiveBall.VelY < 0 Then Shot_RightLane
End Sub

' The lanes beside the flippers, and the ball waiting at the plunger.
Sub LeftInlane_Hit : Lane_Rolled "LeftInlane" : End Sub
Sub RightInlane_Hit : Lane_Rolled "RightInlane" : End Sub
Sub SwLeftOutlane_Hit : Lane_Rolled "LeftOutlane" : OutlaneRolled "left" : End Sub
Sub SwRightOutlane_Hit : Lane_Rolled "RightOutlane" : OutlaneRolled "right" : End Sub
Function BallAtPlunger : BallAtPlunger = (SwShooterLane.BallCntOver > 0) : End Function    'its Hit event belongs to GLF

' The white light in the plunger lane: it blinks while a ball waits at the plunger, and fast for a while after a ball is saved, as the
' saved ball goes back in. Off otherwise. While nobody plays it belongs to the light show.
Const PLUNGE_SAVED_MS = 3000
Const PLUNGE_BLINK = 400
Const PLUNGE_FAST = 90
Dim PlungeSaved, PlungeWas : PlungeSaved = 0 : PlungeWas = -1
PlungeLamp.TimerInterval = 50 : PlungeLamp.TimerEnabled = True
Sub PlungeLamp_Timer
	Dim now
	If Not GlfLoaded Then Exit Sub
	If Not glf_gameStarted Then PlungeWas = -1 : Exit Sub
	now = 0
	If GameTime < PlungeSaved Then
		now = 2
	ElseIf BallAtPlunger And Not glf_gameTilted Then
		now = 1
	End If
	If PowerOff Then now = 0
	If now = PlungeWas Then Exit Sub
	PlungeWas = now
	If now = 0 Then PlungeLamp.State = 0 : Exit Sub
	If now = 2 Then PlungeLamp.BlinkInterval = PLUNGE_FAST Else PlungeLamp.BlinkInterval = PLUNGE_BLINK
	PlungeLamp.State = 2
End Sub

' Hooks for the rules. The orbits and the upper loop go past a spinner, which counts towards the gems instead.
Sub Shot_LeftOrbit : LastShot = "LeftOrbit" : AddScore PTS_SHOT : GemShot 0 : ModeShot 0 : End Sub
Sub Shot_UpperLoop : LastShot = "UpperLoop" : SkillShot 3 : AddScore PTS_SHOT : GemShot 3 : ModeShot 3 : End Sub
Sub Shot_LeftRamp : LastShot = "LeftRamp" : SkillShot 2 : HitScore PTS_SHOT : GemShot 2 : LoopShot : ModeShot 2 : End Sub      'the gem first: its sound goes before the switchback's
Sub Shot_RightLane : LastShot = "RightLane" : HitScore PTS_SHOT : GemShot 5 : ModeShot 5 : End Sub
Sub Lane_Rolled(lane) : LastShot = lane : HitScore PTS_LANE : End Sub

' Skill shots: every new ball drops out of the helix onto the upper flipper, and its three shots flash fast in cyan: the left ramp, the
' upper loop and both wheels of the ore cart. The first thing that scores ends them all. If that was one of them, it pays PTS_SKILL
' (twice that for the upper loop, the hardest) on top of what the shot pays anyway, and all large arrows flash for SKILL_FLASH_MS.
' From the plunge the upper flipper reaches the ore cart first, then the ramp and last the loop, about 0.3, 0.4 and 0.5 s after the helix.
Const SKILL_FLASH_MS = 1000
Dim SkillShots, SkillOn, SkillFlash     'SkillOn: this ball has not hit anything yet. SkillFlash: until when the arrows flash for one that was made
SkillShots = True               'the tests of the other rules switch them off
SkillOn = False : SkillFlash = 0
Function IsSkill(shot) : IsSkill = (shot = 2 Or shot = 3 Or shot = 9 Or shot = 10) : End Function
Sub SkillShot(shot)
	Dim points
	If Not SkillOn Or Not BallLive Then Exit Sub
	points = PTS_SKILL : If shot = 3 Then points = PTS_SKILL * 2
	AddScore points
	GameMessage "SKILL SHOT  " & ScoreString(WithX(points))
	PlayClip 9, "SFX_Jackpot", 1, JackpotVolume, 0 : GemSoundEnd = GameTime + 1600       'the switchback keeps quiet under it
	SkillFlash = GameTime + SKILL_FLASH_MS : ToyHit 127
	ArrowsShow
End Sub

Sub Shot_CenterOrbit
	LastShot = "CenterOrbit"
	AddScore PTS_SHOT
	Rockslide
	GemShot 4
	ModeShot 4
End Sub

'*********************************************************************
'                 Positional Sound Playback Functions
'*********************************************************************

' Play a sound, depending on the X,Y position of the table element (especially cool for surround speaker setups, otherwise stereo panning only)
' parameters (defaults): loopcount (1), volume (1), randompitch (0), pitch (0), useexisting (0), restart (1))
' Note that this will not work (currently) for walls/slingshots as these do not feature a simple, single X,Y position
Sub PlayXYSound(soundname, tableobj, loopcount, volume, randompitch, pitch, useexisting, restart)
	PlaySound soundname, loopcount, volume, AudioPan(tableobj), randompitch, pitch, useexisting, restart, AudioFade(tableobj)
End Sub

' Similar subroutines that are less complicated to use (e.g. simply use standard parameters for the PlaySound call)
Sub PlaySoundAt(soundname, tableobj)
    PlaySound soundname, 1, 1, AudioPan(tableobj), 0,0,0, 1, AudioFade(tableobj)
End Sub

Sub PlaySoundAtBall(soundname)
    PlaySoundAt soundname, ActiveBall
End Sub


'*********************************************************************
'                     Supporting Ball & Sound Functions
'*********************************************************************

Function AudioFade(tableobj) ' Fades between front and back of the table (for surround systems or 2x2 speakers, etc), depending on the Y position on the table. "table1" is the name of the table
	Dim tmp
    tmp = tableobj.y * 2 / table1.height-1
    If tmp > 0 Then
		AudioFade = Csng(tmp ^10)
    Else
        AudioFade = Csng(-((- tmp) ^10) )
    End If
End Function

Function AudioPan(tableobj) ' Calculates the pan for a tableobj based on the X position on the table. "table1" is the name of the table
    Dim tmp
    tmp = tableobj.x * 2 / table1.width-1
    If tmp > 0 Then
        AudioPan = Csng(tmp ^10)
    Else
        AudioPan = Csng(-((- tmp) ^10) )
    End If
End Function

Function Vol(ball) ' Calculates the Volume of the sound based on the ball speed
    Vol = Csng(BallVel(ball) ^2 / 2000)
End Function

Function Pitch(ball) ' Calculates the pitch of the sound based on the ball speed
    Pitch = BallVel(ball) * 20
End Function

Function BallVel(ball) 'Calculates the ball speed
    BallVel = INT(SQR((ball.VelX ^2) + (ball.VelY ^2) ) )
End Function


'*****************************************
'   rothbauerw's Manual Ball Control
'*****************************************

Dim BCup, BCdown, BCleft, BCright
Dim ControlBallInPlay, ControlActiveBall
Dim BCvel, BCyveloffset, BCboostmulti, BCboost

BCboost = 1				'Do Not Change - default setting
BCvel = 4				'Controls the speed of the ball movement
BCyveloffset = -0.01 	'Offsets the force of gravity to keep the ball from drifting vertically on the table, should be negative
BCboostmulti = 3		'Boost multiplier to ball veloctiy (toggled with the B key) 

ControlBallInPlay = false

Sub StartBallControl_Hit()
	Set ControlActiveBall = ActiveBall
	ControlBallInPlay = true
End Sub

Sub StopBallControl_Hit()
	ControlBallInPlay = false
End Sub	

Sub BallControlTimer_Timer()
	If EnableBallControl and ControlBallInPlay then
		If BCright = 1 Then
			ControlActiveBall.velx =  BCvel*BCboost
		ElseIf BCleft = 1 Then
			ControlActiveBall.velx = -BCvel*BCboost
		Else
			ControlActiveBall.velx = 0
		End If

		If BCup = 1 Then
			ControlActiveBall.vely = -BCvel*BCboost
		ElseIf BCdown = 1 Then
			ControlActiveBall.vely =  BCvel*BCboost
		Else
			ControlActiveBall.vely = bcyveloffset
		End If
	End If
End Sub


'********************************************************************
'      JP's VP10 Rolling Sounds (+rothbauerw's Dropping Sounds)
'********************************************************************

Const ALL_BALLS = 5 ' tnob + lob
ReDim rolling(ALL_BALLS)
InitRolling

Sub InitRolling
    Dim i
    For i = 0 to ALL_BALLS
        rolling(i) = False
    Next
End Sub

Sub RollingTimer_Timer()
    Dim BOT, b
    BOT = GetBalls

    ' stop the sound of deleted balls
    For b = UBound(BOT) + 1 to ALL_BALLS
        rolling(b) = False
        StopSound("fx_ballrolling" & b)
    Next

    ' exit the sub if no balls on the table
    If UBound(BOT) = -1 Then Exit Sub

    For b = 0 to UBound(BOT)
        ' play the rolling sound for each ball
        If BallVel(BOT(b) ) > 1 AND BOT(b).z < 30 Then
            rolling(b) = True
            PlaySound("fx_ballrolling" & b), -1, Vol(BOT(b)), AudioPan(BOT(b)), 0, Pitch(BOT(b)), 1, 0, AudioFade(BOT(b))
        Else
            If rolling(b) = True Then
                StopSound("fx_ballrolling" & b)
                rolling(b) = False
            End If
        End If

        ' play ball drop sounds
        If BOT(b).VelZ < -1 and BOT(b).z < 55 and BOT(b).z > 27 Then 'height adjust for ball drop sounds
            PlaySound "fx_ball_drop" & b, 0, ABS(BOT(b).velz)/17, AudioPan(BOT(b)), 0, Pitch(BOT(b)), 1, 0, AudioFade(BOT(b))
        End If
    Next
End Sub

'**********************
' Ball Collision Sound
'**********************

Sub OnBallBallCollision(ball1, ball2, velocity)
	'the fixed ball and the captive ball rest side by side: no sound between those two
	If IsObject(NewtonBall) Then
		If (ball1.ID = NewtonBall.ID And ball2.ID = CaptiveBall.ID) Or (ball2.ID = NewtonBall.ID And ball1.ID = CaptiveBall.ID) Then Exit Sub
	End If
	PlaySound("fx_collide"), 0, Csng(velocity) ^2 / 2000, AudioPan(ball1), 0, Pitch(ball1), 0, 0, AudioFade(ball1)
	FlipperCradleCollision ball1, ball2, velocity 'nFozzy
	NewtonCollide ball1, ball2, velocity
End Sub


'*****************************************
'	ninuzzu's	FLIPPER SHADOWS v2
'*****************************************

'Add TimerEnabled=True to Table1_KeyDown procedure
' Example :
'Sub Table1_KeyDown(ByVal keycode)
'    If keycode = LeftFlipperKey Then
'        LeftFlipper.TimerEnabled = True 'Add this
'        LeftFlipper.RotateToEnd
'    End If
'    If keycode = RightFlipperKey Then
'        RightFlipper.TimerEnabled = True 'And add this
'        RightFlipper.RotateToEnd
'    End If
'End Sub

' The shadow updates now run in RightFlipper_Timer, in the nFozzy section at the end of this script.

'*****************************************
'	ninuzzu's	BALL SHADOW
'*****************************************
Dim BallShadow
BallShadow = Array (BallShadow1,BallShadow2,BallShadow3,BallShadow4,BallShadow5)

Sub BallShadowUpdate_timer()
    Dim BOT, b
    BOT = GetBalls
    ' hide shadow of deleted balls
    If UBound(BOT)<(ALL_BALLS-1) Then
        For b = (UBound(BOT) + 1) to (ALL_BALLS-1)
            BallShadow(b).visible = 0
        Next
    End If
    ' exit the Sub if no balls on the table
    If UBound(BOT) = -1 Then Exit Sub
    ' render the shadow for each ball
    For b = 0 to UBound(BOT)
        If BOT(b).X < Table1.Width/2 Then
            BallShadow(b).X = ((BOT(b).X) - (Ballsize/12) + ((BOT(b).X - (Table1.Width/2))/7)) + 6
        Else
            BallShadow(b).X = ((BOT(b).X) + (Ballsize/12) + ((BOT(b).X - (Table1.Width/2))/7)) - 6
        End If
        ballShadow(b).Y = BOT(b).Y + 12
        If BOT(b).Z > 20 Then
            BallShadow(b).visible = 1
        Else
            BallShadow(b).visible = 0
        End If
    Next
End Sub



'************************************
' What you need to add to your table
'************************************

' a timer called RollingTimer. With a fast interval, like 10
' one collision sound, in this script is called fx_collide
' as many sound files as max number of balls, with names ending with 0, 1, 2, 3, etc
' for ex. as used in this script: fx_ballrolling0, fx_ballrolling1, fx_ballrolling2, fx_ballrolling3, etc


'******************************************
' Explanation of the rolling sound routine
'******************************************

' sounds are played based on the ball speed and position

' the routine checks first for deleted balls and stops the rolling sound.

' The For loop goes through all the balls on the table and checks for the ball speed and 
' if the ball is on the table (height lower than 30) then then it plays the sound
' otherwise the sound is stopped, like when the ball has stopped or is on a ramp or flying.

' The sound is played using the VOL, AUDIOPAN, AUDIOFADE and PITCH functions, so the volume and pitch of the sound
' will change according to the ball speed, and the AUDIOPAN & AUDIOFADE functions will change the stereo position
' according to the position of the ball on the table.


'**************************************
' Explanation of the collision routine
'**************************************

' The collision is built in VP.
' You only need to add a Sub OnBallBallCollision(ball1, ball2, velocity) and when two balls collide they 
' will call this routine. What you add in the sub is up to you. As an example is a simple Playsound with volume and paning
' depending of the speed of the collision.


Sub Pins_Hit (idx)
	PlaySound "pinhit_low", 0, Vol(ActiveBall), AudioPan(ActiveBall), 0, Pitch(ActiveBall), 0, 0, AudioFade(ActiveBall)
End Sub

Sub Targets_Hit (idx)
	PlaySound "target", 0, Vol(ActiveBall), AudioPan(ActiveBall), 0, Pitch(ActiveBall), 0, 0, AudioFade(ActiveBall)
End Sub

Sub Metals_Thin_Hit (idx)
	PlaySound "metalhit_thin", 0, Vol(ActiveBall), AudioPan(ActiveBall), 0, Pitch(ActiveBall), 1, 0, AudioFade(ActiveBall)
End Sub

Sub Metals_Medium_Hit (idx)
	PlaySound "metalhit_medium", 0, Vol(ActiveBall), AudioPan(ActiveBall), 0, Pitch(ActiveBall), 1, 0, AudioFade(ActiveBall)
End Sub

Sub Metals2_Hit (idx)
	PlaySound "metalhit2", 0, Vol(ActiveBall), AudioPan(ActiveBall), 0, Pitch(ActiveBall), 1, 0, AudioFade(ActiveBall)
End Sub

Sub Gates_Hit (idx)
	PlaySound "gate4", 0, Vol(ActiveBall), AudioPan(ActiveBall), 0, Pitch(ActiveBall), 1, 0, AudioFade(ActiveBall)
End Sub

Sub Spinner001_Spin : SpinnerClick Spinner001, 0 : End Sub
Sub Spinner002_Spin : SpinnerClick Spinner002, 1 : End Sub
Const SpinVolume = 1            'how loud the click of a spinner is, 0 to 1
Const SPIN_FLASH = 70           'how long the flame under a spinner lights up with every turn, in milliseconds
Dim SpinFlames : SpinFlames = Array(LampSpinL, LampSpinR)         'the round flame inserts under the spinners: they charge the lantern
Sub SpinnerClick(s, n)
	AddScore PTS_SPIN : ToyHit 134 + n
	If GameTime - SpinLast(n) > 1500 Then GemTick         'once for a pass through the lane
	SpinLast(n) = GameTime
	LampCharge
	If BallLive And Not PowerOff Then SpinFlames(n).Duration 1, SPIN_FLASH, 0
	PlaySound "fx_spinner", 0, SpinVolume, AudioPan(s), 0.25, 0, 0, 1, AudioFade(s)
End Sub

Sub Rubbers_Hit(idx)
 	dim finalspeed
  	finalspeed=SQR(activeball.velx * activeball.velx + activeball.vely * activeball.vely)
 	If finalspeed > 20 then 
		PlaySound "fx_rubber2", 0, Vol(ActiveBall), AudioPan(ActiveBall), 0, Pitch(ActiveBall), 1, 0, AudioFade(ActiveBall)
	End if
	If finalspeed >= 6 AND finalspeed <= 20 then
 		RandomSoundRubber()
 	End If
End Sub

Sub Posts_Hit(idx)
 	dim finalspeed
  	finalspeed=SQR(activeball.velx * activeball.velx + activeball.vely * activeball.vely)
 	If finalspeed > 16 then 
		PlaySound "fx_rubber2", 0, Vol(ActiveBall), AudioPan(ActiveBall), 0, Pitch(ActiveBall), 1, 0, AudioFade(ActiveBall)
	End if
	If finalspeed >= 6 AND finalspeed <= 16 then
 		RandomSoundRubber()
 	End If
End Sub

Sub RandomSoundRubber()
	Select Case Int(Rnd*3)+1
		Case 1 : PlaySound "rubber_hit_1", 0, Vol(ActiveBall), AudioPan(ActiveBall), 0, Pitch(ActiveBall), 1, 0, AudioFade(ActiveBall)
		Case 2 : PlaySound "rubber_hit_2", 0, Vol(ActiveBall), AudioPan(ActiveBall), 0, Pitch(ActiveBall), 1, 0, AudioFade(ActiveBall)
		Case 3 : PlaySound "rubber_hit_3", 0, Vol(ActiveBall), AudioPan(ActiveBall), 0, Pitch(ActiveBall), 1, 0, AudioFade(ActiveBall)
	End Select
End Sub

Sub LeftFlipper_Collide(parm)
	CheckLiveCatch ActiveBall, LeftFlipper, LFCount, parm 'nFozzy
	LF.ReProcessBalls ActiveBall 'nFozzy
 	RandomSoundFlipper()
End Sub

Sub RightFlipper_Collide(parm)
	CheckLiveCatch ActiveBall, RightFlipper, RFCount, parm 'nFozzy
	RF.ReProcessBalls ActiveBall 'nFozzy
 	RandomSoundFlipper()
End Sub

Sub RandomSoundFlipper()
	Select Case Int(Rnd*3)+1
		Case 1 : PlaySound "flip_hit_1", 0, Vol(ActiveBall), AudioPan(ActiveBall), 0, Pitch(ActiveBall), 1, 0, AudioFade(ActiveBall)
		Case 2 : PlaySound "flip_hit_2", 0, Vol(ActiveBall), AudioPan(ActiveBall), 0, Pitch(ActiveBall), 1, 0, AudioFade(ActiveBall)
		Case 3 : PlaySound "flip_hit_3", 0, Vol(ActiveBall), AudioPan(ActiveBall), 0, Pitch(ActiveBall), 1, 0, AudioFade(ActiveBall)
	End Select
End Sub

Sub Table1_Init()
	Set CaptiveBall = Kicker001.CreateBall          ' the loose ball in the lane
	NewtonInit
    Kicker001.Kick 0, 0          ' angle (degrees, 0 = up/north), force
	If GlfLoaded Then
		ConfigureGlfDevices
		Glf_Init Table1
	End If
End Sub


'*****************************************************************
'  The ore cart
'
'  A mine cart full of crystals that stands across the upper playfield. Its two front wheels are round standup targets.
'  In normal play they are targets like any other: that half of the crystals flashes for a moment, and nothing stays lit.
'  It tips only as the finishing move of every cart run (OreLoaded): the hoist brings a load up, its
'  crystals and both wheel inserts flash, and a hit on a wheel makes that half and that insert stay lit. With both lit the tub dumps:
'  it tips over its front edge towards the player, rests, and falls back dark.
'
'  Parts (x = L or R):
'    OreWheelx_Target    invisible wall the ball hits, in front of the modeled wheel
'    OreCart_*           the frame, its wheels and the track (never move)
'    OreTub_*            the tub and its load. It turns around its front bottom edge with RotX; the cart stands at ObjRotZ 20, so it tips square to its rails
'    OreTub_Crystalx     half of the crystals, OreGlowx the light around it
'    OreCartBlock        invisible wall that keeps the ball out from under the cart
'    OreTimer            moves the tub every 10 ms, only while it dumps
'  In a real game: 2 round standup targets, 2 LEDs in the tub, and one small coil that tips it; its weight brings it back.
'*****************************************************************

Const ORE_ANGLE = 48           ' how far it tips, degrees. A ball still passes under its edge
Const ORE_WAIT_MS = 350        ' both halves are lit for this long before it goes
Const ORE_PUSH = 0.07          ' how fast it picks up speed, degrees per 10 ms, every 10 ms
Const ORE_HOLD_MS = 900        ' it stays tipped this long
Const ORE_BACK_SPEED = 0.7     ' degrees per 10 ms on the way back
Const ORE_DARK = 0.03          ' how bright a dark half still is, 0 to 1
Const ORE_BLINK_MS = 400       ' one flash of a load, on and off
Const ORE_FLASH_MS = 500       ' how long a half flashes after a hit in normal play
Const ORE_LIT = 0.62           ' and a lit one: brighter than this washes the colors out

Dim OreParts, OreCrystals, OreGlows
Dim OreMask        ' the wheels that are hit while it is loaded: 1 = left, 2 = right
Dim OreFlash(1)    ' until when a half flashes after a hit in normal play, 0 = not now
Dim OreState       ' 0 waiting for hits, 1 full, about to go, 2 tipping, 3 tipped, 4 falling back
Dim OreTip, OreSpeed, OreTime
Dim OreBusy        ' True while a load flashes
OreBusy = False : OreFlash(0) = 0 : OreFlash(1) = 0
OreParts = Array(OreTub_Iron, OreTub_Wood, OreTub_Rock, OreTub_CrystalL, OreTub_CrystalR)
OreCrystals = Array(OreTub_CrystalL, OreTub_CrystalR)
OreGlows = Array(OreGlowL, OreGlowR)
OreMask = 0 : OreState = 0 : OreTip = 0 : OreSpeed = 0
OreTimer.Interval = 10 : OreTimer.Enabled = False
OreShow

Sub OreWheelL_Target_Hit : OreHit 0 : End Sub
Sub OreWheelR_Target_Hit : OreHit 1 : End Sub

Sub OreHit(i)                   'i: 0 = the left wheel, 1 = the right one
	PlaySoundAt "target", OreGlows(i)
	SkillShot 9 + i
	If Not RunOn Then GemShot 7 + i
	If Not GlfLoaded Then Exit Sub
	If Not BallLive Or glf_gameTilted Then Exit Sub
	If LodeOn Then ModeShot 9 + i : HitScore PTS_TARGET : Exit Sub
	If Not OreLoaded Or ShowAt > 0 Or OreState > 0 Then
		HitScore PTS_TARGET
		If OreState = 0 And ShowAt = 0 Then OreFlash(i) = GameTime + ORE_FLASH_MS : OreTick
		Exit Sub
	End If
	If HasBit(OreMask, i) Then HitScore PTS_TARGET : Exit Sub
	HitScore PTS_SHOT
	OreMask = OreMask + 1 + i
	If OreMask < 3 Then
		PlayClip 7, "SFX_ModeShot", 1, ModeShotVolume, 0
		OreShow : ArrowsShow
	Else                                     'both: it dumps, and that finishes the run
		OreState = 1 : OreTime = GameTime : OreTimer.Enabled = True
		OreShow
		RunHit
	End If
End Sub

Function OreLoaded : OreLoaded = RunLast : End Function      'the hoist has brought a load up: both wheels dump it

Sub OreTick                     'twenty times a second while somebody plays: a load flashes in the color of its cart
	Dim i, v
	If ShowAt > 0 Or LodeOn Or PowerOff Or OreState > 0 Then Exit Sub
	If OreLoaded And BallLive Then
		If Not OreBusy Then OreBusy = True : OreFlash(0) = 0 : OreFlash(1) = 0 : OreLoad
		For i = 0 To 1
			OreGlows(i).Color = GemColors(RunCart)
			OreHalf i, HasBit(OreMask, i) Or (GameTime Mod ORE_BLINK_MS < ORE_BLINK_MS / 2)
		Next
		Exit Sub
	End If
	If OreBusy Then OreBusy = False : OreMask = 0 : OreShow
	For i = 0 To 1
		If OreFlash(i) > 0 Then
			v = (GameTime < OreFlash(i)) : If Not v Then OreFlash(i) = 0
			OreHalf i, v And ((OreFlash(i) - GameTime) Mod 200 > 100 Or OreFlash(i) - GameTime = ORE_FLASH_MS)
		End If
	Next
End Sub

Sub OreLoad                     'nothing of a new load is hit yet
	If OreState > 0 Or RunOn Then Exit Sub
	OreMask = 0 : OreShow
End Sub

Sub OreHalf(i, lit)
	If lit Then
		OreGlows(i).State = 1 : CrystalLevel OreCrystals(i), ORE_LIT
	Else
		OreGlows(i).State = 0 : CrystalLevel OreCrystals(i), ORE_DARK
	End If
End Sub

Sub OreShow
	Dim i
	If ShowAt > 0 Or LodeOn Or PowerOff Then Exit Sub        'they have the crystals, and call this when they are done
	For i = 0 To 1
		If OreState = 0 Then OreGlows(i).Color = RUSH_GLOW         'violet, like the cart at the back left
		OreHalf i, HasBit(OreMask, i)
	Next
End Sub

Sub OreTimer_Timer
	Dim p
	Select Case OreState
		Case 1
			If GameTime - OreTime >= ORE_WAIT_MS Then OreState = 2 : OreSpeed = 0
		Case 2
			OreSpeed = OreSpeed + ORE_PUSH : OreTip = OreTip + OreSpeed
			If OreTip >= ORE_ANGLE Then
				OreTip = ORE_ANGLE : OreState = 3 : OreTime = GameTime
				PlayClip 6, "SFX_Slam", 1, SlamVolume, 0
			End If
		Case 3
			If GameTime - OreTime >= ORE_HOLD_MS Then OreState = 4 : OreMask = 0 : OreShow : ArrowsShow
		Case 4
			OreTip = OreTip - ORE_BACK_SPEED
			If OreTip <= 0 Then OreTip = 0 : OreState = 0 : OreBusy = False : OreMask = 0 : OreShow       'a new load starts with OreTick
		Case Else
			OreTimer.Enabled = False
	End Select
	For Each p In OreParts : p.RotX = -OreTip : Next
End Sub

'******************************************************
'  VPW physics, from the VPin Workshop Basic Example Table (v1.7)
'  by nFozzy, rothbauerw, iaakki, Wrd1972, apophis and the VPW team
'  Set up and tuned for Violet Core by apophis
'  This table's own lines: the upper flipper (RightFlipper001), the flipper shadows and glows, and the local GetBalls
'******************************************************

'**********************************
' 	ZMAT: General Math Functions
'**********************************
' These get used throughout the script. 

Dim PI
PI = 4 * Atn(1)

Function dSin(degrees)
	dsin = Sin(degrees * Pi / 180)
End Function

Function dCos(degrees)
	dcos = Cos(degrees * Pi / 180)
End Function

Function Atn2(dy, dx)
	If dx > 0 Then
		Atn2 = Atn(dy / dx)
	ElseIf dx < 0 Then
		If dy = 0 Then
			Atn2 = pi
		Else
			Atn2 = Sgn(dy) * (pi - Atn(Abs(dy / dx)))
		End If
	ElseIf dx = 0 Then
		If dy = 0 Then
			Atn2 = 0
		Else
			Atn2 = Sgn(dy) * pi / 2
		End If
	End If
End Function

Function ArcCos(x)
	If x = 1 Then
		ArcCos = 0/180*PI
	ElseIf x = -1 Then
		ArcCos = 180/180*PI
	Else
		ArcCos = Atn(-x/Sqr(-x * x + 1)) + 2 * Atn(1)
	End If
End Function

Function max(a,b)
	If a > b Then
		max = a
	Else
		max = b
	End If
End Function

Function min(a,b)
	If a > b Then
		min = b
	Else
		min = a
	End If
End Function

' Used for drop targets
Function InRect(px,py,ax,ay,bx,by,cx,cy,dx,dy) 'Determines if a Points (px,py) is inside a 4 point polygon A-D in Clockwise/CCW order
	Dim AB, BC, CD, DA
	AB = (bx * py) - (by * px) - (ax * py) + (ay * px) + (ax * by) - (ay * bx)
	BC = (cx * py) - (cy * px) - (bx * py) + (by * px) + (bx * cy) - (by * cx)
	CD = (dx * py) - (dy * px) - (cx * py) + (cy * px) + (cx * dy) - (cy * dx)
	DA = (ax * py) - (ay * px) - (dx * py) + (dy * px) + (dx * ay) - (dy * ax)
	
	If (AB <= 0 And BC <= 0 And CD <= 0 And DA <= 0) Or (AB >= 0 And BC >= 0 And CD >= 0 And DA >= 0) Then
		InRect = True
	Else
		InRect = False
	End If
End Function

Function InRotRect(ballx,bally,px,py,angle,ax,ay,bx,by,cx,cy,dx,dy)
	Dim rax,ray,rbx,rby,rcx,rcy,rdx,rdy
	Dim rotxy
	rotxy = RotPoint(ax,ay,angle)
	rax = rotxy(0) + px
	ray = rotxy(1) + py
	rotxy = RotPoint(bx,by,angle)
	rbx = rotxy(0) + px
	rby = rotxy(1) + py
	rotxy = RotPoint(cx,cy,angle)
	rcx = rotxy(0) + px
	rcy = rotxy(1) + py
	rotxy = RotPoint(dx,dy,angle)
	rdx = rotxy(0) + px
	rdy = rotxy(1) + py
	
	InRotRect = InRect(ballx,bally,rax,ray,rbx,rby,rcx,rcy,rdx,rdy)
End Function

Function RotPoint(x,y,angle)
	Dim rx, ry
	rx = x * dCos(angle) - y * dSin(angle)
	ry = x * dSin(angle) + y * dCos(angle)
	RotPoint = Array(rx,ry)
End Function


'******************************************************
'	ZNFF:  FLIPPER CORRECTIONS by nFozzy
'******************************************************
'
' There are several steps for taking advantage of nFozzy's flipper solution.  At a high level we'll need the following:
'	1. flippers with specific physics settings
'	2. custom triggers for each flipper (TriggerLF, TriggerRF)
'	3. and, special scripting
'
' TriggerLF and RF should now be 27 vp units from the flippers. In addition, 3 degrees should be added to the end angle
' when creating these triggers.
'
' RF.ReProcessBalls Activeball and LF.ReProcessBalls Activeball must be added the flipper_collide subs.
'
' A common mistake is incorrect flipper length.  A 3-inch flipper with rubbers will be about 3.125 inches long.
' This translates to about 147 vp units.  Therefore, the flipper start radius + the flipper length + the flipper end
' radius should  equal approximately 147 vp units. Another common mistake is is that sometimes the right flipper
' angle was set with a large postive value (like 238 or something). It should be using negative value (like -122).
'
' The following settings are a solid starting point for various eras of pinballs.
' |                    | EM's           | late 70's to mid 80's | mid 80's to early 90's | mid 90's and later |
' | ------------------ | -------------- | --------------------- | ---------------------- | ------------------ |
' | Mass               | 1              | 1                     | 1                      | 1                  |
' | Strength           | 500-1000 (750) | 1400-1600 (1500)      | 2000-2600              | 3200-3300 (3250)   |
' | Elasticity         | 0.88           | 0.88                  | 0.88                   | 0.88               |
' | Elasticity Falloff | 0.15           | 0.15                  | 0.15                   | 0.15               |
' | Fricition          | 0.8-0.9        | 0.9                   | 0.9                    | 0.9                |
' | Return Strength    | 0.11           | 0.09                  | 0.07                   | 0.055              |
' | Coil Ramp Up       | 2.5            | 2.5                   | 2.5                    | 2.5                |
' | Scatter Angle      | 0              | 0                     | 0                      | 0                  |
' | EOS Torque         | 0.4            | 0.4                   | 0.375                  | 0.375              |
' | EOS Torque Angle   | 4              | 4                     | 6                      | 6                  |
'

'******************************************************
' Flippers Polarity (Select appropriate sub based on era)
'******************************************************

Dim LF : Set LF = New FlipperPolarity
Dim RF : Set RF = New FlipperPolarity

InitPolarity

'
''*******************************************
'' Late 70's to early 80's
'
'Sub InitPolarity()
'   dim x, a : a = Array(LF, RF)
'	for each x in a
'		x.AddPt "Ycoef", 0, RightFlipper.Y-65, 1 'disabled
'		x.AddPt "Ycoef", 1, RightFlipper.Y-11, 1
'		x.enabled = True
'		x.TimeDelay = 80
'		x.DebugOn=False ' prints some info in debugger
'
'
'        x.AddPt "Polarity", 0, 0, 0
'        x.AddPt "Polarity", 1, 0.05, - 2.7
'        x.AddPt "Polarity", 2, 0.16, - 2.7
'        x.AddPt "Polarity", 3, 0.22, - 0
'        x.AddPt "Polarity", 4, 0.25, - 0
'        x.AddPt "Polarity", 5, 0.3, - 1
'        x.AddPt "Polarity", 6, 0.4, - 2
'        x.AddPt "Polarity", 7, 0.5, - 2.7
'        x.AddPt "Polarity", 8, 0.65, - 1.8
'        x.AddPt "Polarity", 9, 0.75, - 0.5
'        x.AddPt "Polarity", 10, 0.81, - 0.5
'        x.AddPt "Polarity", 11, 0.88, 0
'        x.AddPt "Polarity", 12, 1.3, 0
'
'		x.AddPt "Velocity", 0, 0, 0.85
'		x.AddPt "Velocity", 1, 0.15, 0.85
'		x.AddPt "Velocity", 2, 0.2, 0.9
'		x.AddPt "Velocity", 3, 0.23, 0.95
'		x.AddPt "Velocity", 4, 0.41, 0.95
'		x.AddPt "Velocity", 5, 0.53, 0.95 '0.982
'		x.AddPt "Velocity", 6, 0.62, 1.0
'		x.AddPt "Velocity", 7, 0.702, 0.968
'		x.AddPt "Velocity", 8, 0.95,  0.968
'		x.AddPt "Velocity", 9, 1.03,  0.945
'		x.AddPt "Velocity", 10, 1.5,  0.945
'
'	Next
'
'	' SetObjects arguments: 1: name of object 2: flipper object: 3: Trigger object around flipper
'    LF.SetObjects "LF", LeftFlipper, TriggerLF
'    RF.SetObjects "RF", RightFlipper, TriggerRF
'End Sub
'
'
'
''*******************************************
'' Mid 80's
'
'Sub InitPolarity()
'   dim x, a : a = Array(LF, RF)
'	for each x in a
'		x.AddPt "Ycoef", 0, RightFlipper.Y-65, 1 'disabled
'		x.AddPt "Ycoef", 1, RightFlipper.Y-11, 1
'		x.enabled = True
'		x.TimeDelay = 80
'		x.DebugOn=False ' prints some info in debugger
'
'		x.AddPt "Polarity", 0, 0, 0
'		x.AddPt "Polarity", 1, 0.05, - 3.7
'		x.AddPt "Polarity", 2, 0.16, - 3.7
'		x.AddPt "Polarity", 3, 0.22, - 0
'		x.AddPt "Polarity", 4, 0.25, - 0
'		x.AddPt "Polarity", 5, 0.3, - 2
'		x.AddPt "Polarity", 6, 0.4, - 3
'		x.AddPt "Polarity", 7, 0.5, - 3.7
'		x.AddPt "Polarity", 8, 0.65, - 2.3
'		x.AddPt "Polarity", 9, 0.75, - 1.5
'		x.AddPt "Polarity", 10, 0.81, - 1
'		x.AddPt "Polarity", 11, 0.88, 0
'		x.AddPt "Polarity", 12, 1.3, 0
'
'		x.AddPt "Velocity", 0, 0, 0.85
'		x.AddPt "Velocity", 1, 0.15, 0.85
'		x.AddPt "Velocity", 2, 0.2, 0.9
'		x.AddPt "Velocity", 3, 0.23, 0.95
'		x.AddPt "Velocity", 4, 0.41, 0.95
'		x.AddPt "Velocity", 5, 0.53, 0.95 '0.982
'		x.AddPt "Velocity", 6, 0.62, 1.0
'		x.AddPt "Velocity", 7, 0.702, 0.968
'		x.AddPt "Velocity", 8, 0.95,  0.968
'		x.AddPt "Velocity", 9, 1.03,  0.945
'		x.AddPt "Velocity", 10, 1.5,  0.945
'
'	Next
'
'	' SetObjects arguments: 1: name of object 2: flipper object: 3: Trigger object around flipper
'    LF.SetObjects "LF", LeftFlipper, TriggerLF
'    RF.SetObjects "RF", RightFlipper, TriggerRF
'End Sub
'
''*******************************************
''  Late 80's early 90's
'
'Sub InitPolarity()
'	dim x, a : a = Array(LF, RF)
'	for each x in a
'		x.AddPt "Ycoef", 0, RightFlipper.Y-65, 1 'disabled
'		x.AddPt "Ycoef", 1, RightFlipper.Y-11, 1
'		x.enabled = True
'		x.TimeDelay = 60
'		x.DebugOn=False ' prints some info in debugger
'
'		x.AddPt "Polarity", 0, 0, 0
'		x.AddPt "Polarity", 1, 0.05, - 5
'		x.AddPt "Polarity", 2, 0.16, - 5
'		x.AddPt "Polarity", 3, 0.22, - 0
'		x.AddPt "Polarity", 4, 0.25, - 0
'		x.AddPt "Polarity", 5, 0.3, - 2
'		x.AddPt "Polarity", 6, 0.4, - 3
'		x.AddPt "Polarity", 7, 0.5, - 4.0
'		x.AddPt "Polarity", 8, 0.7, - 3.5
'		x.AddPt "Polarity", 9, 0.75, - 3.0
'		x.AddPt "Polarity", 10, 0.8, - 2.5
'		x.AddPt "Polarity", 11, 0.85, - 2.0
'		x.AddPt "Polarity", 12, 0.9, - 1.5
'		x.AddPt "Polarity", 13, 0.95, - 1.0
'		x.AddPt "Polarity", 14, 1, - 0.5
'		x.AddPt "Polarity", 15, 1.1, 0
'		x.AddPt "Polarity", 16, 1.3, 0
'
'		x.AddPt "Velocity", 0, 0, 0.85
'		x.AddPt "Velocity", 1, 0.15, 0.85
'		x.AddPt "Velocity", 2, 0.2, 0.9
'		x.AddPt "Velocity", 3, 0.23, 0.95
'		x.AddPt "Velocity", 4, 0.41, 0.95
'		x.AddPt "Velocity", 5, 0.53, 0.95 '0.982
'		x.AddPt "Velocity", 6, 0.62, 1.0
'		x.AddPt "Velocity", 7, 0.702, 0.968
'		x.AddPt "Velocity", 8, 0.95,  0.968
'		x.AddPt "Velocity", 9, 1.03,  0.945
'		x.AddPt "Velocity", 10, 1.5,  0.945

'	Next
'
'	' SetObjects arguments: 1: name of object 2: flipper object: 3: Trigger object around flipper
'	LF.SetObjects "LF", LeftFlipper, TriggerLF
'	RF.SetObjects "RF", RightFlipper, TriggerRF
'End Sub

'*******************************************
' Early 90's and after

Sub InitPolarity()
	Dim x, a
	a = Array(LF, RF)
	For Each x In a
		x.AddPt "Ycoef", 0, RightFlipper.Y-65, 1 'disabled
		x.AddPt "Ycoef", 1, RightFlipper.Y-11, 1
		x.enabled = True
		x.TimeDelay = 60
		x.DebugOn=False ' prints some info in debugger

		x.AddPt "Polarity", 0, 0, 0
		x.AddPt "Polarity", 1, 0.05, - 5.5
		x.AddPt "Polarity", 2, 0.16, - 5.5
		x.AddPt "Polarity", 3, 0.20, - 0.75
		x.AddPt "Polarity", 4, 0.25, - 1.25
		x.AddPt "Polarity", 5, 0.3, - 1.75
		x.AddPt "Polarity", 6, 0.4, - 3.5
		x.AddPt "Polarity", 7, 0.5, - 5.25
		x.AddPt "Polarity", 8, 0.7, - 4.0
		x.AddPt "Polarity", 9, 0.75, - 3.5
		x.AddPt "Polarity", 10, 0.8, - 3.0
		x.AddPt "Polarity", 11, 0.85, - 2.5
		x.AddPt "Polarity", 12, 0.9, - 2.0
		x.AddPt "Polarity", 13, 0.95, - 1.5
		x.AddPt "Polarity", 14, 1, - 1.0
		x.AddPt "Polarity", 15, 1.05, -0.5
		x.AddPt "Polarity", 16, 1.1, 0
		x.AddPt "Polarity", 17, 1.3, 0

		x.AddPt "Velocity", 0, 0, 0.85
		x.AddPt "Velocity", 1, 0.23, 0.85
		x.AddPt "Velocity", 2, 0.27, 1
		x.AddPt "Velocity", 3, 0.3, 1
		x.AddPt "Velocity", 4, 0.35, 1
		x.AddPt "Velocity", 5, 0.6, 1 '0.982
		x.AddPt "Velocity", 6, 0.62, 1.0
		x.AddPt "Velocity", 7, 0.702, 0.968
		x.AddPt "Velocity", 8, 0.95,  0.968
		x.AddPt "Velocity", 9, 1.03,  0.945
		x.AddPt "Velocity", 10, 1.5,  0.945

	Next
	
	' SetObjects arguments: 1: name of object 2: flipper object: 3: Trigger object around flipper
	LF.SetObjects "LF", LeftFlipper, TriggerLF
	RF.SetObjects "RF", RightFlipper, TriggerRF
End Sub

'******************************************************
'  FLIPPER CORRECTION FUNCTIONS
'******************************************************

' modified 2023 by nFozzy
' Removed need for 'endpoint' objects
' Added 'createvents' type thing for TriggerLF / TriggerRF triggers.
' Removed AddPt function which complicated setup imo
' made DebugOn do something (prints some stuff in debugger)
'   Otherwise it should function exactly the same as before\
' modified 2024 by rothbauerw
' Added Reprocessballs for flipper collisions (LF.Reprocessballs Activeball and RF.Reprocessballs Activeball must be added to the flipper collide subs
' Improved handling to remove correction for backhand shots when the flipper is raised

Class FlipperPolarity
	Public DebugOn, Enabled
	Private FlipAt		'Timer variable (IE 'flip at 723,530ms...)
	Public TimeDelay		'delay before trigger turns off and polarity is disabled
	Private Flipper, FlipperStart, FlipperEnd, FlipperEndY, LR, PartialFlipCoef, FlipStartAngle
	Private Balls(20), balldata(20)
	Private Name
	
	Dim PolarityIn, PolarityOut
	Dim VelocityIn, VelocityOut
	Dim YcoefIn, YcoefOut
	Public Sub Class_Initialize
		ReDim PolarityIn(0)
		ReDim PolarityOut(0)
		ReDim VelocityIn(0)
		ReDim VelocityOut(0)
		ReDim YcoefIn(0)
		ReDim YcoefOut(0)
		Enabled = True
		TimeDelay = 50
		LR = 1
		Dim x
		For x = 0 To UBound(balls)
			balls(x) = Empty
			Set Balldata(x) = new SpoofBall
		Next
	End Sub
	
	Public Sub SetObjects(aName, aFlipper, aTrigger)
		
		If TypeName(aName) <> "String" Then MsgBox "FlipperPolarity: .SetObjects error: first argument must be a String (And name of Object). Found:" & TypeName(aName) End If
		If TypeName(aFlipper) <> "Flipper" Then MsgBox "FlipperPolarity: .SetObjects error: Second argument must be a flipper. Found:" & TypeName(aFlipper) End If
		If TypeName(aTrigger) <> "Trigger" Then MsgBox "FlipperPolarity: .SetObjects error: third argument must be a trigger. Found:" & TypeName(aTrigger) End If
		If aFlipper.EndAngle > aFlipper.StartAngle Then LR = -1 Else LR = 1 End If
		Name = aName
		Set Flipper = aFlipper
		FlipperStart = aFlipper.x
		FlipperEnd = Flipper.Length * Sin((Flipper.StartAngle / 57.295779513082320876798154814105)) + Flipper.X ' big floats for degree to rad conversion
		FlipperEndY = Flipper.Length * Cos(Flipper.StartAngle / 57.295779513082320876798154814105)*-1 + Flipper.Y
		
		Dim str
		str = "Sub " & aTrigger.name & "_Hit() : " & aName & ".AddBall ActiveBall : End Sub'"
		ExecuteGlobal(str)
		str = "Sub " & aTrigger.name & "_UnHit() : " & aName & ".PolarityCorrect ActiveBall : End Sub'"
		ExecuteGlobal(str)
		
	End Sub
	
	' Legacy: just no op
	Public Property Let EndPoint(aInput)
		
	End Property
	
	Public Sub AddPt(aChooseArray, aIDX, aX, aY) 'Index #, X position, (in) y Position (out)
		Select Case aChooseArray
			Case "Polarity"
				ShuffleArrays PolarityIn, PolarityOut, 1
				PolarityIn(aIDX) = aX
				PolarityOut(aIDX) = aY
				ShuffleArrays PolarityIn, PolarityOut, 0
			Case "Velocity"
				ShuffleArrays VelocityIn, VelocityOut, 1
				VelocityIn(aIDX) = aX
				VelocityOut(aIDX) = aY
				ShuffleArrays VelocityIn, VelocityOut, 0
			Case "Ycoef"
				ShuffleArrays YcoefIn, YcoefOut, 1
				YcoefIn(aIDX) = aX
				YcoefOut(aIDX) = aY
				ShuffleArrays YcoefIn, YcoefOut, 0
		End Select
	End Sub
	
	Public Sub AddBall(aBall)
		Dim x
		For x = 0 To UBound(balls)
			If IsEmpty(balls(x)) Then
				Set balls(x) = aBall
				Exit Sub
			End If
		Next
	End Sub
	
	Private Sub RemoveBall(aBall)
		Dim x
		For x = 0 To UBound(balls)
			If TypeName(balls(x) ) = "IBall" Then
				If aBall.ID = Balls(x).ID Then
					balls(x) = Empty
					Balldata(x).Reset
				End If
			End If
		Next
	End Sub
	
	Public Sub Fire()
		Flipper.RotateToEnd
		processballs
	End Sub
	
	Public Property Get Pos 'returns % position a ball. For debug stuff.
		Dim x
		For x = 0 To UBound(balls)
			If Not IsEmpty(balls(x)) Then
				pos = pSlope(Balls(x).x, FlipperStart, 0, FlipperEnd, 1)
			End If
		Next
	End Property
	
	Public Sub ProcessBalls() 'save data of balls in flipper range
		FlipAt = GameTime
		Dim x
		For x = 0 To UBound(balls)
			If Not IsEmpty(balls(x)) Then
				balldata(x).Data = balls(x)
			End If
		Next
		FlipStartAngle = Flipper.currentangle
		PartialFlipCoef = ((Flipper.StartAngle - Flipper.CurrentAngle) / (Flipper.StartAngle - Flipper.EndAngle))
		PartialFlipCoef = abs(PartialFlipCoef-1)
	End Sub

	Public Sub ReProcessBalls(aBall) 'save data of balls in flipper range
		If FlipperOn() Then
			Dim x
			For x = 0 To UBound(balls)
				If Not IsEmpty(balls(x)) Then
					if balls(x).ID = aBall.ID Then
						If isempty(balldata(x).ID) Then
							balldata(x).Data = balls(x)
						End If
					End If
				End If
			Next
		End If
	End Sub

	'Timer shutoff for polaritycorrect
	Private Function FlipperOn()
		If GameTime < FlipAt+TimeDelay Then
			FlipperOn = True
		End If
	End Function
	
	Public Sub PolarityCorrect(aBall)
		If FlipperOn() Then
			Dim tmp, BallPos, x, IDX, Ycoef, BalltoFlip, BalltoBase, NoCorrection, checkHit
			Ycoef = 1
			
			'y safety Exit
			If aBall.VelY > -8 Then 'ball going down
				RemoveBall aBall
				Exit Sub
			End If
			
			'Find balldata. BallPos = % on Flipper
			For x = 0 To UBound(Balls)
				If aBall.id = BallData(x).id And Not IsEmpty(BallData(x).id) Then
					idx = x
					BallPos = PSlope(BallData(x).x, FlipperStart, 0, FlipperEnd, 1)
					BalltoFlip = DistanceFromFlipperAngle(BallData(x).x, BallData(x).y, Flipper, FlipStartAngle)
					If ballpos > 0.65 Then  Ycoef = LinearEnvelope(BallData(x).Y, YcoefIn, YcoefOut)								'find safety coefficient 'ycoef' data
				End If
			Next
			
			If BallPos = 0 Then 'no ball data meaning the ball is entering and exiting pretty close to the same position, use current values.
				BallPos = PSlope(aBall.x, FlipperStart, 0, FlipperEnd, 1)
				If ballpos > 0.65 Then  Ycoef = LinearEnvelope(aBall.Y, YcoefIn, YcoefOut)												'find safety coefficient 'ycoef' data
				NoCorrection = 1
			Else
				checkHit = 50 + (20 * BallPos) 

				If BalltoFlip > checkHit or (PartialFlipCoef < 0.5 and BallPos > 0.22) Then
					NoCorrection = 1
				Else
					NoCorrection = 0
				End If
			End If
			
			'Velocity correction
			If Not IsEmpty(VelocityIn(0) ) Then
				Dim VelCoef
				VelCoef = LinearEnvelope(BallPos, VelocityIn, VelocityOut)
				
				'If partialflipcoef < 1 Then VelCoef = PSlope(partialflipcoef, 0, 1, 1, VelCoef)
				
				If Enabled Then aBall.Velx = aBall.Velx*VelCoef
				If Enabled Then aBall.Vely = aBall.Vely*VelCoef
			End If
			
			'Polarity Correction (optional now)
			If Not IsEmpty(PolarityIn(0) ) Then
				Dim AddX
				AddX = LinearEnvelope(BallPos, PolarityIn, PolarityOut) * LR
				
				If Enabled and NoCorrection = 0 Then aBall.VelX = aBall.VelX + 1 * (AddX*ycoef*PartialFlipcoef*VelCoef)
			End If
			If DebugOn Then debug.print "PolarityCorrect" & " " & Name & " @ " & GameTime & " " & Round(BallPos*100) & "%" & " AddX:" & Round(AddX,2) & " Vel%:" & Round(VelCoef*100)
		End If
		RemoveBall aBall
	End Sub
End Class

'******************************************************
'  FLIPPER POLARITY AND RUBBER DAMPENER SUPPORTING FUNCTIONS
'******************************************************

' Used for flipper correction and rubber dampeners
Sub ShuffleArray(ByRef aArray, byVal offset) 'shuffle 1d array
	Dim x, aCount
	aCount = 0
	ReDim a(UBound(aArray) )
	For x = 0 To UBound(aArray)		'Shuffle objects in a temp array
		If Not IsEmpty(aArray(x) ) Then
			If IsObject(aArray(x)) Then
				Set a(aCount) = aArray(x)
			Else
				a(aCount) = aArray(x)
			End If
			aCount = aCount + 1
		End If
	Next
	If offset < 0 Then offset = 0
	ReDim aArray(aCount-1+offset)		'Resize original array
	For x = 0 To aCount-1				'set objects back into original array
		If IsObject(a(x)) Then
			Set aArray(x) = a(x)
		Else
			aArray(x) = a(x)
		End If
	Next
End Sub

' Used for flipper correction and rubber dampeners
Sub ShuffleArrays(aArray1, aArray2, offset)
	ShuffleArray aArray1, offset
	ShuffleArray aArray2, offset
End Sub

' Used for flipper correction, rubber dampeners, and drop targets
Function BallSpeed(ball) 'Calculates the ball speed
	BallSpeed = Sqr(ball.VelX^2 + ball.VelY^2 + ball.VelZ^2)
End Function

' Used for flipper correction and rubber dampeners
Function PSlope(Input, X1, Y1, X2, Y2)		'Set up line via two points, no clamping. Input X, output Y
	Dim x, y, b, m
	x = input
	m = (Y2 - Y1) / (X2 - X1)
	b = Y2 - m*X2
	Y = M*x+b
	PSlope = Y
End Function

' Used for flipper correction
Class spoofball
	Public X, Y, Z, VelX, VelY, VelZ, ID, Mass, Radius
	Public Property Let Data(aBall)
		With aBall
			x = .x
			y = .y
			z = .z
			velx = .velx
			vely = .vely
			velz = .velz
			id = .ID
			mass = .mass
			radius = .radius
		End With
	End Property
	Public Sub Reset()
		x = Empty
		y = Empty
		z = Empty
		velx = Empty
		vely = Empty
		velz = Empty
		id = Empty
		mass = Empty
		radius = Empty
	End Sub
End Class

' Used for flipper correction and rubber dampeners
Function LinearEnvelope(xInput, xKeyFrame, yLvl)
	Dim y 'Y output
	Dim L 'Line
	'find active line
	Dim ii
	For ii = 1 To UBound(xKeyFrame)
		If xInput <= xKeyFrame(ii) Then
			L = ii
			Exit For
		End If
	Next
	If xInput > xKeyFrame(UBound(xKeyFrame) ) Then L = UBound(xKeyFrame)		'catch line overrun
	Y = pSlope(xInput, xKeyFrame(L-1), yLvl(L-1), xKeyFrame(L), yLvl(L) )
	
	If xInput <= xKeyFrame(LBound(xKeyFrame) ) Then Y = yLvl(LBound(xKeyFrame) )		 'Clamp lower
	If xInput >= xKeyFrame(UBound(xKeyFrame) ) Then Y = yLvl(UBound(xKeyFrame) )		'Clamp upper
	
	LinearEnvelope = Y
End Function

'******************************************************
'  FLIPPER TRICKS
'******************************************************
' To add the flipper tricks you must
'	 - Include a call to FlipperCradleCollision from within OnBallBallCollision subroutine
'	 - Include a call the CheckLiveCatch from the LeftFlipper_Collide and RightFlipper_Collide subroutines
'	 - Include FlipperActivate and FlipperDeactivate in the Flipper solenoid subs

RightFlipper.timerinterval = 1
Rightflipper.timerenabled = True

Sub RightFlipper_timer()
	FlipperTricks LeftFlipper, LFPress, LFCount, LFEndAngle, LFState
	FlipperTricks RightFlipper, RFPress, RFCount, RFEndAngle, RFState
	FlipperNudge RightFlipper, RFEndAngle, RFEOSNudge, LeftFlipper, LFEndAngle
	FlipperNudge LeftFlipper, LFEndAngle, LFEOSNudge,  RightFlipper, RFEndAngle
	FlipperTricks RightFlipper001, RFPress1, RFCount1, RFEndAngle1, RFState1 'upper flipper
	'flipper shadows (were in LeftFlipper_Timer / RightFlipper_Timer)
	FlipperLSh.RotZ = LeftFlipper.CurrentAngle
	FlipGlowL.RotZ = LeftFlipper.CurrentAngle : FlipGlowR.RotZ = RightFlipper.CurrentAngle : FlipGlowU.RotZ = RightFlipper001.CurrentAngle
	FlipperRSh.RotZ = RightFlipper.CurrentAngle
End Sub

Dim LFEOSNudge, RFEOSNudge

Sub FlipperNudge(Flipper1, Endangle1, EOSNudge1, Flipper2, EndAngle2)
	Dim b
	Dim gBOT 'local on purpose: the global gBot belongs to GLF and leaves out the captive and Newton balls
	
	If Flipper1.currentangle = Endangle1 And EOSNudge1 <> 1 Then
		EOSNudge1 = 1
		'   debug.print Flipper1.currentangle &" = "& Endangle1 &"--"& Flipper2.currentangle &" = "& EndAngle2
		If Flipper2.currentangle = EndAngle2 Then
			gBOT = GetBalls
			For b = 0 To UBound(gBOT)
				If FlipperTrigger(gBOT(b).x, gBOT(b).y, Flipper1) Then
					'Debug.Print "ball in flip1. exit"
					Exit Sub
				End If
			Next
			For b = 0 To UBound(gBOT)
				If FlipperTrigger(gBOT(b).x, gBOT(b).y, Flipper2) Then
					gBOT(b).velx = gBOT(b).velx / 1.3
					gBOT(b).vely = gBOT(b).vely - 0.5
				End If
			Next
		End If
	Else
		If Abs(Flipper1.currentangle) > Abs(EndAngle1) + 30 Then EOSNudge1 = 0
	End If
End Sub


Dim FCCDamping: FCCDamping = 0.4

Sub FlipperCradleCollision(ball1, ball2, velocity)
	if velocity < 0.7 then exit sub		'filter out gentle collisions
    Dim DoDamping, coef
    DoDamping = false
    'Check left flipper
    If LeftFlipper.currentangle = LFEndAngle Then
		If FlipperTrigger(ball1.x, ball1.y, LeftFlipper) OR FlipperTrigger(ball2.x, ball2.y, LeftFlipper) Then DoDamping = true
    End If
    'Check right flipper
    If RightFlipper.currentangle = RFEndAngle Then
		If FlipperTrigger(ball1.x, ball1.y, RightFlipper) OR FlipperTrigger(ball2.x, ball2.y, RightFlipper) Then DoDamping = true
    End If
    If DoDamping Then
		coef = FCCDamping
        ball1.velx = ball1.velx * coef: ball1.vely = ball1.vely * coef: ball1.velz = ball1.velz * coef
        ball2.velx = ball2.velx * coef: ball2.vely = ball2.vely * coef: ball2.velz = ball2.velz * coef
    End If
End Sub
	




'*************************************************
'  Check ball distance from Flipper for Rem
'*************************************************

Function Distance(ax,ay,bx,by)
	Distance = Sqr((ax - bx) ^ 2 + (ay - by) ^ 2)
End Function

Function DistancePL(px,py,ax,ay,bx,by) 'Distance between a point and a line where point Is px,py
	DistancePL = Abs((by - ay) * px - (bx - ax) * py + bx * ay - by * ax) / Distance(ax,ay,bx,by)
End Function

Function Radians(Degrees)
	Radians = Degrees * PI / 180
End Function

Function AnglePP(ax,ay,bx,by)
	AnglePP = Atn2((by - ay),(bx - ax)) * 180 / PI
End Function

Function DistanceFromFlipper(ballx, bally, Flipper)
	DistanceFromFlipper = DistancePL(ballx, bally, Flipper.x, Flipper.y, Cos(Radians(Flipper.currentangle + 90)) + Flipper.x, Sin(Radians(Flipper.currentangle + 90)) + Flipper.y)
End Function

Function DistanceFromFlipperAngle(ballx, bally, Flipper, Angle)
	DistanceFromFlipperAngle = DistancePL(ballx, bally, Flipper.x, Flipper.y, Cos(Radians(Angle + 90)) + Flipper.x, Sin(Radians(angle + 90)) + Flipper.y)
End Function

Function FlipperTrigger(ballx, bally, Flipper)
	Dim DiffAngle
	DiffAngle = Abs(Flipper.currentangle - AnglePP(Flipper.x, Flipper.y, ballx, bally) - 90)
	If DiffAngle > 180 Then DiffAngle = DiffAngle - 360
	
	If DistanceFromFlipper(ballx,bally,Flipper) < 48 And DiffAngle <= 90 And Distance(ballx,bally,Flipper.x,Flipper.y) < Flipper.Length Then
		FlipperTrigger = True
	Else
		FlipperTrigger = False
	End If
End Function

'*************************************************
'  End - Check ball distance from Flipper for Rem
'*************************************************

Dim LFPress, RFPress, LFCount, RFCount
Dim LFState, RFState
Dim RFPress1, RFCount1, RFState1, RFEndAngle1 'upper flipper, RightFlipper001
Dim EOST, EOSA,Frampup, FElasticity,FReturn
Dim RFEndAngle, LFEndAngle

Const FlipperCoilRampupMode = 0 '0 = fast, 1 = medium, 2 = slow (tap passes should work)

LFState = 1
RFState = 1
RFState1 = 1
EOST = leftflipper.eostorque
EOSA = leftflipper.eostorqueangle
Frampup = LeftFlipper.rampup
FElasticity = LeftFlipper.elasticity
FReturn = LeftFlipper.return
'Const EOSTnew = 1.5 'EM's to late 80's - new recommendation by rothbauerw (previously 1)
Const EOSTnew = 1.2 '90's and later - new recommendation by rothbauerw (previously 0.8)
Const EOSAnew = 1
Const EOSRampup = 0
Dim SOSRampup
Select Case FlipperCoilRampupMode
	Case 0
		SOSRampup = 2.5
	Case 1
		SOSRampup = 6
	Case 2
		SOSRampup = 8.5
End Select

Const LiveCatch = 16
Const LiveElasticity = 0.45
Const SOSEM = 0.815
'Const EOSReturn = 0.055  'EM's
'Const EOSReturn = 0.045  'late 70's to mid 80's
'Const EOSReturn = 0.035  'mid 80's to early 90's
Const EOSReturn = 0.025  'mid 90's and later

LFEndAngle = Leftflipper.endangle
RFEndAngle = RightFlipper.endangle
RFEndAngle1 = RightFlipper001.endangle

Sub FlipperActivate(Flipper, FlipperPress)
	FlipperPress = 1
	Flipper.Elasticity = FElasticity
	
	Flipper.eostorque = EOST
	Flipper.eostorqueangle = EOSA
End Sub

Sub FlipperDeactivate(Flipper, FlipperPress)
	FlipperPress = 0
	Flipper.eostorqueangle = EOSA
	Flipper.eostorque = EOST * EOSReturn / FReturn
	
	If Abs(Flipper.currentangle) <= Abs(Flipper.endangle) + 0.1 Then
		Dim b, gBOT
		gBOT = GetBalls
		
		For b = 0 To UBound(gBOT)
			If Distance(gBOT(b).x, gBOT(b).y, Flipper.x, Flipper.y) < 55 Then 'check for cradle
				If gBOT(b).vely >= - 0.4 Then gBOT(b).vely =  - 0.4
			End If
		Next
	End If
End Sub

Sub FlipperTricks (Flipper, FlipperPress, FCount, FEndAngle, FState)
	Dim Dir
	Dir = Flipper.startangle / Abs(Flipper.startangle) '-1 for Right Flipper
	
	If Abs(Flipper.currentangle) > Abs(Flipper.startangle) - 0.05 Then
		If FState <> 1 Then
			Flipper.rampup = SOSRampup
			Flipper.endangle = FEndAngle - 3 * Dir
			Flipper.Elasticity = FElasticity * SOSEM
			FCount = 0
			FState = 1
		End If
	ElseIf Abs(Flipper.currentangle) <= Abs(Flipper.endangle) And FlipperPress = 1 Then
		If FCount = 0 Then FCount = GameTime
		
		If FState <> 2 Then
			Flipper.eostorqueangle = EOSAnew
			Flipper.eostorque = EOSTnew
			Flipper.rampup = EOSRampup
			Flipper.endangle = FEndAngle
			FState = 2
		End If
	ElseIf Abs(Flipper.currentangle) > Abs(Flipper.endangle) + 0.01 And FlipperPress = 1 Then
		If FState <> 3 Then
			Flipper.eostorque = EOST
			Flipper.eostorqueangle = EOSA
			Flipper.rampup = Frampup
			Flipper.Elasticity = FElasticity
			FState = 3
		End If
	End If
End Sub

Const LiveDistanceMin = 5  'minimum distance In vp units from flipper base live catch dampening will occur
Const LiveDistanceMax = 114 'maximum distance in vp units from flipper base live catch dampening will occur (tip protection)
Const BaseDampen = 0.55

Sub CheckLiveCatch(ball, Flipper, FCount, parm) 'Experimental new live catch
    Dim Dir, LiveDist
    Dir = Flipper.startangle / Abs(Flipper.startangle)    '-1 for Right Flipper
    Dim LiveCatchBounce   'If live catch is not perfect, it won't freeze ball totally
    Dim CatchTime
    CatchTime = GameTime - FCount
    LiveDist = Abs(Flipper.x - ball.x)

    If CatchTime <= LiveCatch And parm > 3 And LiveDist > LiveDistanceMin And LiveDist < LiveDistanceMax Then
        If CatchTime <= LiveCatch * 0.5 Then   'Perfect catch only when catch time happens in the beginning of the window
            LiveCatchBounce = 0
        Else
            LiveCatchBounce = Abs((LiveCatch / 2) - CatchTime)  'Partial catch when catch happens a bit late
        End If
        
        If LiveCatchBounce = 0 And ball.velx * Dir > 0 And LiveDist > 30 Then ball.velx = 0

        If ball.velx * Dir > 0 And LiveDist < 30 Then
            ball.velx = BaseDampen * ball.velx
            ball.vely = BaseDampen * ball.vely
            ball.angmomx = BaseDampen * ball.angmomx
            ball.angmomy = BaseDampen * ball.angmomy
            ball.angmomz = BaseDampen * ball.angmomz
        Elseif LiveDist > 30 Then
            ball.vely = LiveCatchBounce * (32 / LiveCatch) ' Multiplier for inaccuracy bounce
            ball.angmomx = 0
            ball.angmomy = 0
            ball.angmomz = 0
        End If
    Else
        If Abs(Flipper.currentangle) <= Abs(Flipper.endangle) + 1 Then FlippersD.Dampenf ActiveBall, parm
    End If
End Sub

'******************************************************
'****  END FLIPPER CORRECTIONS
'******************************************************





'******************************************************
' 	ZDMP:  RUBBER  DAMPENERS
'******************************************************
' These are data mined bounce curves,
' dialed in with the in-game elasticity as much as possible to prevent angle / spin issues.
' Requires tracking ballspeed to calculate COR

Sub dPosts_Hit(idx)
	RubbersD.dampen ActiveBall
	TargetBouncer ActiveBall, 1
End Sub

Sub dSleeves_Hit(idx)
	SleevesD.Dampen ActiveBall
	TargetBouncer ActiveBall, 0.7
End Sub

Dim RubbersD				'frubber
Set RubbersD = New Dampener
RubbersD.name = "Rubbers"
RubbersD.debugOn = False	'shows info in textbox "TBPout"
RubbersD.Print = False	  'debug, reports In debugger (In vel, out cor); cor bounce curve (linear)

'for best results, try to match in-game velocity as closely as possible to the desired curve
'   RubbersD.addpoint 0, 0, 0.935   'point# (keep sequential), ballspeed, CoR (elasticity)
RubbersD.addpoint 0, 0, 1.1		 'point# (keep sequential), ballspeed, CoR (elasticity)
RubbersD.addpoint 1, 3.77, 0.97
RubbersD.addpoint 2, 5.76, 0.967	'dont take this as gospel. if you can data mine rubber elasticitiy, please help!
RubbersD.addpoint 3, 15.84, 0.874
RubbersD.addpoint 4, 56, 0.64	   'there's clamping so interpolate up to 56 at least

Dim SleevesD	'this is just rubber but cut down to 85%...
Set SleevesD = New Dampener
SleevesD.name = "Sleeves"
SleevesD.debugOn = False	'shows info in textbox "TBPout"
SleevesD.Print = False	  'debug, reports In debugger (In vel, out cor)
SleevesD.CopyCoef RubbersD, 0.85

'######################### Add new FlippersD Profile
'######################### Adjust these values to increase or lessen the elasticity

Dim FlippersD
Set FlippersD = New Dampener
FlippersD.name = "Flippers"
FlippersD.debugOn = False
FlippersD.Print = False
FlippersD.addpoint 0, 0, 1.1
FlippersD.addpoint 1, 3.77, 0.99
FlippersD.addpoint 2, 6, 0.99

Class Dampener
	Public Print, debugOn   'tbpOut.text
	Public name, Threshold  'Minimum threshold. Useful for Flippers, which don't have a hit threshold.
	Public ModIn, ModOut
	Private Sub Class_Initialize
		ReDim ModIn(0)
		ReDim Modout(0)
	End Sub
	
	Public Sub AddPoint(aIdx, aX, aY)
		ShuffleArrays ModIn, ModOut, 1
		ModIn(aIDX) = aX
		ModOut(aIDX) = aY
		ShuffleArrays ModIn, ModOut, 0
		If GameTime > 100 Then Report
	End Sub
	
	Public Sub Dampen(aBall)
		If threshold Then
			If BallSpeed(aBall) < threshold Then Exit Sub
		End If
		Dim RealCOR, DesiredCOR, str, coef
		DesiredCor = LinearEnvelope(cor.ballvel(aBall.id), ModIn, ModOut )
		RealCOR = BallSpeed(aBall) / (cor.ballvel(aBall.id) + 0.0001)
		coef = desiredcor / realcor
		If debugOn Then str = name & " In vel:" & Round(cor.ballvel(aBall.id),2 ) & vbNewLine & "desired cor: " & Round(desiredcor,4) & vbNewLine & _
		"actual cor: " & Round(realCOR,4) & vbNewLine & "ballspeed coef: " & Round(coef, 3) & vbNewLine
		If Print Then Debug.print Round(cor.ballvel(aBall.id),2) & ", " & Round(desiredcor,3)
		
		aBall.velx = aBall.velx * coef
		aBall.vely = aBall.vely * coef
		aBall.velz = aBall.velz * coef
		If debugOn Then TBPout.text = str
	End Sub
	
	Public Sub Dampenf(aBall, parm) 'Rubberizer is handle here
		Dim RealCOR, DesiredCOR, str, coef
		DesiredCor = LinearEnvelope(cor.ballvel(aBall.id), ModIn, ModOut )
		RealCOR = BallSpeed(aBall) / (cor.ballvel(aBall.id) + 0.0001)
		coef = desiredcor / realcor
		If Abs(aball.velx) < 2 And aball.vely < 0 And aball.vely >  - 3.75 Then
			aBall.velx = aBall.velx * coef
			aBall.vely = aBall.vely * coef
		End If
	End Sub
	
	Public Sub CopyCoef(aObj, aCoef) 'alternative addpoints, copy with coef
		Dim x
		For x = 0 To UBound(aObj.ModIn)
			addpoint x, aObj.ModIn(x), aObj.ModOut(x) * aCoef
		Next
	End Sub
	
	Public Sub Report() 'debug, reports all coords in tbPL.text
		If Not debugOn Then Exit Sub
		Dim a1, a2
		a1 = ModIn
		a2 = ModOut
		Dim str, x
		For x = 0 To UBound(a1)
			str = str & x & ": " & Round(a1(x),4) & ", " & Round(a2(x),4) & vbNewLine
		Next
		TBPout.text = str
	End Sub
End Class

'******************************************************
'  TRACK ALL BALL VELOCITIES
'  FOR RUBBER DAMPENER AND DROP TARGETS
'******************************************************

Dim cor
Set cor = New CoRTracker

Class CoRTracker
	Public ballvel, ballvelx, ballvely
	
	Private Sub Class_Initialize
		ReDim ballvel(0)
		ReDim ballvelx(0)
		ReDim ballvely(0)
	End Sub
	
	Public Sub Update()	'tracks in-ball-velocity
		Dim str, b, AllBalls, highestID
		allBalls = GetBalls
		
		For Each b In allballs
			If b.id >= HighestID Then highestID = b.id
		Next
		
		If UBound(ballvel) < highestID Then ReDim ballvel(highestID)	'set bounds
		If UBound(ballvelx) < highestID Then ReDim ballvelx(highestID)	'set bounds
		If UBound(ballvely) < highestID Then ReDim ballvely(highestID)	'set bounds
		
		For Each b In allballs
			ballvel(b.id) = BallSpeed(b)
			ballvelx(b.id) = b.velx
			ballvely(b.id) = b.vely
		Next
	End Sub
End Class



'******************************************************
'****  END PHYSICS DAMPENERS
'******************************************************




'******************************************************
' 	ZBOU: VPW TargetBouncer for targets and posts by Iaakki, Wrd1972, Apophis
'******************************************************

Const TargetBouncerEnabled = 1	  '0 = normal standup targets, 1 = bouncy targets
Const TargetBouncerFactor = 0.9	 'Level of bounces. Recommmended value of 0.7-1

Sub TargetBouncer(aBall,defvalue)
	Dim zMultiplier, vel, vratio
	If TargetBouncerEnabled = 1 And aball.z < 30 Then
		'   debug.print "velx: " & aball.velx & " vely: " & aball.vely & " velz: " & aball.velz
		vel = BallSpeed(aBall)
		If aBall.velx = 0 Then vratio = 1 Else vratio = aBall.vely / aBall.velx
		Select Case Int(Rnd * 6) + 1
			Case 1
				zMultiplier = 0.2 * defvalue
			Case 2
				zMultiplier = 0.25 * defvalue
			Case 3
				zMultiplier = 0.3 * defvalue
			Case 4
				zMultiplier = 0.4 * defvalue
			Case 5
				zMultiplier = 0.45 * defvalue
			Case 6
				zMultiplier = 0.5 * defvalue
		End Select
		aBall.velz = Abs(vel * zMultiplier * TargetBouncerFactor)
		aBall.velx = Sgn(aBall.velx) * Sqr(Abs((vel ^ 2 - aBall.velz ^ 2) / (1 + vratio ^ 2)))
		aBall.vely = aBall.velx * vratio
		'   debug.print "---> velx: " & aball.velx & " vely: " & aball.vely & " velz: " & aball.velz
		'   debug.print "conservation check: " & BallSpeed(aBall)/vel
	End If
End Sub




'******************************************************
'	ZSSC: SLINGSHOT CORRECTION FUNCTIONS by apophis
'******************************************************
' To add these slingshot corrections:
'	 - On the table, add the endpoint primitives that define the two ends of the Slingshot
'	 - Initialize the SlingshotCorrection objects in InitSlingCorrection
'	 - Call the .VelocityCorrect methods from the respective _Slingshot event sub

Dim LS
Set LS = New SlingshotCorrection
Dim RS
Set RS = New SlingshotCorrection

InitSlingCorrection

Sub InitSlingCorrection
	LS.Object = LeftSlingshot
	LS.EndPoint1 = EndPoint1LS
	LS.EndPoint2 = EndPoint2LS
	
	RS.Object = RightSlingshot
	RS.EndPoint1 = EndPoint1RS
	RS.EndPoint2 = EndPoint2RS
	
	'Slingshot angle corrections (pt, BallPos in %, Angle in deg)
	' These values are best guesses. Retune them if needed based on specific table research.
	AddSlingsPt 0, 0.00,    -3
	AddSlingsPt 1, 0.30,    -5
	AddSlingsPt 2, 0.40,	-30
	AddSlingsPt 3, 0.60,	30
	AddSlingsPt 4, 0.70,	5
	AddSlingsPt 5, 1.00,	3
End Sub

Sub AddSlingsPt(idx, aX, aY)		'debugger wrapper for adjusting flipper script In-game
	Dim a
	a = Array(LS,RS)
	Dim x
	For Each x In a
		x.addpoint idx, aX, aY
	Next
End Sub

Class SlingshotCorrection
	Public DebugOn, Enabled
	Private Slingshot, SlingX1, SlingX2, SlingY1, SlingY2
	
	Public ModIn, ModOut
	
	Private Sub Class_Initialize
		ReDim ModIn(0)
		ReDim Modout(0)
		Enabled = True
	End Sub
	
	Public Property Let Object(aInput)
		Set Slingshot = aInput
	End Property
	
	Public Property Let EndPoint1(aInput)
		SlingX1 = aInput.x
		SlingY1 = aInput.y
	End Property
	
	Public Property Let EndPoint2(aInput)
		SlingX2 = aInput.x
		SlingY2 = aInput.y
	End Property
	
	Public Sub AddPoint(aIdx, aX, aY)
		ShuffleArrays ModIn, ModOut, 1
		ModIn(aIDX) = aX
		ModOut(aIDX) = aY
		ShuffleArrays ModIn, ModOut, 0
		If GameTime > 100 Then Report
	End Sub
	
	Public Sub Report() 'debug, reports all coords in tbPL.text
		If Not debugOn Then Exit Sub
		Dim a1, a2
		a1 = ModIn
		a2 = ModOut
		Dim str, x
		For x = 0 To UBound(a1)
			str = str & x & ": " & Round(a1(x),4) & ", " & Round(a2(x),4) & vbNewLine
		Next
		TBPout.text = str
	End Sub
	
	
	Public Sub VelocityCorrect(aBall)
		Dim BallPos, XL, XR, YL, YR
		
		'Assign right and left end points
		If SlingX1 < SlingX2 Then
			XL = SlingX1
			YL = SlingY1
			XR = SlingX2
			YR = SlingY2
		Else
			XL = SlingX2
			YL = SlingY2
			XR = SlingX1
			YR = SlingY1
		End If
		
		'Find BallPos = % on Slingshot
		If Not IsEmpty(aBall.id) Then
			If Abs(XR - XL) > Abs(YR - YL) Then
				BallPos = PSlope(aBall.x, XL, 0, XR, 1)
			Else
				BallPos = PSlope(aBall.y, YL, 0, YR, 1)
			End If
			If BallPos < 0 Then BallPos = 0
			If BallPos > 1 Then BallPos = 1
		End If
		
		'Velocity angle correction
		If Not IsEmpty(ModIn(0) ) Then
			Dim Angle, RotVxVy
			Angle = LinearEnvelope(BallPos, ModIn, ModOut)
			'   debug.print " BallPos=" & BallPos &" Angle=" & Angle
			'   debug.print " BEFORE: aBall.Velx=" & aBall.Velx &" aBall.Vely" & aBall.Vely
			RotVxVy = RotPoint(aBall.Velx,aBall.Vely,Angle)
			If Enabled Then aBall.Velx = RotVxVy(0)
			If Enabled Then aBall.Vely = RotVxVy(1)
			'   debug.print " AFTER: aBall.Velx=" & aBall.Velx &" aBall.Vely" & aBall.Vely
			'   debug.print " "
		End If
	End Sub
End Class



'The CorTimer interval should be 10. Its sole purpose is to update the Cor calculations
CorTimer.Interval = 10
Sub CorTimer_Timer(): TroughDoorUpdate: Cor.Update: End Sub
