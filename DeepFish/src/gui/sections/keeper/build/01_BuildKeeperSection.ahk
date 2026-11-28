
;====================================================================================================;

BuildKeeperSection:

Gui, Font, s9 Norm c%ColorAccent%, Segoe UI
Gui, Add, Text, x%CARDX% y120 w220 h18 +0x100 gUtilBack HwndhC, <  Fishing Add-ons
KeeperCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushBG, text: ColorAccentBGR}

hC := AddPanel(CARDX, 140, CARDW, 50)
KeeperCtrls.Push(hC)
Gui, Font, s11 Bold c%ColorText%, Segoe UI
Gui, Add, Text, x%CX% y155 w300 h20 HwndhC, Auto Keeperbound Recharge
KeeperCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: ColorTextBGR}
Gui, Font, s9 Norm c%ColorText%, Segoe UI
KBchk := KeeperAuto ? "Checked" : ""
Gui, Add, CheckBox, x572 y155 w58 h20 c%ColorText% vKeeperAuto %KBchk% gKeeperAutoChanged HwndhC, On
KeeperCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: ColorTextBGR}
Gui, Font, s9 Bold c%ColorAccent%, Segoe UI
Gui, Add, Text, x642 y151 w86 h28 Center +0x100 +0x200 gUtilBack HwndhC, Hide
KeeperCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: ColorAccentBGR}
RoundCtrl(hC, 86, 28, 7)

; ---- the gamepass requirement, stated up front ----
hC := AddPanel(CARDX, 196, CARDW, 58)
KeeperCtrls.Push(hC)
Gui, Font, s9 Bold cFFC24B, Segoe UI
Gui, Add, Text, x%CX% y206 w620 h18 HwndhC, Requires the ENCHANT ANYWHERE gamepass - without it this does nothing.
KeeperCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: 0x4BC2FF}
Gui, Add, Text, x%CX% y226 w620 h18 HwndhC, You MUST manually recharge ONCE before starting the macro.
KeeperCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: 0x4BC2FF}
Gui, Font, s9 Norm c%ColorText%, Segoe UI

hC := AddPanel(CARDX, 260, CARDW, 278)
KeeperCtrls.Push(hC)
KeeperBodyCtrls.Push(hC)

KbFieldDefs := [ ["Every (catches)","KeeperEveryCatches","num"
	, "How many catches between recharges.`n`nA Keeperbound rod loses about 0.2% power per`ncatch, so 50 catches is roughly 10% lost."]
	, ["Recharges per trip","KeeperRecharges","num"
	, "How many times to enchant in one visit.`n`nEach one refills about 5% power, so two`nrecharges covers the drain from 50 catches."]
	, ["Relic hotbar key","KeeperRelicKey","str"
	, "The hotbar number your Enchant Relic sits on.`n`nPut the relic in a hotbar slot and type that`nnumber here."]
	, ["Inventory key","KeeperInvKey","str"
	, "The key that opens the inventory.`n`nG in Fisch - the game prints Press (G) To Open`nabove the hotbar."]
	, ["Between relics (ms)","KeeperBetweenDelay","num"
	, "Pause between one enchant and the next.`n`nToo quick and the game only registers the`nfirst one, so keep this around 2000."]
	, ["Step delay (ms)","KeeperStepDelay","num"
	, "Pause after each click, so the game keeps up."]
	, ["Menu delay (ms)","KeeperOpenDelay","num"
	, "Pause after opening or closing the inventory."] ]

KbY := 266
for i, d in KbFieldDefs
	{
	lbl := d[1]
	var := d[2]
	hint := d[4]
	Gui, Add, Text, x%CX% y%KbY% w%LW% h20 HwndhKC, %lbl%:
	KeeperCtrls.Push(hKC)
	KeeperBodyCtrls.Push(hKC)
	SpecialBrushes[hKC] := {brush: hBrushCard, text: ColorTextBGR}
	if (d[3] = "num")
		Gui, Add, Edit, x%IX% y%KbY% w%IW% h20 v%var% gQueueAutoSave HwndhKC +Number, % %var%
	else
		Gui, Add, Edit, x%IX% y%KbY% w%IW% h20 v%var% gQueueAutoSave HwndhKC, % %var%
	KeeperCtrls.Push(hKC)
	KeeperBodyCtrls.Push(hKC)
	ThemedCtrls.Push(hKC)
	Gui, Font, s9 Bold c%ColorAccent%, Segoe UI
	Gui, Add, Text, x%QX% y%KbY% w16 h20 Center +0x100 +0x200 HwndhKQ, ?
	Gui, Font, s9 Norm c%ColorText%, Segoe UI
	KeeperCtrls.Push(hKQ)
	KeeperBodyCtrls.Push(hKQ)
	SpecialBrushes[hKQ] := {brush: hBrushCard, text: ColorAccentBGR}
	IconTips[hKQ] := hint
	KbY += 22
	}

Gui, Font, s8 Bold c%ColorMuted%, Segoe UI
KbSecY := KbY + 2
Gui, Add, Text, x%CX% y%KbSecY% w400 h16 HwndhKC, BUTTON POSITIONS
KeeperCtrls.Push(hKC)
KeeperBodyCtrls.Push(hKC)
SpecialBrushes[hKC] := {brush: hBrushCard, text: ColorMutedBGR}
Gui, Font, s9 Norm c%ColorText%, Segoe UI
KbY := KbSecY + 18

KbPosDefs := [ ["Enchant Rod", "KbEnchantSpot", "KeeperPickEnchant", "KeeperClearEnchant"]
	, ["Confirm", "KbConfirmSpot", "KeeperPickConfirm", "KeeperClearConfirm"] ]
for i, d in KbPosDefs
	{
	plbl := d[1]
	pvar := d[2]
	pset := d[3]
	pclr := d[4]
	Gui, Add, Text, x%CX% y%KbY% w120 h20 HwndhKC, %plbl%:
	KeeperCtrls.Push(hKC)
	KeeperBodyCtrls.Push(hKC)
	SpecialBrushes[hKC] := {brush: hBrushCard, text: ColorTextBGR}
	Gui, Font, s8 c%ColorMuted%, Segoe UI
	Gui, Add, Text, x330 y%KbY% w224 h20 +0x200 v%pvar% HwndhKC, -
	KeeperCtrls.Push(hKC)
	KeeperBodyCtrls.Push(hKC)
	SpecialBrushes[hKC] := {brush: hBrushCard, text: ColorMutedBGR}
	Gui, Font, s9 Bold c%ColorAccent%, Segoe UI
	KbBtnY := KbY - 2
	Gui, Add, Text, x562 y%KbBtnY% w96 h24 Center +0x100 +0x200 g%pset% HwndhKC, Set
	KeeperCtrls.Push(hKC)
	KeeperBodyCtrls.Push(hKC)
	SpecialBrushes[hKC] := {brush: hBrushCard, text: ColorAccentBGR}
	RoundCtrl(hKC, 96, 24, 6)
	Gui, Font, s9 Norm c%ColorMuted%, Segoe UI
	Gui, Add, Text, x666 y%KbBtnY% w62 h24 Center +0x100 +0x200 g%pclr% HwndhKC, Clear
	KeeperCtrls.Push(hKC)
	KeeperBodyCtrls.Push(hKC)
	SpecialBrushes[hKC] := {brush: hBrushCard, text: ColorMutedBGR}
	RoundCtrl(hKC, 62, 24, 6)
	Gui, Font, s9 Norm c%ColorText%, Segoe UI
	KbY += 26
	}

Gui, Font, s9 Norm c%ColorMuted%, Segoe UI
KbStatY := KbY + 2
Gui, Add, Text, x%CX% y%KbStatY% w520 h20 vKbStatLine HwndhKC, Idle.
KeeperCtrls.Push(hKC)
KeeperBodyCtrls.Push(hKC)
SpecialBrushes[hKC] := {brush: hBrushCard, text: ColorMutedBGR}

return

KeeperAutoChanged:
GuiControlGet, KeeperAuto, 1:, KeeperAuto
GuiControl, 1:, UtilKeeperOn, % (KeeperAuto ? 1 : 0)
gosub, RefreshCameraLock
gosub, ShowSection
gosub, QueueAutoSave
return

KeeperRefreshSpots:
if (Round(KeeperEnchantX) > 0 and Round(KeeperEnchantY) > 0)
	KbTxt := "set to " . Round(KeeperEnchantX) . ", " . Round(KeeperEnchantY)
else
	KbTxt := "not set - found by looking"
GuiControl, 1:, KbEnchantSpot, %KbTxt%
if (Round(KeeperConfirmX) > 0 and Round(KeeperConfirmY) > 0)
	KbTxt := "set to " . Round(KeeperConfirmX) . ", " . Round(KeeperConfirmY)
else
	KbTxt := "not set - found by looking"
GuiControl, 1:, KbConfirmSpot, %KbTxt%
return

KeeperClearEnchant:
KeeperEnchantX := 0
KeeperEnchantY := 0
gosub, KeeperRefreshSpots
gosub, QueueAutoSave
return

KeeperClearConfirm:
KeeperConfirmX := 0
KeeperConfirmY := 0
gosub, KeeperRefreshSpots
gosub, QueueAutoSave
return

KeeperPickEnchant:
KbPickWhat := "enchant"
KbPickMsg := "Press U over the ""Enchant Rod"" button        (open your inventory first)`nEsc to cancel"
gosub, KeeperPickPos
return

KeeperPickConfirm:
KbPickWhat := "confirm"
KbPickMsg := "Press U over the ""Confirm"" button        (press Enchant Rod first)`nEsc to cancel"
gosub, KeeperPickPos
return
