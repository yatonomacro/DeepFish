Gui, Font, s10 Bold c%ColorText%, Segoe UI
NavY := SideY + 12
for i, d in NavDefs
	{
	nk := d[1]
	nl := d[2]
	Gui, Add, Text, x4 y%NavY% w4 h34 vNavBar%nk% HwndhNB
	SpecialBrushes[hNB] := {brush: hBrushPanel, text: ColorTextBGR}
	RoundCtrl(hNB, 4, 34, 2)
	NavHwnd["bar" . nk] := hNB
	Gui, Add, Text, x12 y%NavY% w158 h34 +0x200 vNav%nk% gSidebarClick HwndhNV, %nl%
	SpecialBrushes[hNV] := {brush: hBrushPanel, text: (nk = "ReadThis") ? ColorRedBGR : ColorTextBGR}
	NavHwnd[nk] := hNV
	NavY += 38
	}

Gui, Font, s9 Bold c%ColorRed%, Segoe UI
VersionsBtnY := WINH - 80
Gui, Add, Text, x12 y%VersionsBtnY% w152 h28 Center +0x100 +0x200 gVersionsClick HwndhVersionsBtn, 📜  Versions
SpecialBrushes[hVersionsBtn] := {brush: hBrushBorder, text: ColorRedBGR}
RoundCtrl(hVersionsBtn, 152, 28, 7)

Gui, Font, s8 Norm c%ColorMuted%, Segoe UI
SideFootY := WINH - 42
Gui, Add, Text, x14 y%SideFootY% w156 h16 HwndhSideFoot1, F9  ·  Colors
SpecialBrushes[hSideFoot1] := {brush: hBrushPanel, text: ColorMutedBGR}
SideFootY += 16
Gui, Add, Text, x14 y%SideFootY% w156 h16 HwndhSideFoot2, © 2026 Yato
SpecialBrushes[hSideFoot2] := {brush: hBrushPanel, text: ColorMutedBGR}

Gui, Font, s9 Bold c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CARDX% y122 w150 h30 Center +0x100 +0x200 vMiniTabSetup gMiniTabClick HwndhMT, Setup
MiniTabSetupH := hMT
RoundCtrl(hMT, 150, 30, 8)
Gui, Add, Text, x336 y122 w170 h30 Center +0x100 +0x200 vMiniTabColors gMiniTabClick HwndhMT, Color Manager
MiniTabColorsH := hMT
RoundCtrl(hMT, 170, 30, 8)
Gui, Font, s9 Norm c%ColorMuted%, Segoe UI

AllManaged := []
NeedSection := "General"
gosub, EnsureSection

TargetSection := ReadThisAccepted ? "General" : "ReadThis"
gosub, ApplyCastModeLocks
gosub, ShowSection

if (GuiAlwaysOnTop)
	Gui, +AlwaysOnTop

RoundCtrl(hStartStopBtnHwnd, 108, 36, 10)
darkAttr := 1
DllCall("dwmapi\DwmSetWindowAttribute", "Ptr", GuiHwnd, "Int", 20, "Int*", darkAttr, "Int", 4)
DllCall("dwmapi\DwmSetWindowAttribute", "Ptr", GuiHwnd, "Int", 19, "Int*", darkAttr, "Int", 4)

SbX := WINW - 15
Gui, Add, Text, x%SbX% y158 w9 h200 HwndSbTrack
SpecialBrushes[SbTrack] := {brush: hBrushSbTrack, text: 0xFFFFFF}
Gui, Add, Text, x%SbX% y158 w9 h60 HwndSbThumb
SpecialBrushes[SbThumb] := {brush: hBrushSbThumb, text: 0xFFFFFF}
DllCall("SetWindowPos", "Ptr", SbThumb, "Ptr", 0, "Int", 0, "Int", 0, "Int", 0, "Int", 0, "UInt", 0x13)
GuiControl, 1:Hide, %SbTrack%
GuiControl, 1:Hide, %SbThumb%

Gui, Show, w%WINW% h%WINH%, DeepFish BETA
gosub, RepaintGui

return

;====================================================================================================;

EnsureSection:
if (SectionBuilt.HasKey(NeedSection))
	return
SectionBuilt[NeedSection] := 1
ThemedMark := ThemedCtrls.MaxIndex()
if (!ThemedMark)
	ThemedMark := 0
NewLists := []
if (NeedSection = "General")
	{
	gosub, BuildGeneralSection
	NewLists := [GeneralCtrls]
	}
else if (NeedSection = "Cast")
	{
	gosub, BuildCastSection
	NewLists := [CastCtrls, NormalCastCtrls, PerfectCastCtrls]
	}
else if (NeedSection = "Shake")
	{
	gosub, BuildShakeSection
	NewLists := [ShakeCtrls]
	}
else if (NeedSection = "Minigame")
	{
	gosub, BuildMinigameSection
	gosub, BuildColorManagerSection
	NewLists := [MgAllCtrls, CMCtrls]
	}
else if (NeedSection = "Utilities")
	{
	gosub, BuildUtilitiesSection
	NewLists := [UtilCtrls]
	}
else if (NeedSection = "Totem")
	{
	gosub, BuildTotemSection
	NewLists := [TotemCtrls]
	}
else if (NeedSection = "Aquarium")
	{
	gosub, BuildAquariumSection
	NewLists := [AquariumCtrls]
	}
else if (NeedSection = "Keeper")
	{
	gosub, BuildKeeperSection
	NewLists := [KeeperCtrls]
	}
else if (NeedSection = "Webhook")
	{
	gosub, BuildWebhookSection
	NewLists := [WebhookCtrls]
	}
else if (NeedSection = "Faq")
	{
	gosub, BuildFaqSection
	NewLists := [FaqCtrls]
	}
else if (NeedSection = "About")
	{
	gosub, BuildAboutSection
	NewLists := [AboutCtrls]
	}
else if (NeedSection = "Versions")
	{
	gosub, BuildVersionsSection
	NewLists := [VersionsCtrls]
	}
else if (NeedSection = "ReadThis")
	{
	gosub, BuildReadThisSection
	NewLists := [ReadThisCtrls]
	}
else
	return

for i, lst in NewLists
	{
	FixCardBrushes(lst)
	SnapshotBase(lst)
	for j, h in lst
		AllManaged.Push(h)
	}
tk := ThemedMark + 1
tn := ThemedCtrls.MaxIndex()
while (tk <= tn)
	{
	DllCall("uxtheme\SetWindowTheme", "Ptr", ThemedCtrls[tk], "Str", "DarkMode_Explorer", "Ptr", 0)
	tk++
	}
if (NeedSection = "Minigame")
	gosub, RefreshControlModes
if (NeedSection = "Cast")
	gosub, ApplyCastModeLocks
return

RepaintGui:
DllCall("RedrawWindow", "Ptr", GuiHwnd, "Ptr", 0, "Ptr", 0, "UInt", 0x0185)
return

RefreshRunChip:
gosub, SyncRunKeys
if (!hRunStatus)
	return
if (MacroRunning)
	{
	SpecialBrushes[hRunStatus] := {brush: hBrushGreen, text: 0x101010}
	GuiControl, 1:, RunStatusText, ●  Running
	}
else
	{
	SpecialBrushes[hRunStatus] := {brush: hBrushPanel, text: ColorMutedBGR}
	GuiControl, 1:, RunStatusText, ●  Idle
	}
DllCall("RedrawWindow", "Ptr", hRunStatus, "Ptr", 0, "Ptr", 0, "UInt", 0x0005)
return
