
;====================================================================================================;

BuildWebhookSection:

Gui, Font, s9 Norm c%ColorAccent%, Segoe UI
Gui, Add, Text, x%CARDX% y120 w220 h18 +0x100 gUtilBack HwndhWC, ‹  Fishing Add-ons
WebhookCtrls.Push(hWC)
SpecialBrushes[hWC] := {brush: hBrushBG, text: ColorAccentBGR}

hC := AddPanel(CARDX, 140, CARDW, 54)
WebhookCtrls.Push(hC)
Gui, Font, s11 Bold c%ColorText%, Segoe UI
Gui, Add, Text, x%CX% y157 w240 h20 HwndhWC, Discord Webhook
WebhookCtrls.Push(hWC)
SpecialBrushes[hWC] := {brush: hBrushCard, text: ColorTextBGR}
Gui, Font, s9 Norm c%ColorText%, Segoe UI
WEchk := WebhookOn ? "Checked" : ""
Gui, Add, CheckBox, x572 y157 w58 h20 c%ColorText% vWebhookOn gWebhookOnChanged %WEchk% HwndhWC, On
WebhookCtrls.Push(hWC)
SpecialBrushes[hWC] := {brush: hBrushCard, text: ColorTextBGR}
Gui, Font, s9 Bold c%ColorAccent%, Segoe UI
Gui, Add, Text, x642 y153 w86 h28 Center +0x100 +0x200 gUtilBack HwndhWC, Hide
WebhookCtrls.Push(hWC)
SpecialBrushes[hWC] := {brush: hBrushCard, text: ColorAccentBGR}
RoundCtrl(hWC, 86, 28, 7)
Gui, Font, s9 Norm c%ColorText%, Segoe UI

hC := AddPanel(CARDX, 204, CARDW, 62)
WebhookCtrls.Push(hC)
WebhookBodyCtrls.Push(hC)
Gui, Add, Text, x%CX% y218 w160 h20 HwndhWC, Webhook URL:
WebhookCtrls.Push(hWC)
WebhookBodyCtrls.Push(hWC)
SpecialBrushes[hWC] := {brush: hBrushCard, text: ColorTextBGR}
Gui, Add, Edit, x%CX% y238 w%TXW% h20 vWebhookURL gQueueAutoSave HwndhWC, % WebhookURL
WebhookCtrls.Push(hWC)
WebhookBodyCtrls.Push(hWC)
ThemedCtrls.Push(hWC)

hC := AddPanel(CARDX, 276, CARDW, 226)
WebhookCtrls.Push(hC)
WebhookBodyCtrls.Push(hC)

Gui, Font, s8 Bold c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CX% y286 w%TXW% h16 HwndhWC, NOTIFICATIONS
WebhookCtrls.Push(hWC)
WebhookBodyCtrls.Push(hWC)
Gui, Font, s9 Norm c%ColorText%, Segoe UI

Gui, Add, Text, x%CX% y310 w240 h20 HwndhWC, Status report every (min):
WebhookCtrls.Push(hWC)
WebhookBodyCtrls.Push(hWC)
SpecialBrushes[hWC] := {brush: hBrushCard, text: ColorTextBGR}
Gui, Add, Edit, x%IX% y310 w70 h20 vWebhookSummaryMin gQueueAutoSave HwndhWC +Number, % WebhookSummaryMin
WebhookCtrls.Push(hWC)
WebhookBodyCtrls.Push(hWC)
ThemedCtrls.Push(hWC)

Gui, Add, Text, x%CX% y336 w240 h20 HwndhWC, Alert if no catch for (min):
WebhookCtrls.Push(hWC)
WebhookBodyCtrls.Push(hWC)
SpecialBrushes[hWC] := {brush: hBrushCard, text: ColorTextBGR}
Gui, Add, Edit, x%IX% y336 w70 h20 vWebhookStallMin gQueueAutoSave HwndhWC +Number, % WebhookStallMin
WebhookCtrls.Push(hWC)
WebhookBodyCtrls.Push(hWC)
ThemedCtrls.Push(hWC)

WAchk := WebhookOnAlert ? "Checked" : ""
Gui, Add, CheckBox, x%CX% y368 w%TXW% h20 c%ColorText% vWebhookOnAlert gQueueAutoSave %WAchk% HwndhWC, Send alerts (stopped, stalled, re-equip)
WebhookCtrls.Push(hWC)
WebhookBodyCtrls.Push(hWC)
SpecialBrushes[hWC] := {brush: hBrushCard, text: ColorTextBGR}

WCchk := WebhookOnCatch ? "Checked" : ""
Gui, Add, CheckBox, x%CX% y392 w%TXW% h20 c%ColorText% vWebhookOnCatch gQueueAutoSave %WCchk% HwndhWC, Send a message for every catch
WebhookCtrls.Push(hWC)
WebhookBodyCtrls.Push(hWC)
SpecialBrushes[hWC] := {brush: hBrushCard, text: ColorTextBGR}

WSchk := WebhookShot ? "Checked" : ""
Gui, Add, CheckBox, x%CX% y416 w%TXW% h20 c%ColorText% vWebhookShot gQueueAutoSave %WSchk% HwndhWC, Attach a screenshot to status reports
WebhookCtrls.Push(hWC)
WebhookBodyCtrls.Push(hWC)
SpecialBrushes[hWC] := {brush: hBrushCard, text: ColorTextBGR}

Gui, Font, s8 c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CX% y440 w%TXW% h28 HwndhWC, Captures the whole screen. It shows your username, level`nand cash, and is deleted right after it is sent.
WebhookCtrls.Push(hWC)
WebhookBodyCtrls.Push(hWC)
SpecialBrushes[hWC] := {brush: hBrushCard, text: ColorMutedBGR}

Gui, Font, s9 Norm c%ColorText%, Segoe UI
Gui, Add, Button, x%CX% y470 w170 h26 gWebhookTest HwndhWebhookTestBtn, Send test message
WebhookCtrls.Push(hWebhookTestBtn)
WebhookBodyCtrls.Push(hWebhookTestBtn)
ThemedCtrls.Push(hWebhookTestBtn)
Gui, Font, s9 Norm c%ColorMuted%, Segoe UI
return

;====================================================================================================;

WebhookOnChanged:
GuiControlGet, WebhookOn, 1:, WebhookOn
GuiControl, 1:, UtilWebhookOn, % (WebhookOn ? 1 : 0)
gosub, ShowSection
gosub, QueueAutoSave
return

;====================================================================================================;

WebhookTest:
GuiControlGet, WebhookURL, 1:, WebhookURL
if (WebhookURL = "")
	{
	msgbox, 4144, DeepFish, Enter a webhook URL first.
	return
	}
WhF := WhField("Status", "Test message", true)
WhF .= "," . WhField("Runtime", "0h 0m", true)
WhJ := WhBuildJson("DeepFish connected", "If you can read this, the webhook is working.", 3066993, WhF, "DeepFish")
if (WhPost(WhJ))
	msgbox, 4160, DeepFish, Test message sent.
else
	msgbox, 4144, DeepFish, Could not send. Check the URL is a full Discord webhook link and that you are online.
return
