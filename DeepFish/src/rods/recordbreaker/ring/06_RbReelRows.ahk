
RbReelRows(ByRef ya, ByRef yb, ByRef yc) {
	global WindowWidth, WindowHeight, FishBarTop, CaptureH
	tb := 0.88251 * WindowHeight - 15.39 - Round(FishBarTop)
	tt := tb - (0.01548 * WindowWidth + 0.24) + 1
	ya := Round(tt + 0.5 * (tb - tt)), yb := Round(tt + 0.3 * (tb - tt)), yc := Round(tt + 0.65 * (tb - tt))
	ya := ya < 0 ? 0 : (ya > CaptureH - 1 ? CaptureH - 1 : ya)
	yb := yb < 0 ? 0 : (yb > CaptureH - 1 ? CaptureH - 1 : yb)
	yc := yc < 0 ? 0 : (yc > CaptureH - 1 ? CaptureH - 1 : yc)
}

RbScanAt(o, tol, bx, ya, yb, yc, cx, gm, cw, minW, ByRef l, ByRef r, ByRef cl, ByRef cr) {
	la := [], lc := [], ra := [], rc := []
	for i, yy in [ya, yb, yc]
		{
		l2 := RbEdge(o, tol, bx, yy, cx, -1, gm, cw, c1)
		r2 := RbEdge(o, tol, bx, yy, cx, 1, gm, cw, c2)
		if (l2 >= 0)
			{
			if (c1)
				lc.Push(l2)
			else
				la.Push(l2)
			}
		if (r2 >= 0)
			{
			if (c2)
				rc.Push(r2)
			else
				ra.Push(r2)
			}
		}
	if (lc.Length() + la.Length() < 2 or rc.Length() + ra.Length() < 2)
		return false
	cl := (lc.Length() > 0)
	cr := (rc.Length() > 0)
	l := RbMed(cl ? lc : la)
	r := RbMed(cr ? rc : ra)
	return (r - l + 1 >= minW)
}

RbReelScan() {
	global RbReelScanned, RbReelOk, RbBarL, RbBarW, RbBarC, RbBarWs, RbBarWR
	global CaptureW, CaptureH, FishBarLeft, BarLeftColor, BarRightColor, BarColorTolerance
	static bKey := "", bBox := "", bList := ""
	if (RbReelScanned)
		return RbReelOk
	RbReelScanned := true
	RbReelOk := false
	RbReelRows(ya, yb, yc)
	if (CaptureW < 40 or CaptureH < 4)
		{
		RbFishScan(ya, yb, yc)
		return false
		}
	s := (BarRightColor = "" or BarRightColor = BarLeftColor) ? BarLeftColor : BarLeftColor . "," . BarRightColor
	tol := BarColorTolerance
	if tol is not number
		tol := 0
	if (bKey != s . "|" . tol)
		{
		bKey := s . "|" . tol
		bList := ColorListParse(s)
		bBox := RbBox(bList, tol)
		}
	gm := Round(CaptureW * 0.02)
	gm := gm < 10 ? 10 : gm
	cw := Round(CaptureW * 0.004)
	cw := cw < 3 ? 3 : cw
	minW := CaptureW * 0.12
	ok := false
	if (RbBarC != "")
		ok := RbScanAt(bList, tol, bBox, ya, yb, yc, Round(RbBarC - FishBarLeft), gm, cw, minW, l, r, cl, cr)
	if (!ok and RbLongest(bList, tol, bBox, ya, gm, l0, r0) and r0 - l0 + 1 >= minW)
		ok := RbScanAt(bList, tol, bBox, ya, yb, yc, (l0 + r0) // 2, gm, cw, minW, l, r, cl, cr)
	if (!ok and RbLongest(bList, tol, bBox, yc, gm, l0, r0) and r0 - l0 + 1 >= minW)
		ok := RbScanAt(bList, tol, bBox, ya, yb, yc, (l0 + r0) // 2, gm, cw, minW, l, r, cl, cr)
	w := ok ? r - l + 1 : 0
	if (ok and (w > CaptureW * 0.92 or !(cl or cr or (RbBarWR > 0 and Abs(w - RbBarWR) <= 0.06 * RbBarWR))))
		ok := false
	if (!ok)
		{
		RbBarC := ""
		RbFishScan(ya, yb, yc)
		return false
		}
	if (cl and cr and l > 1 and r < CaptureW - 2)
		{
		if (!IsObject(RbBarWs))
			RbBarWs := []
		RbBarWs.Push(w)
		if (RbBarWs.Length() > 9)
			RbBarWs.RemoveAt(1)
		if (RbBarWs.Length() >= 3)
			RbBarWR := RbMed(RbBarWs)
		}
	if (RbBarWR > 0 and w < 0.94 * RbBarWR)
		{
		if (cl and !cr)
			r := l + Round(RbBarWR) - 1, r := r > CaptureW - 1 ? CaptureW - 1 : r
		else if (cr and !cl)
			l := r - Round(RbBarWR) + 1, l := l < 0 ? 0 : l
		}
	RbBarL := FishBarLeft + l
	RbBarW := r - l + 1
	RbBarC := FishBarLeft + (l + r) / 2.0
	RbReelOk := true
	RbFishScan(ya, yb, yc)
	return true
}

RbMed(a) {
	s := []
	for i, v in a
		{
		j := s.Length()
		while (j >= 1 and s[j] > v)
			j--
		s.InsertAt(j + 1, v)
		}
	n := s.Length()
	return (n & 1) ? s[(n + 1) // 2] : (s[n // 2] + s[n // 2 + 1]) / 2.0
}

RbMid(a) {
	n := a.Length()
	if (n = 2)
		return (a[1] + a[2]) / 2.0
	x := a[1], y := a[2], z := a[3]
	return x > y ? (y > z ? y : (x > z ? z : x)) : (x > z ? x : (y > z ? z : y))
}

RbFishScan(ya, yb, yc) {
	global CaptureW, FishBarLeft, FishColor, FishBarColorTolerance, RbFishX, RbFishT, RbFishC
	static fKey := "", fBox := "", fList := ""
	now := RodNow()
	s := FishColor
	tol := FishBarColorTolerance
	if tol is not number
		tol := 0
	if (fKey != s . "|" . tol)
		{
		fKey := s . "|" . tol
		fList := ColorListParse(s)
		fBox := RbBox(fList, tol)
		}
	x0 := 0, x1 := CaptureW - 1
	if (RbFishC != "" and RbFishC >= 0)
		{
		w := Round(CaptureW * 0.07)
		x0 := Round(RbFishC - FishBarLeft) - w, x1 := Round(RbFishC - FishBarLeft) + w
		x0 := x0 < 0 ? 0 : x0
		x1 := x1 > CaptureW - 1 ? CaptureW - 1 : x1
		}
	found := RbFishRow(fList, tol, fBox, ya, yb, x0, x1)
	if (found < 0)
		found := RbFishRow(fList, tol, fBox, yc, yb, x0, x1)
	if (found < 0 and (x0 > 0 or x1 < CaptureW - 1))
		found := RbFishRow(fList, tol, fBox, ya, yb, 0, CaptureW - 1)
	if (found >= 0)
		{
		RbFishC := FishBarLeft + found
		RbFishX := RbFishC
		RbFishT := now
		return
		}
	if (RbFishT != "" and now - RbFishT <= 0.25 and RbFishC != "")
		RbFishX := RbFishC
	else
		{
		RbFishX := -1
		RbFishC := ""
		}
}
