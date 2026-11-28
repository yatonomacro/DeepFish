
;====================================================================================================;

KeeperRun:

KbBusy := true
SetBatchLines, -1
KbLastResult := ""
KbStatus := "opening"
KbRecharged := 0
MouseGetPos, KbSaveX, KbSaveY
send {lbutton up}
send {rbutton up}
tooltip, Current Task: Keeperbound Recharge, %TooltipX%, %Tooltip7%, 7

if (KeeperRelicKey = "")
	{
	KbLastResult := "no relic key set"
	goto KeeperBail
	}
if (RobloxHwnd)
	{
	WinActivate, ahk_id %RobloxHwnd%
	WinWaitActive, ahk_id %RobloxHwnd%, , 3
	sleep 300
	}

gosub, KeeperClearDialog

KbWant := Round(KeeperRecharges)
if (KbWant < 1)
	KbWant := 1
if (KbWant > 20)
	KbWant := 20

KbManual := (KbSpot("enchant", KbEx, KbEy) and KbSpot("confirm", KbCx, KbCy))
KbStatus := "recharging"

if (KbManual)
	{
	tooltip, Action: Open Inventory, %TooltipX%, %Tooltip8%, 8
	KbKey(KeeperInvKey)
	sleep %KeeperOpenDelay%

	tooltip, Action: Equip Relic, %TooltipX%, %Tooltip8%, 8
	KbKey(KeeperRelicKey)
	sleep %KeeperStepDelay%

	KbI := 0
	while (KbI < KbWant and MacroRunning)
		{
		KbI++
		tooltip, Action: Enchant Rod, %TooltipX%, %Tooltip8%, 8
		KbTapSaved(KbEx, KbEy)
		sleep %KeeperStepDelay%
		tooltip, Action: Confirm, %TooltipX%, %Tooltip8%, 8
		KbTapSaved(KbCx, KbCy)
		sleep %KeeperStepDelay%
		KbRecharged++
		if (KbI < KbWant)
			sleep %KeeperBetweenDelay%
		}
	KbLastResult := "pressed " . KbRecharged . " of " . KbWant
	goto KeeperBail
	}

; ---- no saved positions: find the buttons instead ------------------------------------------
tooltip, Action: Open Inventory, %TooltipX%, %Tooltip8%, 8
if (!KbWaitFor("enchant", KbEx, KbEy, 700))
	{
	KbKey(KeeperInvKey)
	if (!KbWaitFor("enchant", KbEx, KbEy, KeeperOpenDelay + 3000))
		{
		KbKey(KeeperInvKey)
		if (!KbWaitFor("enchant", KbEx, KbEy, KeeperOpenDelay + 3000))
			{
			KbLastResult := "could not open the inventory"
			goto KeeperBail
			}
		}
	}

tooltip, Action: Equip Relic, %TooltipX%, %Tooltip8%, 8
KbKey(KeeperRelicKey)
sleep %KeeperStepDelay%

KbGuard := 0
Loop
	{
	KbGuard++
	if (KbGuard > 24 or !MacroRunning or KbRecharged >= KbWant)
		break
	tooltip, Action: Enchant Rod, %TooltipX%, %Tooltip8%, 8
	KbTap(KbEx, KbEy)
	if (!KbWaitFor("confirm", KbCx, KbCy, 3500))
		{
		KbLastResult := "Enchant Rod did nothing - try setting the button positions"
		break
		}
	sleep 300
	tooltip, Action: Confirm, %TooltipX%, %Tooltip8%, 8
	KbTap(KbCx, KbCy)
	sleep %KeeperStepDelay%
	if (!KbGone("confirm", 3000))
		gosub, KeeperClearDialog
	KbRecharged++
	KbLastResult := ""
	if (KbRecharged < KbWant)
		sleep %KeeperBetweenDelay%
	}
if (KbLastResult != "")
	KbLastResult := "recharged " . KbRecharged . " of " . KbWant . " - " . KbLastResult
else
	KbLastResult := "recharged " . KbRecharged . " of " . KbWant

KeeperBail:
gosub, KeeperClearDialog
tooltip, Action: Close Inventory, %TooltipX%, %Tooltip8%, 8
KbGuard := 0
while (KbGuard < 4)
	{
	KbGuard++
	if (KbGone("enchant", 1200))
		break
	KbKey(KeeperInvKey)
	sleep %KeeperOpenDelay%
	}
if (!KbGone("enchant", 1200))
	KbLastResult .= " (inventory still open)"

tooltip, Action: Select Rod, %TooltipX%, %Tooltip8%, 8
sleep 300
ForceReEquip := true
MouseMove, KbSaveX, KbSaveY
tooltip, , , , 8
KbStatus := (KbRecharged > 0) ? "done" : "failed"
WhEvent("keeper", ((KbStatus = "done") ? "Done: " : "Failed: ") . KbLastResult)
KbCatches := 0
KbBusy := false
SetBatchLines, -1
return

;====================================================================================================;

KeeperClearDialog:
KbClr := 0
while (KbClr < 4 and KbFind("confirm", KbCx, KbCy))
	{
	KbClr++
	if (KbFind("confirm", KbRx, KbRy, "red"))
		KbTap(KbRx, KbRy)
	else
		break
	sleep 900
	}
return
