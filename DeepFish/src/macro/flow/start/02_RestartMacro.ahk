
RestartMacro:

if (!MacroRunning)
	goto Idle

if (SwPressK)
	SwPressEnd()
SwWantK := 0
RodKeyEnd()
if (SpecialRod = "Black Fairy")
	FairyReset()
if (SpecialRod = "Recordbreaker")
	RbReset()
send {lbutton up}
send {rbutton up}
if (SwPreK)
	{
	SwPreEnd("restart")
	while (SwParkAt and SwParkWait())
		sleep 5
	}

if (KeeperAuto and !KbBusy and KbCatches >= Round(KeeperEveryCatches))
	gosub, KeeperRun

if (!MacroRunning)
	goto Idle

if (AquariumAuto and !AqBusy and (AqNextTick = 0 or A_TickCount >= AqNextTick))
	gosub, AquariumRun

if (!MacroRunning)
	goto Idle

tooltip, , , , 9

tooltip, Current Task: AutoLookDownCamera, %TooltipX%, %Tooltip7%, 7
if (AutoLookDownCamera == true)
	{
	send {rbutton up}
	sleep %AutoLookDelay%
	mousemove, LookDownX, LookDownY
	tooltip, Action: Position Mouse, %TooltipX%, %Tooltip8%, 8
	sleep %AutoLookDelay%
	send {rbutton down}
	tooltip, Action: Hold Right Click, %TooltipX%, %Tooltip8%, 8
	sleep %AutoLookDelay%
	DllCall("mouse_event", "UInt", 0x01, "UInt", 0, "UInt", 10000)
	tooltip, Action: Move Mouse Down, %TooltipX%, %Tooltip8%, 8
	sleep %AutoLookDelay%
	send {rbutton up}
	tooltip, Action: Release Right Click, %TooltipX%, %Tooltip8%, 8
	sleep %AutoLookDelay%
	mousemove, LookDownX, LookDownY
	tooltip, Action: Position Mouse, %TooltipX%, %Tooltip8%, 8
	sleep %AutoLookDelay%
	}
if (SpecialRod = "Recordbreaker")
	RbCursorPark()
	
if (!MacroRunning)
	goto Idle

tooltip, Current Task: AutoBlurCamera, %TooltipX%, %Tooltip7%, 7
if (AutoBlurCamera == true)
	{
	sleep %AutoBlurDelay%
	send {m}
	tooltip, Action: Press M, %TooltipX%, %Tooltip8%, 8
	sleep %AutoBlurDelay%
	}

if (!MacroRunning)
	goto Idle

if (!CamModeOn and RodSlotKey != "" and !RodEquippedOnce)
	ForceReEquip := true

if (RodSlotKey != "" and (ForceReEquip or (UnstickAfter > 0 and CastFailCount >= UnstickAfter)))
	{
	tooltip, Current Task: Re-equipping Rod (stuck bobber), %TooltipX%, %Tooltip7%, 7
	send {lbutton up}
	send {rbutton up}
	sleep 120
	if (BagSlotKey != "")
		send {%BagSlotKey%}
	else
		send {%RodSlotKey%}
	sleep 400
	send {%RodSlotKey%}
	sleep 600
	CastFailCount := 0
	ForceReEquip := false
	RodEquippedOnce := true
	if (!MacroRunning)
		goto Idle
	}

gosub, TotemMaybeRun
if (!MacroRunning)
	goto Idle
tooltip, Current Task: Casting Rod, %TooltipX%, %Tooltip7%, 7
CastHolding := true
if (CastMode = "Perfect")
	{
	send {lbutton down}
	gosub, PerfectCastRelease
	if (!PCReleased)
		send {lbutton up}
	}
else
	{
	send {lbutton down}
	tooltip, Action: Casting For %HoldRodCastDuration%ms, %TooltipX%, %Tooltip8%, 8
	sleep %HoldRodCastDuration%
	send {lbutton up}
	}
CastHolding := false
if (!MacroRunning)
	goto Idle
tooltip, Action: Waiting For Bobber (%WaitForBobberDelay%ms), %TooltipX%, %Tooltip8%, 8
sleep %WaitForBobberDelay%
if (!MacroRunning)
	goto Idle

if (ShakeMode == "Disabled")
goto BarMinigame
else
goto NavigationShakeMode
