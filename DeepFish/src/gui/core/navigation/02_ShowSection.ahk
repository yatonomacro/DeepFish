
;====================================================================================================;

ShowSection:

if (!ReadThisAccepted and TargetSection != "ReadThis")
	TargetSection := "ReadThis"
if (GuiHwnd)
	DllCall("SendMessage", "Ptr", GuiHwnd, "UInt", 0x000B, "Ptr", 0, "Ptr", 0)
NeedSection := TargetSection
gosub, EnsureSection

OnUtil := (TargetSection = "Utilities")
OnTotem := (TargetSection = "Totem")
OnAqua := (TargetSection = "Aquarium")
OnKeep := (TargetSection = "Keeper")
OnWeb := (TargetSection = "Webhook")
OnMini := (TargetSection = "Minigame")
OnCast := (TargetSection = "Cast")
OnSetup := (OnMini and MiniTab != "Colors")
OnColors := (OnMini and MiniTab = "Colors")
SecTopEdge := OnMini ? 158 : 120

ShowList(GeneralCtrls, TargetSection = "General")
ShowList(CastCtrls, OnCast)
ShowList(NormalCastCtrls, OnCast and CastMode = "Normal")
ShowList(PerfectCastCtrls, OnCast and CastMode != "Normal")
ShowList(ShakeCtrls, TargetSection = "Shake")
ShowList(UtilCtrls, OnUtil)
ShowList(FaqCtrls, TargetSection = "Faq")
ShowList(AboutCtrls, TargetSection = "About")
ShowList(VersionsCtrls, TargetSection = "Versions")
ShowList(ReadThisCtrls, TargetSection = "ReadThis")

; ---- Minigame: two faces, Setup and the Color Manager ----
GuiControl, % (OnMini ? "1:Show" : "1:Hide"), MiniTabSetup
GuiControl, % (OnMini ? "1:Show" : "1:Hide"), MiniTabColors
if (OnSetup)
	LayoutMinigame()
for nm, b in MgBlocks
	{
	MgOn := (OnSetup and MgVisible.HasKey(nm))
	GuiControl, % (MgOn ? "1:Show" : "1:Hide"), % b.card
	ShowList(b.ctrls, MgOn)
	}
ShowList(CMCtrls, OnColors)
if (OnColors)
	gosub, CMRefresh
if (MiniTabSetupH)
	{
	if (OnColors)
		{
		SpecialBrushes[MiniTabSetupH] := {brush: hBrushBorder, text: ColorTextBGR}
		SpecialBrushes[MiniTabColorsH] := {brush: hBrushAccent, text: 0x101010}
		}
	else
		{
		SpecialBrushes[MiniTabSetupH] := {brush: hBrushAccent, text: 0x101010}
		SpecialBrushes[MiniTabColorsH] := {brush: hBrushBorder, text: ColorTextBGR}
		}
	}

; ---- Totem ----
ShowList(TotemCtrls, OnTotem)
if (OnTotem and !TotemAuto)
	ShowList(TotemBodyCtrls, false)
gosub, RefreshTotemKeys
if (OnTotem)
	SetTimer, TotemStatusTick, 1000
else
	SetTimer, TotemStatusTick, Off

; ---- Keeperbound ----
ShowList(KeeperCtrls, OnKeep)
if (OnKeep and !KeeperAuto)
	ShowList(KeeperBodyCtrls, false)
if (OnKeep)
	{
	gosub, KeeperRefreshSpots
	gosub, KeeperStatusTick
	SetTimer, KeeperStatusTick, 1000
	}
else
	SetTimer, KeeperStatusTick, Off

; ---- Aquarium ----
ShowList(AquariumCtrls, OnAqua)
if (OnAqua and !AquariumAuto)
	ShowList(AquariumBodyCtrls, false)
if (OnAqua)
	{
	gosub, AquariumStatusTick
	SetTimer, AquariumStatusTick, 1000
	}
else
	SetTimer, AquariumStatusTick, Off

; ---- Webhook ----
ShowList(WebhookCtrls, OnWeb)
if (OnWeb and !WebhookOn)
	ShowList(WebhookBodyCtrls, false)

if (TargetSection = "Faq" and hFaqBox)
	{
	SendMessage, 0xB1, 0, 0, , ahk_id %hFaqBox%
	SendMessage, 0xB7, 0, 0, , ahk_id %hFaqBox%
	}

GuiControl, 1:, UtilTotemOn, % (TotemAuto ? 1 : 0)
GuiControl, 1:, UtilAquariumOn, % (AquariumAuto ? 1 : 0)
GuiControl, 1:, UtilKeeperOn, % (KeeperAuto ? 1 : 0)
GuiControl, 1:, UtilWebhookOn, % (WebhookOn ? 1 : 0)

; ---- sidebar highlight (the two add-on pages keep Utilities lit) ----
NavActive := TargetSection
if (NavActive = "Totem" or NavActive = "Webhook" or NavActive = "Aquarium" or NavActive = "Keeper")
	NavActive := "Utilities"
for i, d in NavDefs
	{
	nk := d[1]
	hv := NavHwnd[nk]
	hb := NavHwnd["bar" . nk]
	if (nk = NavActive)
		{
		SpecialBrushes[hv] := {brush: hBrushBG, text: (nk = "ReadThis") ? ColorRedBGR : ColorAccentBGR}
		SpecialBrushes[hb] := {brush: hBrushAccent, text: ColorAccentBGR}
		}
	else
		{
		SpecialBrushes[hv] := {brush: hBrushPanel, text: (nk = "ReadThis") ? ColorRedBGR : ColorTextBGR}
		SpecialBrushes[hb] := {brush: hBrushPanel, text: ColorTextBGR}
		}
	}
gosub, ApplyReadThisLock

CollectVisible()
ApplyScroll()
if (GuiHwnd)
	DllCall("SendMessage", "Ptr", GuiHwnd, "UInt", 0x000B, "Ptr", 1, "Ptr", 0)
gosub, RepaintGui

return
