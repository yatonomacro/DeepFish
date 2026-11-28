
ApplyScroll() {
	global VisibleCtrls, CtrlBaseX, CtrlBaseY, CtrlW, CtrlH, CtrlRgnR, CtrlClip
	global SecScroll, SecMaxScroll, TargetSection, WINH, WINW, SecTopEdge, GuiHwnd
	global SbTrack, SbThumb, SbTrackH, SbThumbH, SbShown, DpiF
	bot := 0
	for i, h in VisibleCtrls
		{
		if (!CtrlBaseY.HasKey(h))
			continue
		bb := CtrlBaseY[h] + CtrlH[h]
		if (bb > bot)
			bot := bb
		}
	mx := bot + 14 - WINH
	if (mx < 0)
		mx := 0
	SecMaxScroll := mx
	off := SecScroll.HasKey(TargetSection) ? SecScroll[TargetSection] : 0
	if (off > mx)
		off := mx
	if (off < 0)
		off := 0
	SecScroll[TargetSection] := off

	if (SbTrack and SbThumb)
		{
		SbTop := SecTopEdge + 6
		SbH := WINH - SbTop - 12
		SbX := WINW - 15
		if (mx <= 0 or SbH < 40)
			{
			if (SbShown != 0)
				{
				SbShown := 0
				GuiControl, 1:Hide, %SbTrack%
				GuiControl, 1:Hide, %SbThumb%
				}
			}
		else
			{
			SbView := WINH - SecTopEdge
			SbTh := Round(SbH * SbView / (SbView + mx))
			if (SbTh < 30)
				SbTh := 30
			if (SbTh > SbH)
				SbTh := SbH
			SbY := SbTop + Round((SbH - SbTh) * off / mx)
			GuiControl, 1:Move, %SbTrack%, % "x" . SbX . " y" . SbTop . " w9 h" . SbH
			GuiControl, 1:Move, %SbThumb%, % "x" . SbX . " y" . SbY . " w9 h" . SbTh
			if (SbTrackH != SbH)
				{
				SbTrackH := SbH
				SbRgn := DllCall("CreateRoundRectRgn", "Int", 0, "Int", 0, "Int", Round(9 * DpiF) + 1, "Int", Round(SbH * DpiF) + 1
					, "Int", Round(9 * DpiF), "Int", Round(9 * DpiF), "Ptr")
				DllCall("SetWindowRgn", "Ptr", SbTrack, "Ptr", SbRgn, "Int", true)
				}
			if (SbThumbH != SbTh)
				{
				SbThumbH := SbTh
				SbRgn := DllCall("CreateRoundRectRgn", "Int", 0, "Int", 0, "Int", Round(9 * DpiF) + 1, "Int", Round(SbTh * DpiF) + 1
					, "Int", Round(9 * DpiF), "Int", Round(9 * DpiF), "Ptr")
				DllCall("SetWindowRgn", "Ptr", SbThumb, "Ptr", SbRgn, "Int", true)
				}
			if (SbShown != 1)
				{
				SbShown := 1
				GuiControl, 1:Show, %SbTrack%
				GuiControl, 1:Show, %SbThumb%
				}
			}
		}

	n := VisibleCtrls.MaxIndex()
	if (!n)
		return
	shrunk := []
	hdwp := DllCall("BeginDeferWindowPos", "Int", n, "Ptr")
	for i, h in VisibleCtrls
		{
		if (!CtrlBaseY.HasKey(h))
			continue
		ny := CtrlBaseY[h] - off
		if (!IsCard(h))
			{
			if (ny < SecTopEdge)
				ny := -6000
			hdwp := DllCall("DeferWindowPos", "Ptr", hdwp, "Ptr", h, "Ptr", 0
				, "Int", Round(CtrlBaseX[h] * DpiF), "Int", (ny = -6000) ? ny : Round(ny * DpiF), "Int", 0, "Int", 0, "UInt", 0x001D, "Ptr")
			continue
			}
		cw := CtrlW[h]
		ch := CtrlH[h]
		nh := ch
		cut := 0
		if (ny + ch <= SecTopEdge)
			ny := -6000
		else if (ny < SecTopEdge)
			{
			cut := SecTopEdge - ny
			nh := ch - cut
			ny := SecTopEdge
			}
		shrunk.Push({h: h, cut: cut, w: cw, r: CtrlRgnR[h], ht: nh})
		hdwp := DllCall("DeferWindowPos", "Ptr", hdwp, "Ptr", h, "Ptr", 0
			, "Int", Round(CtrlBaseX[h] * DpiF), "Int", (ny = -6000) ? ny : Round(ny * DpiF)
			, "Int", Round(cw * DpiF), "Int", Round(nh * DpiF), "UInt", 0x0014, "Ptr")
		}
	DllCall("EndDeferWindowPos", "Ptr", hdwp)

	for i, e in shrunk
		{
		h := e.h
		prev := CtrlClip.HasKey(h) ? CtrlClip[h] : 0
		if (e.cut = prev)
			continue
		CtrlClip[h] := e.cut
		if (e.cut > 0)
			DllCall("SetWindowRgn", "Ptr", h, "Ptr", 0, "Int", true)
		else
			{
			rgn := DllCall("CreateRoundRectRgn", "Int", 0, "Int", 0, "Int", Round(e.w * DpiF) + 1, "Int", Round(e.ht * DpiF) + 1
				, "Int", Round(e.r * 2 * DpiF), "Int", Round(e.r * 2 * DpiF), "Ptr")
			DllCall("SetWindowRgn", "Ptr", h, "Ptr", rgn, "Int", true)
			}
		}
	DllCall("RedrawWindow", "Ptr", GuiHwnd, "Ptr", 0, "Ptr", 0, "UInt", 0x0185)
}

IsCard(h) {
	global CtrlRgnR, CtrlH
	if (!CtrlRgnR.HasKey(h) or !CtrlH.HasKey(h))
		return false
	return (CtrlRgnR[h] > 0 and CtrlH[h] > 44)
}


ScrollBy(delta) {
	global SecScroll, SecMaxScroll, TargetSection, GuiHwnd
	off := SecScroll.HasKey(TargetSection) ? SecScroll[TargetSection] : 0
	nw := off + delta
	if (nw < 0)
		nw := 0
	if (nw > SecMaxScroll)
		nw := SecMaxScroll
	if (nw = off)
		return
	SecScroll[TargetSection] := nw
	if (GuiHwnd)
		{
		DllCall("SendMessage", "Ptr", GuiHwnd, "UInt", 0x000B, "Ptr", 0, "Ptr", 0)
		ApplyScroll()
		DllCall("SendMessage", "Ptr", GuiHwnd, "UInt", 0x000B, "Ptr", 1, "Ptr", 0)
		DllCall("RedrawWindow", "Ptr", GuiHwnd, "Ptr", 0, "Ptr", 0, "UInt", 0x0185)
		}
	else
		ApplyScroll()
}

;====================================================================================================;
;====================================================================================================;

MgCodeCue(txt) {
	global hMgCodeBox
	if (hMgCodeBox)
		DllCall("SendMessage", "Ptr", hMgCodeBox, "UInt", 0x1501, "Ptr", 1, "WStr", txt)
}

MgBlockOpen(name, cardY, h) {
	global MgBlocks, MgAllCtrls, CARDX, CARDW
	hc := AddPanel(CARDX, cardY, CARDW, h)
	MgBlocks[name] := {card: hc, y: cardY, h: h, ctrls: [], dxs: [], dys: []}
	MgAllCtrls.Push(hc)
}

MgAdd(name, h) {
	global MgBlocks, MgAllCtrls, CtrlW, CtrlH
	b := MgBlocks[name]
	if (!IsObject(b))
		return
	CtrlSnapPos(h, cx, cy, cw, ch)
	b.ctrls.Push(h)
	b.dxs.Push(cx)
	b.dys.Push(cy - b.y)
	if (!CtrlW.HasKey(h))
		CtrlW[h] := cw
	if (!CtrlH.HasKey(h))
		CtrlH[h] := ch
	MgAllCtrls.Push(h)
}
