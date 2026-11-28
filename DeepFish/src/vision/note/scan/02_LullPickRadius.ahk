
LullPickRadius() {
	global CaptureW, LullCalLt, LullCalDk, LullCalLs, LullR, LullBg, LullLightLum
	bestSc := -1
	bestI := -1
	i := 0
	while (i < 14)
		{
		nl := 0
		nd := 0
		nt := 0
		d := 180
		while (d <= 360)
			{
			ky := (i * 1000) + d
			lt := (LullCalLt[ky] = "") ? 0 : LullCalLt[ky]
			dk := (LullCalDk[ky] = "") ? 0 : LullCalDk[ky]
			if (lt > 0 or dk > 0)
				{
				nt := nt + 1
				if (lt > dk)
					nl := nl + 1
				else if (dk > lt)
					nd := nd + 1
				}
			d := d + 2
			}
		if (nt >= 30 and nd > bestSc)
			{
			bestSc := nd
			bestI := i
			}
		i := i + 1
		}
	if (bestI >= 0)
		{
		nl2 := 0
		d := 180
		while (d <= 360)
			{
			ky := (bestI * 1000) + d
			if (LullCalLt[ky] != "" and LullCalLt[ky] > 0)
				nl2 := nl2 + 1
			d := d + 2
			}
		if (nl2 < 2)
			bestI := -1
		}
	if (bestI < 0)
		{
		LullR := Round(CaptureW * LullRadiusPct / 100)
		return 0
		}
	LullR := Round(CaptureW * (7 + (bestI * 1.2)) / 100)
	LullBg := []
	d := 180
	while (d <= 360)
		{
		ky := (bestI * 1000) + d
		lt := (LullCalLt[ky] = "") ? 0 : LullCalLt[ky]
		dk := (LullCalDk[ky] = "") ? 0 : LullCalDk[ky]
		if (lt > dk and lt > 0)
			LullBg[d] := LullCalLs[ky] / lt
		else
			LullBg[d] := 0
		d := d + 2
		}
	return LullR
}

LullFindSectors() {
	global LullBg, LullSecN, LullSecA, LullSecB, LullLightLum, LullMinDeg
	ll := LullLightLum
	if (ll < 30)
		ll := 30
	if (ll > 220)
		ll := 220
	md := LullMinDeg
	if (md < 2)
		md := 2
	if (md > 60)
		md := 60
	LullSecN := 0
	LullSecA := []
	LullSecB := []
	runS := -1
	d := 180
	while (d <= 362)
		{
		lit := false
		if (d <= 360 and LullBg[d] != "")
			lit := (LullBg[d] >= ll)
		if (lit)
			{
			if (runS < 0)
				runS := d
			}
		else if (runS >= 0)
			{
			if (((d - 2) - runS) >= (md - 2))
				{
				LullSecN := LullSecN + 1
				LullSecA[LullSecN] := runS
				LullSecB[LullSecN] := d - 2
				}
			runS := -1
			}
		d := d + 2
		}
	return LullSecN
}
