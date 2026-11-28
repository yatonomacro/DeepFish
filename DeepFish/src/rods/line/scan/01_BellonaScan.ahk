
;====================================================================================================;

BellonaScan() {
	global pCaptureBits, CaptureW, CaptureH
	global BelA, BelB, BelF, BelOK, BelSeen
	BelSeen := false
	BelA := [0, 0]
	BelB := [0, 0]
	BelF := [-1, -1]
	BelOK := [false, false]
	step := 4
	ncol := CaptureW // step
	col := []
	i := 0
	while (i < ncol)
		{
		x := i * step
		s := 0
		c := 0
		y := 5
		while (y < CaptureH - 5)
			{
			v := NumGet(pCaptureBits + 0, (y*CaptureW + x)*4, "UInt")
			s += ((v & 0xFF) + ((v >> 8) & 0xFF) + ((v >> 16) & 0xFF)) // 3
			c++
			y += 4
			}
		col[i] := (c > 0) ? (s // c) : 0
		i++
		}
	pref := []
	pref[0] := 0
	i := 0
	while (i < ncol)
		{
		pref[i+1] := pref[i] + col[i]
		i++
		}
	halfc := ncol // 2
	gapmax := Round(ncol * 0.035)
	if (gapmax < 4)
		gapmax := 4
		minw := Round(halfc * 0.15)
		maxw := Round(halfc * 0.85)
	sd := 1
	while (sd <= 2)
		{
		lo := (sd = 1) ? 0 : halfc
		hi := (sd = 1) ? halfc : ncol
		hist := []
		bi := 0
		while (bi < 64)
			{
			hist[bi] := 0
			bi++
			}
		k := 0
		i := lo
		while (i < hi)
			{
			bi := col[i] // 4
			if (bi > 63)
				bi := 63
			if (bi < 0)
				bi := 0
			hist[bi] := hist[bi] + 1
			k++
			i++
			}
		need := Round(k * 0.20)
		acc := 0
		bg := 0
		bi := 0
		while (bi < 64)
			{
			acc += hist[bi]
			if (acc >= need)
				{
				bg := bi * 4
				break
				}
			bi++
			}
		need := Round(k * 0.98)
		acc := 0
		pk := 255
		bi := 0
		while (bi < 64)
			{
			acc += hist[bi]
			if (acc >= need)
				{
				pk := bi * 4
				break
				}
			bi++
			}
		thr := bg + ((pk - bg) * 0.40)
		if (thr < bg + 25)
			thr := bg + 25

		bestLen := 0
		bestS := -1
		bestE := -1
		rs := -1
		re := -1
		gap := 0
		i := lo
		while (i < hi)
			{
			if (col[i] >= thr)
				{
				if (rs < 0)
					rs := i
				re := i
				gap := 0
				}
			else if (rs >= 0)
				{
				gap++
				if (gap > gapmax)
					{
					if (re - rs > bestLen)
						bestLen := re - rs, bestS := rs, bestE := re
					rs := -1
					gap := 0
					}
				}
			i++
			}
		if (rs >= 0 and re - rs > bestLen)
			bestLen := re - rs, bestS := rs, bestE := re

		barw := bestLen + 1
		bestIn := (bestS >= 0) ? ((pref[bestE+1] - pref[bestS]) / barw) : 0
		bestSc := bestIn - bg
		if (bestS >= 0 and barw >= minw and barw <= maxw and bestSc >= 28)
			BelSeen := true
		if (bestS >= 0 and barw >= minw and barw <= maxw and bestSc >= 120)
			{
			BelA[sd] := bestS * step
			BelB[sd] := bestE * step
			BelOK[sd] := true
			fhi := bestIn * 0.62
			flo := (pk - bg) * 0.15
			if (flo < 20)
				flo := 20
			flo := bg + flo
			wcap := Round(halfc * 0.10)
			if (wcap < 2)
				wcap := 2
			s0 := bestS - 3
			if (s0 < lo)
				s0 := lo
			s1 := bestE + 3
			if (s1 > hi - 1)
				s1 := hi - 1
			fbest := 99999
			fs := -1
			fe := -1
			cs := -1
			i := s0
			while (i <= s1 + 1)
				{
				isf := (i <= s1 and col[i] >= flo and col[i] < fhi)
				if (isf)
					{
					if (cs < 0)
						cs := i
					}
				else if (cs >= 0)
					{
					ce := i - 1
					if (ce - cs <= wcap and cs > lo and ce < hi - 1 and col[cs-1] >= fhi and col[ce+1] >= fhi)
						{
						cm := (pref[ce+1] - pref[cs]) / (ce - cs + 1)
						if (cm < fbest)
							fbest := cm, fs := cs, fe := ce
						}
					cs := -1
					}
				i++
				}
			if (fs >= 0)
				BelF[sd] := ((fs + fe) * step) // 2
			}
		sd++
		}
	return (BelOK[1] or BelOK[2]) ? 2 : (BelSeen ? 1 : 0)
}
