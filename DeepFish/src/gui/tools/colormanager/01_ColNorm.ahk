
;====================================================================================================;


;----------------------------------------------------------------------------------------------------
;----------------------------------------------------------------------------------------------------

ColNorm(v) {
	t := Trim(v)
	if (t = "")
		return -1
	hadPrefix := false
	if (SubStr(t, 1, 1) = "#")
		{
		t := SubStr(t, 2)
		hadPrefix := true
		}
	else if (SubStr(t, 1, 2) = "0x" or SubStr(t, 1, 2) = "0X")
		{
		t := SubStr(t, 3)
		hadPrefix := true
		}
	if (RegExMatch(t, "^[0-9a-fA-F]{6}$"))
		{
		hv := "0x" . t
		return hv + 0
		}
	if (!hadPrefix and RegExMatch(t, "^[0-9]{1,8}$") and (t + 0) <= 0xFFFFFF)
		return t + 0        
	return -1
}

ColListToArray(str) {
	arr := []
	Loop, Parse, str, `,;| , %A_Space%%A_Tab%
		{
		cn := ColNorm(A_LoopField)
		if (cn >= 0)
			arr.Push(cn)
		}
	return arr
}

ColArrayToList(arr) {
	out := ""
	for i, v in arr
		out .= (out = "" ? "" : ", ") . Format("0x{:06X}", v)
	return out
}

ColListAdd(str, hex) {
	arr := ColListToArray(str)
	cn := ColNorm(hex)
	if (cn < 0)
		return ColArrayToList(arr)
	for i, v in arr
		{
		if (v = cn)
			return ColArrayToList(arr)
		}
	if (arr.MaxIndex() >= 9)
		return ColArrayToList(arr)
	arr.Push(cn)
	return ColArrayToList(arr)
}

ColListRemoveAt(str, idx) {
	arr := ColListToArray(str)
	if (idx < 1 or idx > arr.MaxIndex())
		return ColArrayToList(arr)
	arr.RemoveAt(idx)
	return ColArrayToList(arr)
}

CMStore(key, val) {
	global
	%key% := val
	CMSec := CMTargetSection[key]
	IniWrite, %val%, %ActiveProfileFile%, %CMSec%, %key%
	GuiControl, 1:, %key%, %val%
	gosub, RefreshSwatches
}

;----------------------------------------------------------------------------------------------------
;----------------------------------------------------------------------------------------------------

CMApplyTargets:
if (SpecialRod = "Tryhard Rod")
	CMTargetKeys := ["TryhardFishColors","TryhardBarColors","TryhardTrackColors","ArrowColor","NoteColor","PerfectGreenColor","PerfectWhiteColor"]
else if (SpecialRod = "Castbound")
	CMTargetKeys := ["CastboundFishColors","CastboundBarColors","CastboundTrackColors","ArrowColor","NoteColor","PerfectGreenColor","PerfectWhiteColor"]
else if (SpecialRod = "Stellarwave Melody")
	CMTargetKeys := ["StellarBarColors","StellarFishColors","StellarHeadColors","PerfectGreenColor","PerfectWhiteColor"]
else
	CMTargetKeys := ["FishColor","BarLeftColor","BarRightColor","ArrowColor","NoteColor","PerfectGreenColor","PerfectWhiteColor"]
CMSelOk := false
for CMSelI, CMSelK in CMTargetKeys
	{
	if (CMSelK = CMSel)
		CMSelOk := true
	}
if (!CMSelOk)
	CMSel := CMTargetKeys[1]
return

BuildColorManagerSection:

CMRowSw := []
CMRowTx := []
CMRowBt := []
CMNavH := {}

; ---- left: which color ----
hC := AddPanel(CARDX, 162, 218, 356)
CMCtrls.Push(hC)

Gui, Font, s8 Bold c%ColorMuted%, Segoe UI
Gui, Add, Text, x204 y174 w186 h16 HwndhC, COLOR
CMCtrls.Push(hC)
Gui, Font, s9 Norm c%ColorText%, Segoe UI

CMy := 196
Loop, 7
	{
	i := A_Index
	lb := (i <= CMTargetKeys.MaxIndex()) ? CMTargetLabel[CMTargetKeys[i]] : ""
	Gui, Add, Text, x196 y%CMy% w202 h28 +0x200 vCMNav%i% gCMNavClick HwndhCMN, %lb%
	CMCtrls.Push(hCMN)
	CMNavH[i] := hCMN
	CMy += 30
	}

Gui, Font, s9 Bold c%ColorAccent%, Segoe UI
Gui, Add, Text, x204 y414 w186 h28 Center +0x100 +0x200 gCMPickAdd HwndhC, 🎯  Pick from screen  (F9)
CMCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: ColorAccentBGR}
RoundCtrl(hC, 186, 28, 7)
Gui, Font, s9 Norm c%ColorText%, Segoe UI
Gui, Add, Text, x204 y446 w186 h28 Center +0x100 +0x200 gCMTypeAdd HwndhC, ＋  Type a hex value
CMCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: ColorTextBGR}
RoundCtrl(hC, 186, 28, 7)
Gui, Font, s9 Norm c%ColorRed%, Segoe UI
Gui, Add, Text, x204 y478 w186 h28 Center +0x100 +0x200 gCMClearAll HwndhC, Clear this list
CMCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: ColorRedBGR}
RoundCtrl(hC, 186, 28, 7)

; ---- right: the list ----
hC := AddPanel(418, 162, 326, 356)
CMCtrls.Push(hC)

Gui, Font, s11 Bold c%ColorAccent%, Segoe UI
Gui, Add, Text, x434 y176 w294 h22 vCMTitle HwndhC, Fish line
CMCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: ColorAccentBGR}
Gui, Font, s9 Norm cFFFFFF, Segoe UI
Gui, Add, Text, x434 y200 w294 h56 vCMHint HwndhC,
CMCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: 0xFFFFFF}

Gui, Font, s9 Norm c%ColorText%, Segoe UI
CMy := 262
Loop, %CMRowMax%
	{
	ri := A_Index
	Gui, Add, Progress, x434 y%CMy% w40 h22 vCMSw%ri% HwndhCMS Background202020, 0
	CMCtrls.Push(hCMS)
	CMRowSw.Push(hCMS)
	Gui, Add, Text, x482 y%CMy% w160 h22 +0x200 vCMHex%ri% HwndhCMT, --
	CMCtrls.Push(hCMT)
	SpecialBrushes[hCMT] := {brush: hBrushCard, text: 0xFFFFFF}
	CMRowTx.Push(hCMT)
	Gui, Add, Text, x656 y%CMy% w26 h22 Center +0x100 +0x200 vCMDel%ri% gCMRowDelete HwndhCMB, ✕
	CMCtrls.Push(hCMB)
	SpecialBrushes[hCMB] := {brush: hBrushCard, text: ColorRedBGR}
	CMRowBt.Push(hCMB)
	CMy += 24
	}

Gui, Font, s9 Norm c%ColorMuted%, Segoe UI
Gui, Add, Text, x434 y264 w294 h60 vCMEmpty HwndhC, Nothing picked for this one yet.`n`nUse "Pick from screen" and click the color in game.
CMCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: ColorMutedBGR}

Gui, Font, s9 Norm c%ColorAccent%, Segoe UI
Gui, Add, Text, x434 y482 w294 h26 Center +0x100 +0x200 vCMCopyBtn gCMCopyBar HwndhC, ⇄  Copy to the other end
CMCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: ColorAccentBGR}
RoundCtrl(hC, 294, 26, 7)

Gui, Font, s9 Norm c%ColorMuted%, Segoe UI
return
