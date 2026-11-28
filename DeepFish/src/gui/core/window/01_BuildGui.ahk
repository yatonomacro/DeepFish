
;====================================================================================================;

BuildGui:

ColorBG := "121212"
ColorPanel := "1E1E1E"
ColorCard := "1B1B1B"
ColorInput := "0E0E0E"
ColorAccent := "5EA6FF"
ColorText := "4EA1F7"
ColorMuted := "3B6E99"
ColorBorder := "2A2A2A"
ColorGreen := "22C55E"
ColorRed := "EF4444"
ColorAmber := "F59E0B"
ColorDark := "1F2937"

ColorWhite := "FFFFFF"
ColorTextBGR := BGR(ColorText)
ColorWhiteBGR := BGR(ColorWhite)
ColorPanelBGR := BGR(ColorPanel)
ColorCardBGR := BGR(ColorCard)
ColorInputBGR := BGR(ColorInput)
ColorDarkBGR := BGR(ColorDark)
ColorMutedBGR := BGR(ColorMuted)
ColorAccentBGR := BGR(ColorAccent)
ColorGreenBGR := BGR(ColorGreen)
ColorAmberBGR := BGR(ColorAmber)
ColorYellowBGR := BGR("FACC15")
ColorRedBGR := BGR(ColorRed)

hBrushBG := DllCall("CreateSolidBrush", "UInt", BGR(ColorBG), "Ptr")
hBrushPanel := DllCall("CreateSolidBrush", "UInt", BGR(ColorPanel), "Ptr")
hBrushCard := DllCall("CreateSolidBrush", "UInt", BGR(ColorCard), "Ptr")
hBrushInput := DllCall("CreateSolidBrush", "UInt", BGR(ColorInput), "Ptr")
hBrushGreen := DllCall("CreateSolidBrush", "UInt", BGR(ColorGreen), "Ptr")
hBrushRed := DllCall("CreateSolidBrush", "UInt", BGR(ColorRed), "Ptr")
hBrushBorder := DllCall("CreateSolidBrush", "UInt", BGR(ColorBorder), "Ptr")
hBrushSbTrack := DllCall("CreateSolidBrush", "UInt", BGR("1A1A1A"), "Ptr")
hBrushSbThumb := DllCall("CreateSolidBrush", "UInt", BGR("6E6E6E"), "Ptr")
hBrushAmber := DllCall("CreateSolidBrush", "UInt", BGR(ColorAmber), "Ptr")
hBrushAccent := DllCall("CreateSolidBrush", "UInt", BGR(ColorAccent), "Ptr")

SpecialBrushes := {}

OnMessage(0x133, "WM_CTLCOLOREDIT")
OnMessage(0x135, "WM_CTLCOLORBTN")
OnMessage(0x138, "WM_CTLCOLORSTATIC")

GeneralCtrls := []
CastCtrls := []
NormalCastCtrls := []
PerfectCastCtrls := []
ShakeCtrls := []
UtilCtrls := []
TotemCtrls := []
TotemBodyCtrls := []
AquariumCtrls := []
AquariumBodyCtrls := []
KeeperCtrls := []
KeeperBodyCtrls := []
WebhookCtrls := []
WebhookBodyCtrls := []
FaqCtrls := []
AboutCtrls := []
VersionsCtrls := []
ReadThisCtrls := []
ThemedCtrls := []
CMCtrls := []
NavHwnd := {}

WINW := 760
WINH := 520
SIDEW := 176
HEADH := 70
BARH := 44
CARDX := 188
CARDW := 556
CX := 204
LW := 230
IX := 442
IW := 200
SWX := 678
SWW := 44
QX := 652
DX := 586
DW := 56
RH := 26
TXW := 524
ContentTop := 136

Gui, +HwndGuiHwnd -MaximizeBox +0x02000000
Gui, Font, s9 c%ColorText%, Segoe UI
Gui, Color, %ColorBG%, %ColorBG%
Gui, Margin, 0, 0

;---- Header ----------------------------------------------------------------------------------

Gui, Font, s14 Bold c%ColorText%, Segoe UI
Gui, Add, Text, x20 y13 w320 h28, 🐟 DeepFish BETA
Gui, Font, s8 Norm c%ColorMuted%, Segoe UI
Gui, Add, Text, x22 y42 w320 h16 HwndhSubtitle, Version 1.2.0  •  Made by Yato
SpecialBrushes[hSubtitle] := {brush: hBrushBG, text: ColorMutedBGR}

Gui, Font, s9 Bold c%ColorMuted%, Segoe UI
Gui, Add, Text, x490 y22 w130 h28 Center +0x100 +0x200 vRunStatusText HwndhRunStatus, ●  Idle
SpecialBrushes[hRunStatus] := {brush: hBrushPanel, text: ColorMutedBGR}
RoundCtrl(hRunStatus, 130, 28, 14)

StartStopLabel := MacroRunning ? "⏹ Stop" : "▶ Start"
Gui, Font, s10 Bold cFFFFFF, Segoe UI
Gui, Add, Text, x632 y18 w108 h36 Center +0x100 +0x200 vStartStopDisplay gPreviewOrToggle HwndhStartStopBtnHwnd, %StartStopLabel%

Gui, Add, Text, x0 y%HEADH% w%WINW% h1 HwndhDiv1
SpecialBrushes[hDiv1] := {brush: hBrushBorder, text: ColorTextBGR}

;---- Profile bar -----------------------------------------------------------------------------

ProfBarY := HEADH + 1
Gui, Add, Text, x0 y%ProfBarY% w%WINW% h%BARH% HwndhProfBG
SpecialBrushes[hProfBG] := {brush: hBrushPanel, text: ColorTextBGR}

Gui, Font, s9 c%ColorText%, Segoe UI
Gui, Add, Text, x20 y82 w20 h22 +0x200 HwndhProfIcon, 📁
SpecialBrushes[hProfIcon] := {brush: hBrushPanel, text: ColorTextBGR}
Gui, Add, DropDownList, x42 y80 w168 h240 vProfileSelect gProfileSelect HwndhProfileSelect
ThemedCtrls.Push(hProfileSelect)
gosub, RefreshProfileList

IconTips := {}

Gui, Add, Text, x218 y79 w28 h26 Center +0x100 +0x200 gProfileNew HwndhTipNew, ➕
SpecialBrushes[hTipNew] := {brush: hBrushBorder, text: ColorTextBGR}
RoundCtrl(hTipNew, 28, 26, 6)
IconTips[hTipNew] := "New profile"
Gui, Add, Text, x250 y79 w28 h26 Center +0x100 +0x200 gProfileDuplicate HwndhTipDup, 📄
SpecialBrushes[hTipDup] := {brush: hBrushBorder, text: ColorTextBGR}
RoundCtrl(hTipDup, 28, 26, 6)
IconTips[hTipDup] := "Duplicate current profile"
Gui, Add, Text, x282 y79 w28 h26 Center +0x100 +0x200 gProfileDelete HwndhTipDel, 🗑
SpecialBrushes[hTipDel] := {brush: hBrushBorder, text: ColorTextBGR}
RoundCtrl(hTipDel, 28, 26, 6)
IconTips[hTipDel] := "Delete current profile"
Gui, Add, Text, x314 y79 w28 h26 Center +0x100 +0x200 gMgCopyCode HwndhTipCopy, 📋
SpecialBrushes[hTipCopy] := {brush: hBrushBorder, text: ColorRedBGR}
RoundCtrl(hTipCopy, 28, 26, 6)
IconTips[hTipCopy] := "Copy your Minigame settings as a code"
Gui, Font, s9 Norm c101010, Segoe UI
Gui, Add, Edit, x346 y80 w156 h24 -Multi vMgCodeBox gMgCodeBoxChanged HwndhMgCodeBox
MgCodeBoxPrevLen := 0
MgCodeCue("Paste minigame code here")
IconTips[hMgCodeBox] := "Paste a Minigame settings code someone sent you.`nIt is applied and saved as soon as you paste it."

Gui, Font, s9 c%ColorAccent%, Segoe UI
Gui, Add, Text, x508 y79 w28 h26 Center +0x100 +0x200 gRevertSettings HwndhTipRevert, ↶
SpecialBrushes[hTipRevert] := {brush: hBrushBorder, text: ColorAccentBGR}
RoundCtrl(hTipRevert, 28, 26, 6)
IconTips[hTipRevert] := "Undo the last save (restores the previous saved values)"
Gui, Font, s9 Bold, Segoe UI
Gui, Add, Text, x546 y78 w84 h28 Center +0x100 +0x200 vSaveStatusText gSaveSettings HwndhTipSave, 💾 Save
SpecialBrushes[hTipSave] := {brush: hBrushAccent, text: 0x101010}
RoundCtrl(hTipSave, 84, 28, 7)
IconTips[hTipSave] := "Save settings to current profile"

Gui, Font, s9 Norm c%ColorText%, Segoe UI
autoChk := GuiAutoSave ? "Checked" : ""
Gui, Add, CheckBox, x640 y83 w100 h20 c%ColorText% vGuiAutoSave %autoChk% gToggleAutoSave HwndhTipAuto, Auto-save
SpecialBrushes[hTipAuto] := {brush: hBrushPanel, text: ColorTextBGR}
IconTips[hTipAuto] := "Save automatically whenever a setting changes"

Gui, Font, s9 c%ColorAccent%, Segoe UI

OnMessage(0x200, "WM_MOUSEMOVE")
OnMessage(0x20A, "WM_MOUSEWHEEL")
OnMessage(0x20, "WM_SETCURSOR")

DivY := HEADH + BARH + 1
Gui, Add, Text, x0 y%DivY% w%WINW% h4 HwndhDivFill
SpecialBrushes[hDivFill] := {brush: hBrushBG, text: ColorTextBGR}
Gui, Add, Text, x0 y%DivY% w%WINW% h1 HwndhDiv2
SpecialBrushes[hDiv2] := {brush: hBrushBorder, text: ColorTextBGR}

;---- Sidebar ---------------------------------------------------------------------------------

SideY := DivY + 1
SideH := WINH - SideY
Gui, Add, Text, x0 y%SideY% w%SIDEW% h%SideH% HwndhSidebarBG
SpecialBrushes[hSidebarBG] := {brush: hBrushPanel, text: ColorTextBGR}

NavDefs := [ ["ReadThis","⚠  READ THIS"], ["General","🎣  General"], ["Cast","🎯  Cast"], ["Shake","🐚  Shake"]
	, ["Minigame","🎮  Minigame"], ["Utilities","🧰  Utilities"]
	, ["Faq","❓  FAQ"], ["About","ℹ️  About"] ]
