
;====================================================================================================;

Idle:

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
PrecisionDown := false
if (SwPreK)
	SwPreEnd("stop")
AqBusy := false
KbBusy := false
MacroPreview := false
MgInPlay := false
settimer, WhTick, off
if (WhStartTick)
	WhEvent("stop")
WhStartTick := 0
settimer, runtime, off
settimer, NavigationShakeFailsafe, off
settimer, BarCalculationFailsafe, off

GuiControl, 1:, StartStopDisplay, ▶ Start
gosub, RefreshRunChip

send {lbutton up}
send {rbutton up}
send {shift up}

tooltip, , , , 6
tooltip, , , , 7
tooltip, , , , 8
tooltip, , , , 9
tooltip, , , , 10
tooltip, , , , 11
tooltip, , , , 12
tooltip, , , , 13
tooltip, , , , 14
tooltip, , , , 15
tooltip, , , , 16
gosub, HideHud
gosub, RefreshHints

return

;====================================================================================================;

RefreshHints:
if (DetTesting)
	return
if (MacroRunning)
	{
	tooltip, Press "%StartStopKey%" to Stop, %TooltipX%, %Tooltip4%, 4
	tooltip, Press "%ReloadKey%" to Reload, %TooltipX%, %Tooltip5%, 5
	tooltip, , , , 6
	}
else
	{
	tooltip, Press "%StartStopKey%" to Start, %TooltipX%, %Tooltip4%, 4
	tooltip, Press "%ReloadKey%" to Reload, %TooltipX%, %Tooltip5%, 5
	tooltip, Press "%ExitKey%" to Exit, %TooltipX%, %Tooltip6%, 6
	}
return
