Gui, Font, s9 Bold c%ColorMuted%, Segoe UI
FaqTabH := []
FaqTabX := CARDX
for i, nm in FaqNames
	{
	Gui, Add, Text, x%FaqTabX% y152 w88 h28 Center +0x100 +0x200 vFaqTab%i% gFaqTabClick HwndhFT, %nm%
	RoundCtrl(hFT, 88, 28, 8)
	FaqTabH.Push(hFT)
	FaqCtrls.Push(hFT)
	FaqTabX += 93
	}

Gui, Font, s9 Norm cFFFFFF, Consolas
FaqStart := FaqTexts[1]
Gui, Add, Edit, x%CARDX% y186 w%CARDW% h314 ReadOnly VScroll +0x4 vFaqBox HwndhFaqBox, %FaqStart%
FaqCtrls.Push(hFaqBox)
ThemedCtrls.Push(hFaqBox)
SpecialBrushes[hFaqBox] := {brush: hBrushCard, text: 0xFFFFFF}
Gui, Font, s9 Norm c%ColorText%, Segoe UI
FaqTab := 1
gosub, FaqPaintTabs

return

FaqTabClick:
FaqTab := SubStr(A_GuiControl, 7) + 0
GuiControl, 1:, FaqBox, % FaqTexts[FaqTab]
gosub, FaqPaintTabs
return

FaqPaintTabs:
for i, h in FaqTabH
	{
	if (i = FaqTab)
		SpecialBrushes[h] := {brush: hBrushAccent, text: 0x101010}
	else
		SpecialBrushes[h] := {brush: hBrushBorder, text: ColorTextBGR}
	WinSet, Redraw, , ahk_id %h%
	}
return
