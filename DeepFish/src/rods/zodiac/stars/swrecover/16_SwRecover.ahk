
SwRecover(i, z) {
	global SwSlotSt, SwOrder, SwRecZ
	if (!SwTplSumFn() or z = SwRecZ)
		return false
	SwRecZ := z
	n := 0
	fk := 0
	fs := 0
	fo := 0
	Loop 12
		{
		kk := A_Index
		if (SwSlotSt[kk] >= 2 or SwSlotWhite(kk))
			continue
		SwTplMask(kk, m, kn)
		if (!IsObject(m))
			continue
		sc := SwTplScore(m, kn, z)
		ot := -9
		zz := z + 1
		while (zz < 12)
			{
			s := SwTplScore(m, kn, zz)
			if (s > ot)
				ot := s
			zz++
			}
		if (sc >= 0.35 and sc >= ot + 0.10)
			{
			n++
			fk := kk
			fs := sc
			fo := ot
			}
		}
	if (n != 1)
		return false
	SwSlotSt[fk] := 2
	SwOrder.InsertAt(i, fk)
	SwLog("recover slot " . fk . " for " . SwZodiac(z) . " (" . Round(fs, 3) . " vs " . Round(fo, 3) . ")")
	return true
}

SwTplBest2(k, z, ByRef tdZ, ByRef tdS) {
	tdZ := -1
	tdS := -9
	SwTplMask(k, m, kn)
	if (!IsObject(m))
		return -9
	sc := -9
	Loop % 12 - z
		{
		zz := z + A_Index - 1
		s := SwTplScore(m, kn, zz)
		if (zz = z)
			sc := s
		if (s > tdS)
			{
			tdS := s
			tdZ := zz
			}
		}
	return sc
}

SwTplBest(k, z) {
	SwTplMask(k, m, kn)
	if (!IsObject(m))
		return -9
	return SwTplScore(m, kn, z)
}

SwTplMask(k, ByRef m, ByRef kn) {
	global pCaptureBits, CaptureW, CaptureH, SwS, SwSB, SwFrTop, SwBarL, SwBarW, SwFishX, FishBarLeft, SwGrad, SwGradOk, SwGradDef, SwDarkR, SwDarkG, SwDarkB
	m := ""
	kn := ""
	cx := Round(SwSlotX(k)) - Round(FishBarLeft)
	sz := 64 * SwSB
	x0 := cx - sz / 2
	y0 := SwFrTop + 11 * SwSB
	cell := sz / 16
	L := SwBarL - Round(FishBarLeft)
	w := SwBarW
	c := L + w / 2.0
	fx := (SwFishX >= 0) ? SwFishX - Round(FishBarLeft) : -9999
	pG := SwGradOk ? &SwGrad : &SwGradDef
	mm := []
	kk := []
	Loop 256
		{
		mm.Push(0)
		kk.Push(0)
		}
	total := 0
	Loop 16
		{
		j := A_Index - 1
		Loop 16
			{
			i := A_Index - 1
			hit := 0
			kc := 0
			for a, oy in [0.25, 0.75]
				{
				y := Round(y0 + cell * (j + oy))
				if (y < 0 or y >= CaptureH)
					continue
				p := pCaptureBits + y * CaptureW * 4
				for b, ox in [0.25, 0.75]
					{
					x := Round(x0 + cell * (i + ox))
					if (x < 0 or x >= CaptureW)
						continue
					u := (x - L) / (w - 1.0)
					if (Abs(x - c) <= 30 * SwSB or Abs(x - fx) <= 10 * SwSB)
						continue
					if ((u < 0.03 and x >= L - 8 * SwSB) or (u > 0.97 and x <= L + w - 1 + 8 * SwSB))
						continue
					if (u >= 0.03 and u <= 0.97)
						{
						bin := Floor(u * 64)
						if (bin > 63)
							bin := 63
						eb := NumGet(pG + 0, bin * 3, "UChar")
						eg := NumGet(pG + 0, bin * 3 + 1, "UChar")
						er := NumGet(pG + 0, bin * 3 + 2, "UChar")
						}
					else
						{
						er := SwDarkR
						eg := SwDarkG
						eb := SwDarkB
						}
					px := NumGet(p + x * 4, 0, "UInt")
					db := Abs((px & 0xFF) - eb)
					dg := Abs(((px >> 8) & 0xFF) - eg)
					dr := Abs(((px >> 16) & 0xFF) - er)
					d := (db > dg) ? ((db > dr) ? db : dr) : ((dg > dr) ? dg : dr)
					kc++
					if (d >= 40)
						hit++
					}
				}
			if (kc >= 2)
				{
				mm[j * 16 + i + 1] := hit / kc
				kk[j * 16 + i + 1] := 1
				total++
				}
			}
		}
	if (total < 96)
		return
	m := mm
	kn := kk
}
