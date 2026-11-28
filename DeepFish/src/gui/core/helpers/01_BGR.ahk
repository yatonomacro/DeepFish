

BGR(hex) {
	r := "0x" . SubStr(hex,1,2)
	g := "0x" . SubStr(hex,3,2)
	b := "0x" . SubStr(hex,5,2)
	return (b<<16) | (g<<8) | r
}

EnsureBrush(ByRef hBrush, hexColor) {
	if (!hBrush)
		hBrush := DllCall("CreateSolidBrush", "UInt", BGR(hexColor), "Ptr")
	return hBrush
}

WM_CTLCOLOREDIT(wParam, lParam, msg, hwnd) {
	global hBrushInput, ColorInputBGR, ColorInput, hMgCodeBox, hBrushWhite
	if (hMgCodeBox and lParam = hMgCodeBox)
		{
		DllCall("SetTextColor", "Ptr", wParam, "UInt", 0x101010)
		DllCall("SetBkColor", "Ptr", wParam, "UInt", 0xFFFFFF)
		return EnsureBrush(hBrushWhite, "FFFFFF")
		}
	DllCall("SetBkMode", "Ptr", wParam, "Int", 1)
	DllCall("SetTextColor", "Ptr", wParam, "UInt", 0xFFFFFF)
	DllCall("SetBkColor", "Ptr", wParam, "UInt", ColorInputBGR)
	return EnsureBrush(hBrushInput, ColorInput)
}

WM_CTLCOLORBTN(wParam, lParam, msg, hwnd) {
	global hBrushBG, ColorTextBGR, ColorBG
	DllCall("SetBkMode", "Ptr", wParam, "Int", 1)
	DllCall("SetTextColor", "Ptr", wParam, "UInt", ColorTextBGR)
	return EnsureBrush(hBrushBG, ColorBG)
}

WM_MOUSEMOVE(wParam, lParam, msg, hwnd) {
	global IconTips
	static lastHwnd := 0
	if (hwnd = lastHwnd)
		return
	lastHwnd := hwnd
	if (IsObject(IconTips) and IconTips.HasKey(hwnd))
		{
		ToolTip, % IconTips[hwnd], , , 3
		SetTimer, ClearIconTip, 120
		}
	else
		ToolTip, , , , 3
}

WM_SETCURSOR(wParam, lParam, msg, hwnd) {
	global hVersionsBtn
	if (hVersionsBtn and wParam = hVersionsBtn)
		{
		DllCall("SetCursor", "Ptr", DllCall("LoadCursor", "Ptr", 0, "Ptr", 32649, "Ptr"))
		return true
		}
}

WM_MOUSEWHEEL(wParam, lParam, msg, hwnd) {
	global hFaqBox, GuiHwnd, SIDEW, HEADH, BARH, DpiF
	mwD := (wParam >> 16) & 0xFFFF
	if (mwD > 32767)
		mwD -= 65536
	MouseGetPos, , , , mwCtl, 2
	if (hFaqBox and mwCtl = hFaqBox)
		{
		mwLines := (mwD > 0) ? -3 : 3
		SendMessage, 0xB6, 0, %mwLines%, , ahk_id %hFaqBox%
		return 0
		}
	if (!GuiHwnd)
		return
	mwSx := lParam & 0xFFFF
	if (mwSx > 32767)
		mwSx -= 65536
	mwSy := (lParam >> 16) & 0xFFFF
	if (mwSy > 32767)
		mwSy -= 65536
	VarSetCapacity(mwPt, 8, 0)
	NumPut(mwSx, mwPt, 0, "Int")
	NumPut(mwSy, mwPt, 4, "Int")
	DllCall("ScreenToClient", "Ptr", GuiHwnd, "Ptr", &mwPt)
	mwCx := NumGet(mwPt, 0, "Int") / DpiF
	mwCy := NumGet(mwPt, 4, "Int") / DpiF
	if (mwCx < SIDEW or mwCy < HEADH + BARH)
		return
	ScrollBy((mwD > 0) ? -66 : 66)
	return 0
}

WM_CTLCOLORSTATIC(wParam, lParam, msg, hwnd) {
	global hBrushBG, hBrushGreen, hBrushRed, hStartStopBtnHwnd, SpecialBrushes, MacroRunning, ColorTextBGR
	global ColorBG, ColorGreen, ColorRed, hFrzGui
	if (hFrzGui and DllCall("GetParent", "Ptr", lParam, "Ptr") = hFrzGui)
		return
	DllCall("SetBkMode", "Ptr", wParam, "Int", 1)
	if (lParam = hStartStopBtnHwnd)
		{
		DllCall("SetTextColor", "Ptr", wParam, "UInt", 0xFFFFFF)
		if (MacroRunning)
			return EnsureBrush(hBrushRed, ColorRed)
		return EnsureBrush(hBrushGreen, ColorGreen)
		}
	if (IsObject(SpecialBrushes) and SpecialBrushes.HasKey(lParam))
		{
		e := SpecialBrushes[lParam]
		if (e.brush)
			{
			DllCall("SetTextColor", "Ptr", wParam, "UInt", e.text)
			return e.brush
			}
		}
	DllCall("SetTextColor", "Ptr", wParam, "UInt", ColorTextBGR)
	return EnsureBrush(hBrushBG, ColorBG)
}

;====================================================================================================;

;====================================================================================================;
;====================================================================================================;

CtrlSnapPos(h, ByRef cx, ByRef cy, ByRef cw, ByRef ch) {
	global GuiHwnd, DpiF
	VarSetCapacity(sr, 16, 0)
	DllCall("GetWindowRect", "Ptr", h, "Ptr", &sr)
	VarSetCapacity(sp, 8, 0)
	NumPut(NumGet(sr, 0, "Int"), sp, 0, "Int")
	NumPut(NumGet(sr, 4, "Int"), sp, 4, "Int")
	DllCall("ScreenToClient", "Ptr", GuiHwnd, "Ptr", &sp)
	cx := Round(NumGet(sp, 0, "Int") / DpiF)
	cy := Round(NumGet(sp, 4, "Int") / DpiF)
	cw := Round((NumGet(sr, 8, "Int") - NumGet(sr, 0, "Int")) / DpiF)
	ch := Round((NumGet(sr, 12, "Int") - NumGet(sr, 4, "Int")) / DpiF)
}

SnapshotBase(lst) {
	global CtrlBaseX, CtrlBaseY, CtrlW, CtrlH
	for i, h in lst
		{
		if (CtrlBaseY.HasKey(h))
			continue
		CtrlSnapPos(h, cx, cy, cw, ch)
		CtrlBaseX[h] := cx
		CtrlBaseY[h] := cy
		CtrlW[h] := cw
		CtrlH[h] := ch
		}
}

SetBase(h, x, y) {
	global CtrlBaseX, CtrlBaseY, CtrlW, CtrlH
	CtrlBaseX[h] := x
	CtrlBaseY[h] := y
	if (!CtrlH.HasKey(h) or !CtrlW.HasKey(h))
		{
		CtrlSnapPos(h, cx, cy, cw, ch)
		CtrlW[h] := cw
		CtrlH[h] := ch
		}
}

ShowList(lst, cond) {
	for i, h in lst
		GuiControl, % (cond ? "1:Show" : "1:Hide"), %h%
}

CollectVisible() {
	global AllManaged, VisibleCtrls
	VisibleCtrls := []
	for i, h in AllManaged
		{
		if (DllCall("GetWindowLong", "Ptr", h, "Int", -16) & 0x10000000)
			VisibleCtrls.Push(h)
		}
}
