;====================================================================================================;
;====================================================================================================;

BuildUtilitiesSection:

Gui, Font, s13 Bold c%ColorText%, Segoe UI
Gui, Add, Text, x%CARDX% y120 w%CARDW% h30 HwndhUH, Fishing Utilities
UtilCtrls.Push(hUH)
Gui, Font, s9 Norm c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CARDX% y152 w%CARDW% h18 HwndhUS, Extras that run alongside fishing. Turn one on and open it to set it up.
UtilCtrls.Push(hUS)
SpecialBrushes[hUS] := {brush: hBrushBG, text: ColorMutedBGR}

UtilRowDefs := [ ["Auto Totem","UtilTotemOn","UtilTotemToggle","UtilOpenTotem"]
	, ["Auto Aquarium","UtilAquariumOn","UtilAquariumToggle","UtilOpenAquarium"]
	, ["Auto Keeperbound Recharge","UtilKeeperOn","UtilKeeperToggle","UtilOpenKeeper"]
	, ["Discord Webhook","UtilWebhookOn","UtilWebhookToggle","UtilOpenWebhook"] ]

UtilRowY := 180
for i, d in UtilRowDefs
	{
	lbl := d[1]
	cvar := d[2]
	ctog := d[3]
	copen := d[4]
	hC := AddPanel(CARDX, UtilRowY, CARDW, 54)
	UtilCtrls.Push(hC)
	Gui, Font, s10 Bold c%ColorText%, Segoe UI
	UtilLblY := UtilRowY + 17
	Gui, Add, Text, x%CX% y%UtilLblY% w240 h20 HwndhC, %lbl%
	UtilCtrls.Push(hC)
	SpecialBrushes[hC] := {brush: hBrushCard, text: ColorTextBGR}
	Gui, Font, s9 Norm c%ColorText%, Segoe UI
	if (cvar = "UtilTotemOn")
		uchk := TotemAuto ? "Checked" : ""
	else if (cvar = "UtilAquariumOn")
		uchk := AquariumAuto ? "Checked" : ""
	else if (cvar = "UtilKeeperOn")
		uchk := KeeperAuto ? "Checked" : ""
	else
		uchk := WebhookOn ? "Checked" : ""
	Gui, Add, CheckBox, x572 y%UtilLblY% w58 h20 c%ColorText% v%cvar% %uchk% g%ctog% HwndhC, On
	UtilCtrls.Push(hC)
	SpecialBrushes[hC] := {brush: hBrushCard, text: ColorTextBGR}
	UtilBtnY := UtilRowY + 13
	Gui, Font, s9 Bold c%ColorAccent%, Segoe UI
	Gui, Add, Text, x642 y%UtilBtnY% w86 h28 Center +0x100 +0x200 g%copen% HwndhC, Open
	UtilCtrls.Push(hC)
	SpecialBrushes[hC] := {brush: hBrushCard, text: ColorAccentBGR}
	RoundCtrl(hC, 86, 28, 7)
	Gui, Font, s9 Norm c%ColorMuted%, Segoe UI
	UtilRowY += 64
	}

UtilNoteY := UtilRowY + 4
Gui, Font, s8 c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CARDX% y%UtilNoteY% w%CARDW% h48 HwndhC, More add-ons will appear here as they are added.`nAuto Totem only works in a private server.`nTotem and Aquarium both turn camera mode off - it hides the UI they read.
UtilCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushBG, text: ColorMutedBGR}
Gui, Font, s9 c%ColorMuted%, Segoe UI

return

UtilTotemToggle:
GuiControlGet, UtilTotemOn, 1:, UtilTotemOn
TotemAuto := UtilTotemOn
GuiControl, 1:, TotemAuto, %UtilTotemOn%
gosub, RefreshCameraLock
gosub, ShowSection
gosub, QueueAutoSave
return

UtilWebhookToggle:
GuiControlGet, UtilWebhookOn, 1:, UtilWebhookOn
WebhookOn := UtilWebhookOn
GuiControl, 1:, WebhookOn, %UtilWebhookOn%
gosub, ShowSection
gosub, QueueAutoSave
return

UtilOpenTotem:
TargetSection := "Totem"
gosub, ShowSection
return

UtilAquariumToggle:
GuiControlGet, UtilAquariumOn, 1:, UtilAquariumOn
AquariumAuto := UtilAquariumOn
GuiControl, 1:, AquariumAuto, %UtilAquariumOn%
gosub, RefreshCameraLock
gosub, ShowSection
gosub, QueueAutoSave
return

UtilOpenAquarium:
TargetSection := "Aquarium"
gosub, ShowSection
return

UtilKeeperToggle:
GuiControlGet, UtilKeeperOn, 1:, UtilKeeperOn
KeeperAuto := UtilKeeperOn
GuiControl, 1:, KeeperAuto, %UtilKeeperOn%
gosub, RefreshCameraLock
gosub, ShowSection
gosub, QueueAutoSave
return

UtilOpenKeeper:
TargetSection := "Keeper"
gosub, ShowSection
return

UtilOpenWebhook:
TargetSection := "Webhook"
gosub, ShowSection
return

UtilBack:
TargetSection := "Utilities"
gosub, ShowSection
return
