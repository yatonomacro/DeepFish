
CMCopyBar:
if (CMSel = "BarLeftColor")
	CMStore("BarRightColor", BarLeftColor)
else if (CMSel = "BarRightColor")
	CMStore("BarLeftColor", BarRightColor)
gosub, ShowSection
return

;====================================================================================================;

CMNavClick:
CMIdx := SubStr(A_GuiControl, 6)
if (CMIdx >= 1 and CMIdx <= CMTargetKeys.MaxIndex())
	CMSel := CMTargetKeys[CMIdx]
gosub, CMRefresh
gosub, RepaintGui
return

CMRefresh:
gosub, CMApplyTargets
if (!CMNavH)
	return
Loop, 7
	{
	i := A_Index
	if (i > CMTargetKeys.MaxIndex())
		{
		GuiControl, 1:Hide, CMNav%i%
		continue
		}
	k := CMTargetKeys[i]
	h := CMNavH[i]
	if (k = CMSel)
		SpecialBrushes[h] := {brush: hBrushBG, text: ColorAccentBGR}
	else
		SpecialBrushes[h] := {brush: hBrushCard, text: ColorTextBGR}
	CMCnt := ColCount(%k%)
	GuiControl, 1:, CMNav%i%, % (k = CMSel ? "  ▸ " : "     ") . CMTargetLabel[k]
		. (CMCnt ? "      " . CMCnt : "      not set")
	GuiControl, 1:Show, CMNav%i%
	}
GuiControl, 1:, CMTitle, % CMTargetLabel[CMSel]
GuiControl, 1:, CMHint, % CMTargetHint[CMSel]
if (CMSel = "BarLeftColor")
	{
	GuiControl, 1:, CMCopyBtn, ⇄  Copy this list to Bar - right end
	GuiControl, 1:Show, CMCopyBtn
	}
else if (CMSel = "BarRightColor")
	{
	GuiControl, 1:, CMCopyBtn, ⇄  Copy this list to Bar - left end
	GuiControl, 1:Show, CMCopyBtn
	}
else
	GuiControl, 1:Hide, CMCopyBtn
CMList := ColListToArray(%CMSel%)
CMn := CMList.MaxIndex()
if (!CMn)
	CMn := 0
Loop, %CMRowMax%
	{
	ri := A_Index
	if (ri <= CMn)
		{
		hx := Format("0x{:06X}", CMList[ri])
		sw := SubStr(hx, 3)
		GuiControl, 1:+Background%sw%, CMSw%ri%
		GuiControl, 1:, CMHex%ri%, % hx . (ri = 1 ? "      (primary)" : "")
		GuiControl, 1:Show, CMSw%ri%
		GuiControl, 1:Show, CMHex%ri%
		GuiControl, 1:Show, CMDel%ri%
		}
	else
		{
		GuiControl, 1:Hide, CMSw%ri%
		GuiControl, 1:Hide, CMHex%ri%
		GuiControl, 1:Hide, CMDel%ri%
		}
	}
if (CMn = 0)
	GuiControl, 1:Show, CMEmpty
else
	GuiControl, 1:Hide, CMEmpty
return

CMRowDelete:
CMIdx := SubStr(A_GuiControl, 6)
CMStore(CMSel, ColListRemoveAt(%CMSel%, CMIdx))
gosub, ShowSection
return

CMClearAll:
CMStore(CMSel, "")
gosub, ShowSection
return

CMTypeAdd:
Gui, 1:+OwnDialogs
InputBox, CMTyped, Add color, Enter a hex color (for example 0xF1F1F1):, , 320, 130
if ErrorLevel
	return
CMTyped := Trim(CMTyped)
CMTest := ColListToArray(CMTyped)
if (!CMTest.MaxIndex())
	{
	msgbox, 4144, DeepFish, That is not a hex color. Use six hex digits, like 0xF1F1F1.
	return
	}
CMStore(CMSel, ColListAdd(%CMSel%, CMTest[1]))
gosub, ShowSection
return

CMPickAdd:
FreezeTarget := CMSel
FreezeMode := "add"
gosub, FreezePick
return

FreezePickHotkey:
if (FreezeActive)
	return
gosub, CMApplyTargets
FreezeTarget := CMSel
FreezeMode := "add"
gosub, FreezePick
return

OpenColorManager:
if (!ReadThisAccepted)
	{
	gosub, ReadThisLockedNotice
	return
	}
gosub, DisarmHotkeys
if (!WinExist("DeepFish BETA"))
	Gui, 1:Show
TargetSection := "Minigame"
MiniTab := "Colors"
gosub, ShowSection
return
