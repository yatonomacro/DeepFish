
;====================================================================================================;

runtime:
runtimeS++
if (runtimeS >= 60)
	{
	runtimeS := 0
	runtimeM++
	}
if (runtimeM >= 60)
	{
	runtimeM := 0
	runtimeH++
	}


if WinActive("ahk_id " . RobloxHwnd)
	{
	RunDbg := MacroRunning ? "Y" : "N"
	KeyDbg := HotkeysArmed ? "armed" : "OFF"
	tooltip, Runtime: %runtimeH%h %runtimeM%m %runtimeS%s | Running:%RunDbg% Keys:%KeyDbg%, %TooltipX%, %Tooltip2%, 2
	gosub, RefreshHints
	}
else
	{
	if (!CastHolding)
		send {lbutton up}
	send {rbutton up}
	send {shift up}
	RodKeyEnd()
	PrecisionDown := false
	MacroPaused := true
	PausedMs := 0
	while (MacroRunning and !WinActive("ahk_id " . RobloxHwnd))
		{
		if (!WinExist("ahk_id " . RobloxHwnd))
			{
			gosub, ResolveRoblox
			if (!RobloxHwnd)
				{
				tooltip, Waiting for the Roblox window to come back..., %TooltipX%, %Tooltip2%, 2
				sleep 1000
				continue
				}
			}
		WinActivate, ahk_id %RobloxHwnd%
		WinWaitActive, ahk_id %RobloxHwnd%, , 1
		PausedMs := PausedMs + 100
		tooltip, Reclaiming focus - Roblox was not in front, %TooltipX%, %Tooltip2%, 2
		if (!WinActive("ahk_id " . RobloxHwnd))
			sleep 100
		}
	MacroPaused := false
	if (!MacroRunning)
		goto Idle
	}
return

;====================================================================================================;

HotkeyToggle:

if (MacroRunning)
	goto ToggleMacro
if WinActive("DeepFish BETA")
	return
goto ToggleMacro

HotkeyReload:
if (MacroRunning)
	goto DoReload
if WinActive("DeepFish BETA")
	return
goto DoReload

HotkeyExit:
if (MacroRunning)
	goto DoExit
if WinActive("DeepFish BETA")
	return
goto DoExit

ToggleMacro:
if (!MacroRunning and !ReadThisAccepted)
	{
	gosub, ReadThisLockedNotice
	return
	}
if (MacroRunning)
	{
	MacroRunning := false
	MacroPreview := false
	GuiControl, 1:, StartStopDisplay, ▶ Start
	gosub, RefreshRunChip
	settimer, runtime, off
	settimer, NavigationShakeFailsafe, off
	settimer, BarCalculationFailsafe, off
	send {lbutton up}
	send {rbutton up}
	send {shift up}
	RodKeyEnd()
	StopSweepTicks := 0
	settimer, StopSweep, 25
	gosub, StopSweep
	return
	}
MacroRunning := true
LastAutoStop := 0
RodEquippedOnce := false
KbCatches := 0
KbBusy := false
AqNextTick := 0
AqBusy := false
WhStartTick := A_TickCount
WhLastSummary := A_TickCount
GuiControl, 1:, StartStopDisplay, ⏹ Stop
gosub, RefreshRunChip
goto StartMacroFlow

PreviewOrToggle:
if (MacroRunning)
	{
	gosub, ToggleMacro
	return
	}

if (!ReadThisAccepted)
	{
	gosub, ReadThisLockedNotice
	return
	}

if (LastAutoStop and (A_TickCount - LastAutoStop) < 2500)
	{
	LastAutoStop := 0
	gosub, Idle
	return
	}
LastAutoStop := 0

gosub, ResolveRoblox
if (!RobloxHwnd)
	{
	msgbox, 4144, DeepFish, Could not find the Roblox game window. Make sure Roblox is running, then try again.
	return
	}
WinActivate, ahk_id %RobloxHwnd%
WinWaitActive, ahk_id %RobloxHwnd%, , 2
WinMaximize, ahk_id %RobloxHwnd%

gosub, Calculations
MacroPreview := true
gosub, ArmHotkeys
if (!GuiKeepOpen)
	Gui, Hide

return

HotkeyWatch:
if (FreezeActive)
	return
if (!WinExist("DeepFish BETA"))
	gosub, ArmHotkeys
gosub, SyncRunKeys
return

ArmHotkeys:
if (!HotkeysArmed)
	{
	Hotkey, % "$" . StartStopKey, On
	HotkeysArmed := true
	}
gosub, SyncRunKeys
return

SyncRunKeys:
MacroLive := (HotkeysArmed or MacroRunning)
if (MacroLive and !RunKeysArmed)
	{
	Hotkey, % "$" . ReloadKey, On
	Hotkey, % "$" . ExitKey, On
	RunKeysArmed := true
	}
else if (!MacroLive and RunKeysArmed)
	{
	Hotkey, % "$" . ReloadKey, Off
	Hotkey, % "$" . ExitKey, Off
	RunKeysArmed := false
	}
return
