
RbStep(t) {
	global RbReady, RbGaps, RbGap, RbLastT, RbOn, RbSeenT, RbFindN, RbDone, RbAppT, RbReadT, RbArcOk, RbW, RbS0, RbTs, RbUs, RbLastA
	global RbLcx, RbLcy, RbLR, RbOx, RbOy, RbGeoX, RbGeoY, RbGeoR, RbMcx, RbMcy, RbR0
	if (!RbReady)
		return
	if (RbLastT != "")
		RbGap := RodGapAdd(RbGaps, t - RbLastT)
	RbLastT := t
	pres := RbIsDisk()
	if (!pres and !RbOn)
		{
		RbFindN++
		if (Mod(RbFindN, RbLcx = "" ? 2 : 8) = 0 and RbSearch())
			{
			pres := true
			RbLcx := RbGeoX + RbOx, RbLcy := RbGeoY + RbOy, RbLR := RbGeoR
			}
		}
	if (pres)
		{
		if (!RbOn and (RbSeenT = "" or t - RbSeenT >= 0.6 or !RbDone))
			{
			if (RbLcx = "")
				{
				cx := RbGeoX, cy := RbGeoY, R := RbGeoR
				if (RbRing(cx, cy, R) and R >= 0.6 * RbR0 and R <= 1.6 * RbR0 and RbIsDiskAt(cx, cy, R))
					RbSetGeo(cx, cy, R)
				RbLcx := RbGeoX + RbOx, RbLcy := RbGeoY + RbOy, RbLR := RbGeoR
				}
			RbDiskClear()
			RbOn := true
			RbAppT := t
			RbCursorCheck()
			}
		RbSeenT := t
		}
	if (!RbOn)
		return
	if (t - RbSeenT > 0.25)
		{
		RbOn := false
		return
		}
	if (RbDone = 1)
		{
		RbLearn(t, pres)
		return
		}
	if (RbDone or t - RbAppT > 4.0)
		return
	pred := ""
	if (RbW != "")
		pred := Mod(RbW * (t - RbS0), 360.0)
	else if (RbLastA != "")
		pred := RbLastA
	a := RbNeedle(pred)
	if (!RbArcOk)
		RbArcRead(a)
	if (a >= 0)
		{
		RbReadT := t
		RbLastA := a
		if (!RbTaken(t, a))
			RbObserve(t, a)
		}
	RbFire(t)
}

RbTaken(t, a) {
	global RbPrevA, RbPrevAT, RbStillT, RbDone, RbFd
	pa := RbPrevA, pt := RbPrevAT
	RbPrevA := a, RbPrevAT := t
	if (pa = "" or Abs(RodWrap(a - pa)) > 1.5)
		{
		RbStillT := ""
		return false
		}
	if (RbStillT = "")
		RbStillT := pt
	if (t - RbStillT >= (2.5 * RbFd > 0.15 ? 2.5 * RbFd : 0.15))
		{
		RbDone := 2
		return true
		}
	return false
}

RbObserve(t, a) {
	global RbTs, RbUs, RbW, RbFd, RbGap
	n := RbTs.Length()
	if (n)
		{
		t1 := RbTs[n], u1 := RbUs[n]
		if (Abs(RodWrap(a - u1)) < 0.3)
			return
		if (RbW != "" and n >= 5)
			{
			pr := u1 + RbW * (t - t1)
			u := a + 360.0 * Round((pr - a) / 360.0)
			if (Abs(u - pr) > (360 * RbFd > 25 ? 360 * RbFd : 25))
				return
			}
		else
			{
			d := Mod(a - u1, 360.0)
			d := d < 0 ? d + 360.0 : d
			u := u1 + d
			if (d > 1500 * (t - t1) + 15)
				return
			}
		}
	else
		u := a
	RbTs.Push(t)
	RbUs.Push(u)
	if (RbTs.Length() > 20)
		RbTs.RemoveAt(1), RbUs.RemoveAt(1)
	RbFd := RodFrame(RbTs, RbGap)
	RbFit()
}

RbFit() {
	global RbTs, RbUs, RbW, RbS0, RbFd
	n := RbTs.Length()
	if (n < 5 or RbTs[n] - RbTs[1] < 0.08)
		return
	t0 := RbTs[1]
	st := 0, su := 0, stt := 0, stu := 0
	Loop, %n%
		{
		a := RbTs[A_Index] - t0, b := RbUs[A_Index]
		st += a, su += b, stt += a * a, stu += a * b
		}
	den := n * stt - st * st
	if (den <= 0)
		return
	k := (n * stu - st * su) / den
	c := (su - k * st) / n
	worst := 0, wi := 0
	Loop, %n%
		{
		e := Abs(RbUs[A_Index] - (c + k * (RbTs[A_Index] - t0)))
		if (e > worst)
			worst := e, wi := A_Index
		}
	if (worst > 6 and worst > 216 * RbFd)
		{
		RbTs.RemoveAt(wi), RbUs.RemoveAt(wi)
		return
		}
	nom := k > 254.6 ? 360.0 : 180.0
	tol := 0.15 + 1.5 * RbFd / (RbTs[n] - RbTs[1])
	tol := tol > 0.3 ? 0.3 : tol
	if (Abs(k - nom) <= tol * nom)
		k := nom
	if (k < 60 or k > 1500)
		return
	ss := 0
	Loop, %n%
		ss += RbTs[A_Index] - RbUs[A_Index] / k
	RbW := k
	RbS0 := ss / n
}

RbFire(t) {
	global RbDone, RbW, RbS0, RbTgt, RbArcOk, RbLap, RbAppT, RbGap, RbFd, RecordKeyMs, RbPlanT, RbReadT, RbPressT
	global RbLearnOn, RbLearnA, RbLearnT0, RbPressS0, RbPressW
	if (RbDone or RbW = "" or !RbArcOk)
		return
	now := RodNow()
	lead := RbLeadNow()
	base := RbS0 + RbTgt / RbW
	per := 360.0 / RbW
	if (RbLap = "" or base + RbLap * per - lead < now - (3.0 / RbW > 0.006 ? 3.0 / RbW : 0.006))
		{
		e := (now > RbAppT + 0.2 ? now : RbAppT + 0.2) + lead
		RbLap := Ceil((e - base) / per)
		}
	T := base + RbLap * per - lead
	RbPlanT := T
	if (T - now > RbGap)
		return
	if (RbReadT = "" or now - RbReadT > (RbGap * 2.5 > 0.05 ? RbGap * 2.5 : 0.05))
		return
	if (T > now)
		PreciseSleep((T - now) * 1000.0)
	RodKeyPress("f")
	RbPressT := RodNow()
	RbDone := 1
	RbPressS0 := RbS0
	RbPressW := RbW
	RbLearnOn := true
	RbLearnA := ""
	RbLearnT0 := ""
}
