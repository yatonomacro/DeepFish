
;====================================================================================================;

BuildHud:
gosub, HudDestroySurface
if (HudBuilt)
	Gui, Hud:Destroy
HudW := Round(TrackRight - TrackLeft)
if (HudW < 40)
	HudW := 40
HudH := 34
Gui, Hud:New, +AlwaysOnTop -Caption +ToolWindow +E0x80020 +HwndhHudGui
Gui, Hud:Color, 010101
Gui, Hud:Margin, 0, 0
Gui, Hud:Show, NoActivate Hide, DeepFishHud
HudBuilt := true
HudGpOk := HudSurfaceMake(HudW, HudH)
HudFishTgt := -1
HudBarTgt := -1
HudFishCur := -1
HudBarCur := -1
HudNoteX := -1
HudNote2X := -1
HudFish2Tgt := -1
HudFish2Cur := -1
HudBar2Tgt := -1
HudBar2Cur := -1
HudBar2W := 0
HudZoneShown := false
BarWTrust := 0
HudWRing := []
HudWMed := 0
HudDirty := true
HudLastKey := ""
HudPrevT := 0
return

;====================================================================================================;
;====================================================================================================;

HudGdipStart() {
	global HudGdipToken
	if (HudGdipToken)
		return true
	if (!DllCall("GetModuleHandle", "Str", "gdiplus", "Ptr"))
		{
		if (!DllCall("LoadLibrary", "Str", "gdiplus", "Ptr"))
			return false
		}
	VarSetCapacity(gsi, A_PtrSize = 8 ? 24 : 16, 0)
	NumPut(1, gsi, 0, "UInt")
	if (DllCall("gdiplus\GdiplusStartup", "Ptr*", gtk, "Ptr", &gsi, "Ptr", 0, "UInt") != 0)
		return false
	HudGdipToken := gtk
	return true
}

HudSurfaceMake(w, h) {
	global hHudDC, hHudBM, hHudOldBM, pHudBits, pHudGfx, pHudBmp, HudSurfW, HudSurfH
	gosub, HudDestroySurface
	if (!HudGdipStart())
		return false
	hdcS := DllCall("GetDC", "Ptr", 0, "Ptr")
	hHudDC := DllCall("CreateCompatibleDC", "Ptr", hdcS, "Ptr")
	DllCall("ReleaseDC", "Ptr", 0, "Ptr", hdcS)
	if (!hHudDC)
		return false
	VarSetCapacity(hbi, 40, 0)
	NumPut(40, hbi, 0, "UInt")
	NumPut(w, hbi, 4, "Int")
	NumPut(-h, hbi, 8, "Int")
	NumPut(1, hbi, 12, "UShort")
	NumPut(32, hbi, 14, "UShort")
	NumPut(0, hbi, 16, "UInt")
	hHudBM := DllCall("CreateDIBSection", "Ptr", hHudDC, "Ptr", &hbi, "UInt", 0, "Ptr*", pHudBits, "Ptr", 0, "UInt", 0, "Ptr")
	if (!hHudBM)
		return false
	hHudOldBM := DllCall("SelectObject", "Ptr", hHudDC, "Ptr", hHudBM, "Ptr")

	if (DllCall("gdiplus\GdipCreateBitmapFromScan0", "Int", w, "Int", h, "Int", w*4
		, "Int", 0xE200B, "Ptr", pHudBits, "Ptr*", pbm) != 0)
		return false
	pHudBmp := pbm
	if (DllCall("gdiplus\GdipGetImageGraphicsContext", "Ptr", pHudBmp, "Ptr*", pg) != 0)
		return false
	pHudGfx := pg
	DllCall("gdiplus\GdipSetSmoothingMode", "Ptr", pHudGfx, "Int", 4)
	DllCall("gdiplus\GdipSetPixelOffsetMode", "Ptr", pHudGfx, "Int", 2)
	HudSurfW := w
	HudSurfH := h
	return true
}

HudWPush(w) {
	global HudWRing, HudWMed
	if (w <= 0)
		return
	if (!IsObject(HudWRing))
		HudWRing := []
	HudWRing.Push(w)
	if (HudWRing.MaxIndex() > 5)
		HudWRing.RemoveAt(1)
	n := HudWRing.MaxIndex()
	srt := []
	Loop, %n%
		srt.Push(HudWRing[A_Index])
	i := 2
	while (i <= n)
		{
		v := srt[i]
		j := i - 1
		while (j >= 1 and srt[j] > v)
			{
			srt[j+1] := srt[j]
			j--
			}
		srt[j+1] := v
		i++
		}
	HudWMed := srt[(n // 2) + 1]
}

HudBarW() {
	global BarWTrust, WhiteBarSize, RunWidth, HudWMed, HudWRing
	if (HudWMed > 8 and IsObject(HudWRing) and HudWRing.MaxIndex() >= 3)
		return HudWMed
	if (WhiteBarSize > 8)
		return WhiteBarSize
	if (BarWTrust > 8)
		return BarWTrust
	return (RunWidth > 8) ? RunWidth : 8
}

HudRoundRect(x, y, w, h, r, argb) {
	global pHudGfx
	if (w <= 0 or h <= 0)
		return
	if (r*2 > h)
		r := h/2
	if (r*2 > w)
		r := w/2
	if (r < 0.5)
		r := 0.5
	d := r*2
	DllCall("gdiplus\GdipCreatePath", "Int", 0, "Ptr*", pth)
	DllCall("gdiplus\GdipAddPathArc", "Ptr", pth, "Float", x, "Float", y, "Float", d, "Float", d, "Float", 180, "Float", 90)
	DllCall("gdiplus\GdipAddPathArc", "Ptr", pth, "Float", x+w-d, "Float", y, "Float", d, "Float", d, "Float", 270, "Float", 90)
	DllCall("gdiplus\GdipAddPathArc", "Ptr", pth, "Float", x+w-d, "Float", y+h-d, "Float", d, "Float", d, "Float", 0, "Float", 90)
	DllCall("gdiplus\GdipAddPathArc", "Ptr", pth, "Float", x, "Float", y+h-d, "Float", d, "Float", d, "Float", 90, "Float", 90)
	DllCall("gdiplus\GdipClosePathFigure", "Ptr", pth)
	DllCall("gdiplus\GdipCreateSolidFill", "UInt", argb, "Ptr*", br)
	DllCall("gdiplus\GdipFillPath", "Ptr", pHudGfx, "Ptr", br, "Ptr", pth)
	DllCall("gdiplus\GdipDeleteBrush", "Ptr", br)
	DllCall("gdiplus\GdipDeletePath", "Ptr", pth)
}

HudRoundOutline(x, y, w, h, r, argb, thick) {
	global pHudGfx
	if (w <= 0 or h <= 0)
		return
	if (r*2 > h)
		r := h/2
	if (r*2 > w)
		r := w/2
	if (r < 0.5)
		r := 0.5
	d := r*2
	DllCall("gdiplus\GdipCreatePath", "Int", 0, "Ptr*", pth)
	DllCall("gdiplus\GdipAddPathArc", "Ptr", pth, "Float", x, "Float", y, "Float", d, "Float", d, "Float", 180, "Float", 90)
	DllCall("gdiplus\GdipAddPathArc", "Ptr", pth, "Float", x+w-d, "Float", y, "Float", d, "Float", d, "Float", 270, "Float", 90)
	DllCall("gdiplus\GdipAddPathArc", "Ptr", pth, "Float", x+w-d, "Float", y+h-d, "Float", d, "Float", d, "Float", 0, "Float", 90)
	DllCall("gdiplus\GdipAddPathArc", "Ptr", pth, "Float", x, "Float", y+h-d, "Float", d, "Float", d, "Float", 90, "Float", 90)
	DllCall("gdiplus\GdipClosePathFigure", "Ptr", pth)
	DllCall("gdiplus\GdipCreatePen1", "UInt", argb, "Float", thick, "Int", 2, "Ptr*", pen)
	DllCall("gdiplus\GdipDrawPath", "Ptr", pHudGfx, "Ptr", pen, "Ptr", pth)
	DllCall("gdiplus\GdipDeletePen", "Ptr", pen)
	DllCall("gdiplus\GdipDeletePath", "Ptr", pth)
}

HudEllipse(cx, cy, rx, ry, argb) {
	global pHudGfx
	DllCall("gdiplus\GdipCreateSolidFill", "UInt", argb, "Ptr*", br)
	DllCall("gdiplus\GdipFillEllipse", "Ptr", pHudGfx, "Ptr", br, "Float", cx-rx, "Float", cy-ry, "Float", rx*2, "Float", ry*2)
	DllCall("gdiplus\GdipDeleteBrush", "Ptr", br)
}
