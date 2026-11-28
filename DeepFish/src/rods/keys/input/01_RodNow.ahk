
RodNow() {
	global QpcFreq
	DllCall("QueryPerformanceCounter", "Int64*", q)
	return q / QpcFreq
}

RodKeyPress(key) {
	global RodKeyHeld, RodKeyUpT
	if (RodKeyHeld != "")
		RodKeyEnd()
	SendInput, % "{" . key . " down}"
	RodKeyHeld := key
	RodKeyUpT := RodNow() + 0.05
}

RodKeyTick() {
	global RodKeyHeld, RodKeyUpT
	if (RodKeyHeld = "")
		return
	if (RodNow() < RodKeyUpT)
		return
	RodKeyEnd()
}

RodKeyEnd() {
	global RodKeyHeld
	if (RodKeyHeld = "")
		return
	k := RodKeyHeld
	RodKeyHeld := ""
	SendInput, % "{" . k . " up}"
}

RodKeyLead(ms, gap, fd) {
	if ms is not number
		ms := 0
	ms := ms < -500 ? -500 : (ms > 500 ? 500 : ms)
	return 0.012 + 0.5 * gap + 0.5 * fd + ms / 1000.0
}

RodFrame(ts, gap) {
	n := ts.Length()
	if (n < 3)
		return gap
	s := []
	i := n > 12 ? n - 11 : 2
	while (i <= n)
		{
		v := ts[i] - ts[i - 1]
		j := s.Length()
		while (j >= 1 and s[j] > v)
			j--
		s.InsertAt(j + 1, v)
		i++
		}
	f := s[(s.Length() + 1) // 2]
	return f < gap ? gap : (f > 0.12 ? 0.12 : f)
}

RodGapAdd(gaps, d) {
	if (d > 0.002 and d < 0.25)
		{
		gaps.Push(d)
		if (gaps.Length() > 9)
			gaps.RemoveAt(1)
		}
	n := gaps.Length()
	if (!n)
		return 1 / 60
	s := []
	for i, v in gaps
		{
		j := s.Length()
		while (j >= 1 and s[j] > v)
			j--
		s.InsertAt(j + 1, v)
		}
	g := s[(n + 1) // 2]
	return g < 0.004 ? 0.004 : (g > 0.12 ? 0.12 : g)
}

RodWrap(d) {
	d := Mod(d + 180.0, 360.0)
	if (d < 0)
		d += 360.0
	return d - 180.0
}
