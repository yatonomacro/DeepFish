
GreenCornerPresent() {
	global hUiGrnDC, pUiGrnBits, hCaptureScreenDC, UiGrnW, UiGrnH, RobloxHwnd
	if (!hUiGrnDC or !pUiGrnBits)
		return false
	RobloxClientRect(RobloxHwnd, cwx, cwy, cww, cwh)
	DllCall("BitBlt", "Ptr", hUiGrnDC, "Int", 0, "Int", 0, "Int", UiGrnW, "Int", UiGrnH
		, "Ptr", hCaptureScreenDC, "Int", cwx, "Int", cwy + Round(cwh * 0.90), "UInt", 0x00CC0020)
	cnt := 0
	y := 0
	while (y < UiGrnH)
		{
		off := y * UiGrnW * 4
		x := 0
		while (x < UiGrnW)
			{
			px := NumGet(pUiGrnBits + 0, off + (x * 4), "UInt")
			if (((px >> 8) & 0xFF) >= 240)
				{
				pr := (px >> 16) & 0xFF
				pb := px & 0xFF
				if (pr >= 140 and pr <= 170 and pb >= 140 and pb <= 170)
					{
					cnt := cnt + 1
					if (cnt >= 3)
						return true
					}
				}
			x := x + 3
			}
		y := y + 3
		}
	return false
}

ClampPct(v, lo, hi) {
	if (v = "" or v < lo)
		return lo
	if (v > hi)
		return hi
	return v
}

PreciseSleep(ms) {
	global QpcFreq
	if (ms <= 0)
		return
	DllCall("QueryPerformanceCounter", "Int64*", tNow)
	tEnd := tNow + Round(ms * QpcFreq / 1000)
	Loop
		{
		DllCall("QueryPerformanceCounter", "Int64*", tNow)
		if (tNow >= tEnd)
			return
		Sleep, -1
		}
}

SleepTrack(ms, dir := "", useArrow := false) {
	global MacroRunning, FishX, FishBarTooltipHeight, QpcFreq, RunLeft, RunWidth, HeldFraction
	HeldFraction := 1.0
	if (ms <= 15)
		{
		Sleep, % (ms < 0 ? 0 : ms)
		return
		}

	DllCall("QueryPerformanceCounter", "Int64*", tStart)
	Loop
		{
		if (!MacroRunning)
			return
		DllCall("QueryPerformanceCounter", "Int64*", tNow)
		elapsed := (tNow - tStart) * 1000.0 / QpcFreq
		remain := ms - elapsed
		if (remain <= 0)
			return
		if (remain <= 20)
			{

			Sleep, % Round(remain)
			return
			}
		CaptureStrip()
		if (UiHandsOff(true))
			return
		nx := GetFishPos()
		if (nx >= 0)
			{
			FishX := nx
			MoveHudFish(nx)
			}

		if (dir != "")
			{
			if (useArrow)
				bx := FindArrowX()
			else
				bx := (BarPresent() and RunWidth > 0) ? RunLeft + (RunWidth/2) : -1
			if (bx >= 0)
				{
				if (useArrow)
					MoveHudBarC(bx)
				else
					MoveHudBarSpan(RunLeft, RunWidth)
				if ((dir == "Left" and bx <= FishX) or (dir == "Right" and bx >= FishX))
					{
					HeldFraction := elapsed/ms
					return
					}
				}
			}
		}
}
