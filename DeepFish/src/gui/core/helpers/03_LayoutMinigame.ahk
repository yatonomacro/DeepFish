
LayoutMinigame() {
	global MgBlocks, MgVisible, SpecialRod, ControlMode, CARDX, MiniTop
	MgVisible := {}
	vis := ["mode"]
	if (SpecialRod = "Halibut Harpoon")
		vis.Push("halicol")
	if (SpecialRod = "Remembrance")
		vis.Push("remem")
	if (SpecialRod = "Pinions Aria")
		vis.Push("notes")
	else if ((ControlMode != "Lines" or SpecialRod = "Remembrance") and SpecialRod != "Tryhard Rod" and SpecialRod != "Stellarwave Melody")
		vis.Push("colors")
	if (SpecialRod = "Stellarwave Melody")
		{
		vis.Push("stellar")
		vis.Push("swcol")
		}
	if (SpecialRod = "Tryhard Rod")
		vis.Push("trycol")
	if (SpecialRod = "Castbound")
		vis.Push("cbcol")
	if (SpecialRod = "Requiem")
		vis.Push("reel")
	if (SpecialRod = "Black Fairy")
		vis.Push("fairy")
	if (SpecialRod = "Recordbreaker")
		vis.Push("record")
	if (ControlMode = "Manual")
		vis.Push("manual")
	else
		vis.Push("precision")
	vis.Push("barctl")
	if (ControlMode = "Manual")
		vis.Push("manrules")
	else
		vis.Push("precrules")
	vis.Push("detcheck")
	y := MiniTop
	for i, nm in vis
		{
		b := MgBlocks[nm]
		if (!IsObject(b))
			continue
		MgVisible[nm] := 1
		SetBase(b.card, CARDX, y)
		for j, h in b.ctrls
			SetBase(h, b.dxs[j], y + b.dys[j])
		y += b.h + 10
		}
}

AddPanel(px, py, pw, ph, pr := 10) {
	global SpecialBrushes, hBrushCard, ColorTextBGR, CardRects, CtrlRgnR, CtrlW, CtrlH
	if (!IsObject(CardRects))
		CardRects := []
	CardRects.Push({x: px, y: py, w: pw, h: ph})
	Gui, 1:Add, Text, x%px% y%py% w%pw% h%ph% HwndhPnl
	SpecialBrushes[hPnl] := {brush: hBrushCard, text: ColorTextBGR}
	if (pr > 0)
		RoundCtrl(hPnl, pw, ph, pr)
	return hPnl
}

FixCardBrushes(lst) {
	global SpecialBrushes, hBrushCard, ColorTextBGR, CardRects, GuiHwnd, DpiF
	if (!IsObject(CardRects))
		return
	for i, h in lst
		{
		if (SpecialBrushes.HasKey(h))
			continue
		VarSetCapacity(fcr, 16, 0)
		DllCall("GetWindowRect", "Ptr", h, "Ptr", &fcr)
		VarSetCapacity(fcp, 8, 0)
		NumPut(NumGet(fcr, 0, "Int"), fcp, 0, "Int")
		NumPut(NumGet(fcr, 4, "Int"), fcp, 4, "Int")
		DllCall("ScreenToClient", "Ptr", GuiHwnd, "Ptr", &fcp)
		cx := Round(NumGet(fcp, 0, "Int") / DpiF)
		cy := Round(NumGet(fcp, 4, "Int") / DpiF)
		for j, rc in CardRects
			{
			if (cx >= rc.x and cy >= rc.y and cx < rc.x + rc.w and cy < rc.y + rc.h)
				{
				SpecialBrushes[h] := {brush: hBrushCard, text: ColorTextBGR}
				break
				}
			}
		}
}

RoundCtrl(h, w, ht, r) {
	global CtrlRgnR, CtrlW, CtrlH, DpiF
	CtrlRgnR[h] := r
	CtrlW[h] := w
	CtrlH[h] := ht
	rgn := DllCall("CreateRoundRectRgn", "Int", 0, "Int", 0, "Int", Round(w * DpiF) + 1, "Int", Round(ht * DpiF) + 1
		, "Int", Round(r * 2 * DpiF), "Int", Round(r * 2 * DpiF), "Ptr")
	DllCall("SetWindowRgn", "Ptr", h, "Ptr", rgn, "Int", true)
}
