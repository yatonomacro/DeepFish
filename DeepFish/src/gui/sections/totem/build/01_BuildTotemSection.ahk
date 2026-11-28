
;====================================================================================================;

BuildTotemSection:

Gui, Font, s9 Norm c%ColorAccent%, Segoe UI
Gui, Add, Text, x%CARDX% y120 w220 h18 +0x100 gUtilBack HwndhC, ‹  Fishing Add-ons
TotemCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushBG, text: ColorAccentBGR}

hC := AddPanel(CARDX, 140, CARDW, 54)
TotemCtrls.Push(hC)
Gui, Font, s11 Bold c%ColorText%, Segoe UI
Gui, Add, Text, x%CX% y157 w220 h20 HwndhC, Auto Totem
TotemCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: ColorTextBGR}
Gui, Font, s9 Norm c%ColorText%, Segoe UI
TAchk := TotemAuto ? "Checked" : ""
Gui, Add, CheckBox, x572 y157 w58 h20 c%ColorText% vTotemAuto %TAchk% gTotemAutoChanged HwndhC, On
TotemCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: ColorTextBGR}
Gui, Font, s9 Bold c%ColorAccent%, Segoe UI
Gui, Add, Text, x642 y153 w86 h28 Center +0x100 +0x200 gUtilBack HwndhC, Hide
TotemCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: ColorAccentBGR}
RoundCtrl(hC, 86, 28, 7)

; ---- body ----
hC := AddPanel(CARDX, 204, CARDW, 176)
TotemCtrls.Push(hC)
TotemBodyCtrls.Push(hC)

Gui, Font, s9 c%ColorText%, Segoe UI
TGchk := TotemGlobal ? "Checked" : ""
Gui, Add, CheckBox, x%CX% y216 w400 h20 c%ColorText% vTotemGlobal %TGchk% gTotemGlobalChanged HwndhTC, Share Totem settings across all profiles
TotemCtrls.Push(hTC)
TotemBodyCtrls.Push(hTC)
SpecialBrushes[hTC] := {brush: hBrushCard, text: ColorTextBGR}
Gui, Font, s9 Bold c%ColorAccent%, Segoe UI
Gui, Add, Text, x%QX% y216 w16 h20 Center +0x100 +0x200 HwndhTC, ?
TotemCtrls.Push(hTC)
TotemBodyCtrls.Push(hTC)
IconTips[hTC] := "ON  - one set of Totem settings shared by every`n      profile, stored in Settings.ini.`nOFF - each profile keeps its own."
Gui, Font, s9 Norm c%ColorText%, Segoe UI

TotemOptList := "None|Day|Night|Clearcast|Aurora|Starfall|Eclipse|Tempest|Windset|Smokescreen|Shiny|Sparkling|Mutation"

Gui, Add, Text, x%CX% y244 w160 h20 HwndhTC, Target Event 1:
TotemCtrls.Push(hTC)
TotemBodyCtrls.Push(hTC)
Gui, Add, DropDownList, x%IX% y242 w%IW% h240 vTotemSel1 gTotemSelChanged HwndhTC, %TotemOptList%
TotemCtrls.Push(hTC)
TotemBodyCtrls.Push(hTC)
ThemedCtrls.Push(hTC)
GuiControl, 1:ChooseString, TotemSel1, %TotemSel1%

Gui, Add, Text, x%CX% y272 w160 h20 HwndhTC, Target Event 2:
TotemCtrls.Push(hTC)
TotemBodyCtrls.Push(hTC)
Gui, Add, DropDownList, x%IX% y270 w%IW% h240 vTotemSel2 gTotemSelChanged HwndhTC, %TotemOptList%
TotemCtrls.Push(hTC)
TotemBodyCtrls.Push(hTC)
ThemedCtrls.Push(hTC)
GuiControl, 1:ChooseString, TotemSel2, %TotemSel2%

Gui, Add, Text, x%CX% y300 w160 h20 HwndhTC, Target Event 3:
TotemCtrls.Push(hTC)
TotemBodyCtrls.Push(hTC)
Gui, Add, DropDownList, x%IX% y298 w%IW% h240 vTotemSel3 gTotemSelChanged HwndhTC, %TotemOptList%
TotemCtrls.Push(hTC)
TotemBodyCtrls.Push(hTC)
ThemedCtrls.Push(hTC)
GuiControl, 1:ChooseString, TotemSel3, %TotemSel3%

Gui, Add, Text, x%CX% y330 w130 h20 HwndhTC, Check every (s):
TotemCtrls.Push(hTC)
TotemBodyCtrls.Push(hTC)
Gui, Add, Edit, x338 y328 w60 h20 vTotemPollSec gQueueAutoSave HwndhTC +Number, % TotemPollSec
TotemCtrls.Push(hTC)
TotemBodyCtrls.Push(hTC)
ThemedCtrls.Push(hTC)
Gui, Add, Text, x420 y330 w110 h20 HwndhTC, Pop delay (ms):
TotemCtrls.Push(hTC)
TotemBodyCtrls.Push(hTC)
Gui, Add, Edit, x536 y328 w60 h20 vTotemActDelay gQueueAutoSave HwndhTC +Number, % TotemActDelay
TotemCtrls.Push(hTC)
TotemBodyCtrls.Push(hTC)
ThemedCtrls.Push(hTC)

; ---- hotbar keys ----
hC := AddPanel(CARDX, 390, CARDW, 162)
TotemCtrls.Push(hC)
TotemBodyCtrls.Push(hC)

Gui, Font, s8 Bold c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CX% y400 w%TXW% h16 HwndhTotemKeyHdr, HOTBAR KEYS
TotemCtrls.Push(hTotemKeyHdr)
TotemBodyCtrls.Push(hTotemKeyHdr)
Gui, Font, s9 Norm c%ColorText%, Segoe UI
TotemKeyTop := 422

TotemRowNames := ["Sundial","Clearcast","Tempest","Windset","Smokescreen","Eclipse","Aurora","Starfall","Shiny","Sparkling","Mutation"]
TotemRowLabel := {Sundial: "Sundial (day/night)", Clearcast: "Clearcast (clears weather)"
	, Tempest: "Tempest (Rain)", Windset: "Windset (Windy)", Smokescreen: "Smokescreen (Foggy)"
	, Eclipse: "Eclipse", Aurora: "Aurora", Starfall: "Starfall"
	, Shiny: "Shiny", Sparkling: "Sparkling", Mutation: "Mutation"}
TotemLblH := {}
TotemEdtH := {}

for i, nm in TotemRowNames
	{
	kvar := "TotemKey" . nm
	lt := TotemRowLabel[nm]
	Gui, Add, Text, x%CX% y%TotemKeyTop% w260 h20 HwndhTL, %lt%
	TotemCtrls.Push(hTL)
	TotemBodyCtrls.Push(hTL)
	SpecialBrushes[hTL] := {brush: hBrushCard, text: ColorWhiteBGR}
	TotemLblH[nm] := hTL
	Gui, Add, Edit, x%IX% y%TotemKeyTop% w70 h20 v%kvar% gQueueAutoSave HwndhTE Limit6, % %kvar%
	TotemCtrls.Push(hTE)
	TotemBodyCtrls.Push(hTE)
	ThemedCtrls.Push(hTE)
	TotemEdtH[nm] := hTE
	}

; ---- status ----
hC := AddPanel(CARDX, 562, CARDW, 96)
TotemCtrls.Push(hC)
TotemBodyCtrls.Push(hC)
Gui, Font, s8 Bold c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CX% y572 w%TXW% h16 HwndhC, STATUS
TotemCtrls.Push(hC)
TotemBodyCtrls.Push(hC)
Gui, Font, s9 Norm cFFFFFF, Segoe UI
Gui, Add, Text, x%CX% y592 w%TXW% h36 vTotemStatusText HwndhC, ---
TotemCtrls.Push(hC)
TotemBodyCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: 0xFFFFFF}
Gui, Font, s8 c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CX% y630 w%TXW% h28 HwndhTotemNote, Private servers only - totems cannot be used in public ones.`nCamera mode hides the weather icons, so it stays off while Auto Totem is on.
TotemCtrls.Push(hTotemNote)
TotemBodyCtrls.Push(hTotemNote)
SpecialBrushes[hTotemNote] := {brush: hBrushCard, text: ColorMutedBGR}
Gui, Font, s9 c%ColorMuted%, Segoe UI
TotemSelSanitize()
TotemListsRefresh()

return

;====================================================================================================;

TotemStatusTick:
if (TargetSection != "Totem")
	{
	SetTimer, TotemStatusTick, Off
	return
	}
if (!TotemAuto)
	TotemStat := "Auto Totem is off."
else if (TotemTime = "" and TotemWeather = "")
	TotemStat := "Waiting for the first check..."
else
	{
	TotemStat := "Time: " . (TotemTime = "" ? "?" : TotemTime)
	TotemStat .= "     Weather: " . (TotemWeather = "" ? "?" : TotemWeather)
	if (TotemEvents != "")
		TotemStat .= "     " . StrReplace(TotemEvents, "?", "unknown")
	TotemStat2 := TotemAssumeText()
	if (TotemStat2 != "")
		TotemStat2 := "Unknown icon = " . TotemStat2
	ct := TotemCoolText()
	if (ct != "")
		TotemStat2 .= (TotemStat2 = "" ? "" : "     ") . ct
	if (TotemStat2 != "")
		TotemStat .= "`n" . TotemStat2
	}
GuiControl, 1:, TotemStatusText, %TotemStat%
return
