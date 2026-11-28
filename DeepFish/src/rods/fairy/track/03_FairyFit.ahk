
FairyFit() {
	global FairyTs, FairyXs, FairyV, FairyTArr, FairyBx, FairyS, FairyFd
	n := FairyTs.Length()
	if (n < 3 or FairyTs[n] - FairyTs[1] < 0.06)
		{
		FairyV := "", FairyTArr := ""
		return
		}
	t0 := FairyTs[1]
	st := 0, sx := 0, stt := 0, stx := 0
	Loop, %n%
		{
		a := FairyTs[A_Index] - t0, b := FairyXs[A_Index]
		st += a, sx += b, stt += a * a, stx += a * b
		}
	den := n * stt - st * st
	if (den <= 0)
		return
	k := (n * stx - st * sx) / den
	c := (sx - k * st) / n
	worst := 0, wi := 0
	Loop, %n%
		{
		e := Abs(FairyXs[A_Index] - (c + k * (FairyTs[A_Index] - t0)))
		if (e > worst)
			worst := e, wi := A_Index
		}
	if (worst > 7 * FairyS and worst > 0.6 * 443 * FairyS * FairyFd)
		{
		FairyTs.RemoveAt(wi), FairyXs.RemoveAt(wi)
		FairyV := "", FairyTArr := ""
		return
		}
	sp := Abs(k)
	FairyV := "", FairyTArr := ""
	if (k * (FairyBx - FairyXs[n]) <= 0)
		return
	nom := (sp > 313 * FairyS ? 443.0 : 221.5) * FairyS
	tol := 0.15 + 1.5 * FairyFd / (FairyTs[n] - FairyTs[1])
	tol := tol > 0.3 ? 0.3 : tol
	if (Abs(sp - nom) > tol * nom)
		return
	k := k > 0 ? nom : -nom
	sa := 0
	Loop, %n%
		sa += FairyTs[A_Index] - (FairyXs[A_Index] - FairyBx) / k
	FairyV := k
	FairyTArr := sa / n
}

FairyFire(t) {
	global FairyDone, FairyV, FairyTArr, FairyTs, FairyT0, FairyObsT, FairyGap, FairyFd, FairyKeyMs, FairyPlanT, FairyPressT
	if (FairyDone or FairyV = "" or FairyTs.Length() < 4 or t - FairyT0 < 0.08)
		return
	T := FairyTArr - RodKeyLead(FairyKeyMs, FairyGap, FairyFd)
	FairyPlanT := T
	now := RodNow()
	if (now > T + 0.03)
		{
		FairyDone := 3
		return
		}
	if (T - now > FairyGap)
		return
	if (FairyObsT = "" or now - FairyObsT > (FairyGap * 2.5 > 0.05 ? FairyGap * 2.5 : 0.05))
		return
	if (T > now)
		PreciseSleep((T - now) * 1000.0)
	RodKeyPress("Space")
	FairyPressT := RodNow()
	FairyDone := 1
}
