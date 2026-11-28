
HudRender() {
	global pHudGfx, pHudBmp, hHudDC, hHudGui, HudSurfW, HudSurfH, HudGpOk, HudBuilt
	global HudFishCur, HudBarCur, HudNoteX, HudNote2X, HudZoneShown, HudFish2Cur, HudBar2Cur, HudBar2W, TrackLeft, TrackRight
	global FishBarLeft, FishBarRight, MaxLeftBar, MaxRightBar, RunWidth, WhiteBarSize
	bx := -1
	bw := -1
	if (!HudBuilt or !HudGpOk or !pHudGfx)
		return
	W := HudSurfW
	H := HudSurfH

	DllCall("gdiplus\GdipSetCompositingMode", "Ptr", pHudGfx, "Int", 1)
	DllCall("gdiplus\GdipGraphicsClear", "Ptr", pHudGfx, "UInt", 0x00000000)
	DllCall("gdiplus\GdipSetCompositingMode", "Ptr", pHudGfx, "Int", 0)

	trY := 9
	trH := 16
	trR := trH / 2

	; --- track ---------------------------------------------------------------------------------
	HudRoundRect(0, trY, W, trH, trR, 0xDC0A0D13)
	HudRoundOutline(0.75, trY + 0.75, W - 1.5, trH - 1.5, trR, 0x8C3A465A, 1.5)

	; --- edge zones the macro will not chase into ----------------------------------------------
	if (HudZoneShown)
		{
		zl := Round(MaxLeftBar - TrackLeft)
		zr := Round(MaxRightBar - TrackLeft)
		if (zl > 2)
			{
			HudRoundRect(0, trY, zl, trH, trR, 0x4DF59E0B)
			HudRoundRect(zl - 1.25, trY - 2, 2.5, trH + 4, 1.25, 0xE6FBB63C)
			}
		if (zr < W - 2)
			{
			HudRoundRect(zr, trY, W - zr, trH, trR, 0x4DF59E0B)
			HudRoundRect(zr - 1.25, trY - 2, 2.5, trH + 4, 1.25, 0xE6FBB63C)
			}
		}

	; --- the reeling bar, at its true width -----------------------------------------------------
	if (HudBarCur >= 0)
		{
		bw := HudBarW()
		if (bw > W)
			bw := W
		bx := Round(HudBarCur - TrackLeft - (bw / 2))
		if (bx < 0)
			bx := 0
		if (bx + bw > W)
			bx := W - bw
		HudRoundRect(bx, trY - 3, bw, trH + 6, (trH + 6) / 2, 0x4C5EA6FF)
		HudRoundOutline(bx + 1, trY - 2, bw - 2, trH + 4, (trH + 4) / 2, 0xE64EA1F7, 1.6)
		HudRoundRect(bx + (bw / 2) - 0.5, trY + 1, 1, trH - 2, 0.5, 0x805EA6FF)
		}
	if (HudBar2Cur >= 0 and HudBar2W > 0)
		{
		bw2 := HudBar2W
		if (bw2 > W)
			bw2 := W
		bx2 := Round(HudBar2Cur - TrackLeft - (bw2 / 2))
		if (bx2 < 0)
			bx2 := 0
		if (bx2 + bw2 > W)
			bx2 := W - bw2
		HudRoundRect(bx2, trY - 3, bw2, trH + 6, (trH + 6) / 2, 0x4C5EA6FF)
		HudRoundOutline(bx2 + 1, trY - 2, bw2 - 2, trH + 4, (trH + 4) / 2, 0xE64EA1F7, 1.6)
		HudRoundRect(bx2 + (bw2 / 2) - 0.5, trY + 1, 1, trH - 2, 0.5, 0x805EA6FF)
		}

	; --- notes ----------------------------------------------------------------------------------
	if (HudNote2X >= 0)
		{
		nx := Min(Max(Round(HudNote2X - TrackLeft), 0), W)
		HudRoundRect(nx - 1.5, trY + 1, 3, trH - 2, 1.5, 0xCC8C1856)
		}
	if (HudNoteX >= 0)
		{
		nx := Min(Max(Round(HudNoteX - TrackLeft), 0), W)
		HudRoundRect(nx - 2, trY - 1, 4, trH + 2, 2, 0xF2FF2D9B)
		}

	; --- the fish --------------------------------------------------------------------------------
	if (HudFishCur >= 0)
		{
		fx := Min(Max(HudFishCur - TrackLeft, 0), W)
		cy := trY + (trH / 2)
		HudEllipse(fx, cy, 11, 11, 0x2622C55E)
		HudEllipse(fx, cy, 6.5, 6.5, 0x4D22C55E)
		HudRoundRect(fx - 1.5, trY - 5, 3, trH + 10, 1.5, 0xE622C55E)
		HudEllipse(fx, cy, 3.6, 3.6, 0xFF34D96F)
		HudEllipse(fx - 1, cy - 1.2, 1.2, 1.2, 0xB3FFFFFF)
		}
	if (HudFish2Cur >= 0)
		{
		fx := Min(Max(HudFish2Cur - TrackLeft, 0), W)
		cy := trY + (trH / 2)
		HudEllipse(fx, cy, 11, 11, 0x2622C55E)
		HudEllipse(fx, cy, 6.5, 6.5, 0x4D22C55E)
		HudRoundRect(fx - 1.5, trY - 5, 3, trH + 10, 1.5, 0xE622C55E)
		HudEllipse(fx, cy, 3.6, 3.6, 0xFF34D96F)
		HudEllipse(fx - 1, cy - 1.2, 1.2, 1.2, 0xB3FFFFFF)
		}

	; --- push to screen ---------------------------------------------------------------------------
	DllCall("gdiplus\GdipFlush", "Ptr", pHudGfx, "Int", 0)
	VarSetCapacity(hsz, 8, 0)
	NumPut(W, hsz, 0, "Int")
	NumPut(H, hsz, 4, "Int")
	VarSetCapacity(hpt, 8, 0)
	VarSetCapacity(hbf, 4, 0)
	NumPut(0, hbf, 0, "UChar")
	NumPut(0, hbf, 1, "UChar")
	NumPut(255, hbf, 2, "UChar")
	NumPut(1, hbf, 3, "UChar")
	DllCall("UpdateLayeredWindow", "Ptr", hHudGui, "Ptr", 0, "Ptr", 0, "Ptr", &hsz
		, "Ptr", hHudDC, "Ptr", &hpt, "UInt", 0, "Ptr", &hbf, "UInt", 2)
}

HudDestroySurface:
if (pHudGfx)
	{
	DllCall("gdiplus\GdipDeleteGraphics", "Ptr", pHudGfx)
	pHudGfx := 0
	}
if (pHudBmp)
	{
	DllCall("gdiplus\GdipDisposeImage", "Ptr", pHudBmp)
	pHudBmp := 0
	}
if (hHudDC)
	{
	if (hHudOldBM)
		DllCall("SelectObject", "Ptr", hHudDC, "Ptr", hHudOldBM)
	DllCall("DeleteDC", "Ptr", hHudDC)
	hHudDC := 0
	hHudOldBM := 0
	}
if (hHudBM)
	{
	DllCall("DeleteObject", "Ptr", hHudBM)
	hHudBM := 0
	}
pHudBits := 0
return

;====================================================================================================;

ShowHud:
if (!HudBuilt)
	gosub, BuildHud
HudNeedW := Round(TrackRight - TrackLeft)
if (HudNeedW < 40)
	HudNeedW := 40
if (HudNeedW != HudSurfW or !HudGpOk)
	{
	HudW := HudNeedW
	HudGpOk := HudSurfaceMake(HudW, HudH)
	}
RobloxClientRect(RobloxHwnd, HudRX, HudRY)
HudX := HudRX + Round(TrackLeft)
HudY := HudRY + Round(FishBarTooltipHeight) - 11
Gui, Hud:Show, x%HudX% y%HudY% w%HudW% h%HudH% NoActivate
HudDirty := true
HudLastKey := ""
HudPrevT := 0
HudRenderAvg := 0
HudTickMs := 16
HudTickN := 0
settimer, HudSmooth, 16
return


HideHud:
settimer, HudSmooth, off
if (HudBuilt)
	Gui, Hud:Cancel
return
