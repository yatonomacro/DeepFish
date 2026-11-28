
CastboundXActive() {
	global CastboundBarColors, CastboundBarTol, CastboundFishColors, CastboundFishTol, CastboundTrackColors, CastboundTrackTol
	static key := "", act := false
	k := CastboundBarColors . "|" . CastboundBarTol . "|" . CastboundFishColors . "|" . CastboundFishTol . "|" . CastboundTrackColors . "|" . CastboundTrackTol
	if (k == key)
		return act
	key := k
	act := false
	for li, lst in [[ColorListParse(CastboundBarColors), RodTol(CastboundBarTol), 1], [ColorListParse(CastboundSwordX()), RodTol(CastboundFishTol), 2], [ColorListParse(CastboundTrackColors), RodTol(CastboundTrackTol), 3]]
		{
		o := lst[1]
		t := lst[2]
		i := 1
		while (i <= o.n and i <= 9)
			{
			r0 := (o.r[i] - t < 0) ? 0 : o.r[i] - t
			g0 := (o.g[i] - t < 0) ? 0 : o.g[i] - t
			b0 := (o.b[i] - t < 0) ? 0 : o.b[i] - t
			r1 := (o.r[i] + t > 255) ? 255 : o.r[i] + t
			g1 := (o.g[i] + t > 255) ? 255 : o.g[i] + t
			b1 := (o.b[i] + t > 255) ? 255 : o.b[i] + t
			if (lst[3] = 1)
				red := (r0 + g0 + b0 >= 110)
			else if (lst[3] = 2)
				red := (g1 < 90 and b0 > 130 and b0 - g1 > 80 and r1 < 160)
			else
				red := (b0 - g1 > 20 and r0 - g1 > 5 and r0 + g0 + b0 >= 180 and r1 + g1 + b1 <= 340)
			if (!red)
				{
				act := true
				return act
				}
			i++
			}
		}
	return act
}

CastboundSwordX() {
	global CastboundFishColors
	static inp := "", outp := ""
	if (CastboundFishColors == inp)
		return outp
	inp := CastboundFishColors
	outp := ""
	Loop, Parse, inp, `,;| , %A_Space%%A_Tab%
		{
		v := ColNorm(A_LoopField)
		if (v < 0 or v = 0x5522A3)
			continue
		outp .= (outp = "" ? "" : ", ") . Format("0x{:06X}", v)
		}
	return outp
}
