
TotemSlotRead(x0, x1, y0, y1, ih, gap, D) {
	global pTotemBits, TotemW, TotemH
	bw := x1 - x0 + 1
	bh := y1 - y0 + 1
	m := Round(bw * 0.12)
	if (m < 2)
		m := 2
	if (bw < 3 * m or bh < 3 * m)
		return {st: "junk", n: 0}
	Lb := []
	Lg := []
	Lr := []
	Rb := []
	Rg := []
	Rr := []
	Tb := []
	Tg := []
	Tr := []
	Bb := []
	Bg := []
	Br := []
	vb := []
	vg := []
	vr := []
	y := 0
	while (y < bh)
		{
		roff := ((y0 + y) * TotemW + x0) * 4
		i := 1
		while (i <= m)
			{
			pv := NumGet(pTotemBits + 0, roff + ((i - 1) * 4), "UInt")
			vb[i] := pv & 0xFF
			vg[i] := (pv >> 8) & 0xFF
			vr[i] := (pv >> 16) & 0xFF
			i++
			}
		Lb[y] := TotemMedSmall(vb, m)
		Lg[y] := TotemMedSmall(vg, m)
		Lr[y] := TotemMedSmall(vr, m)
		i := 1
		while (i <= m)
			{
			pv := NumGet(pTotemBits + 0, roff + ((bw - m + i - 1) * 4), "UInt")
			vb[i] := pv & 0xFF
			vg[i] := (pv >> 8) & 0xFF
			vr[i] := (pv >> 16) & 0xFF
			i++
			}
		Rb[y] := TotemMedSmall(vb, m)
		Rg[y] := TotemMedSmall(vg, m)
		Rr[y] := TotemMedSmall(vr, m)
		y++
		}
	x := 0
	while (x < bw)
		{
		i := 1
		while (i <= m)
			{
			pv := NumGet(pTotemBits + 0, ((y0 + i - 1) * TotemW + x0 + x) * 4, "UInt")
			vb[i] := pv & 0xFF
			vg[i] := (pv >> 8) & 0xFF
			vr[i] := (pv >> 16) & 0xFF
			i++
			}
		Tb[x] := TotemMedSmall(vb, m)
		Tg[x] := TotemMedSmall(vg, m)
		Tr[x] := TotemMedSmall(vr, m)
		i := 1
		while (i <= m)
			{
			pv := NumGet(pTotemBits + 0, ((y0 + bh - m + i - 1) * TotemW + x0 + x) * 4, "UInt")
			vb[i] := pv & 0xFF
			vg[i] := (pv >> 8) & 0xFF
			vr[i] := (pv >> 16) & 0xFF
			i++
			}
		Bb[x] := TotemMedSmall(vb, m)
		Bg[x] := TotemMedSmall(vg, m)
		Br[x] := TotemMedSmall(vr, m)
		x++
		}
	VarSetCapacity(dd, bw * bh * 2, 0)
	cnt := []
	x := 0
	while (x < bw)
		{
		cnt[x] := 0
		x++
		}
	n := 0
	y := 0
	while (y < bh)
		{
		roff := ((y0 + y) * TotemW + x0) * 4
		x := 0
		while (x < bw)
			{
			pv := NumGet(pTotemBits + 0, roff + (x * 4), "UInt")
			qb := pv & 0xFF
			qg := (pv >> 8) & 0xFF
			qr := (pv >> 16) & 0xFF
			hb := Lb[y] + Floor((Rb[y] - Lb[y]) * x / (bw - 1))
			hg := Lg[y] + Floor((Rg[y] - Lg[y]) * x / (bw - 1))
			hr := Lr[y] + Floor((Rr[y] - Lr[y]) * x / (bw - 1))
			ub := Tb[x] + Floor((Bb[x] - Tb[x]) * y / (bh - 1))
			ug := Tg[x] + Floor((Bg[x] - Tg[x]) * y / (bh - 1))
			ur := Tr[x] + Floor((Br[x] - Tr[x]) * y / (bh - 1))
			bgb := (hb + ub) // 2
			bgg := (hg + ug) // 2
			bgr := (hr + ur) // 2
			dv := ((qb > bgb) ? qb - bgb : bgb - qb) + ((qg > bgg) ? qg - bgg : bgg - qg) + ((qr > bgr) ? qr - bgr : bgr - qr)
			NumPut(dv, dd, (y * bw + x) * 2, "UShort")
			if (dv >= D and x >= m and x < bw - m and y >= m and y < bh - m)
				{
				n++
				cnt[x] := cnt[x] + 1
				}
			x++
			}
		y++
		}
	area := (bh - 2 * m) * (bw - 2 * m)
	if (n * 100 < 5 * area)
		return {st: "empty", n: n}
	rs := []
	re := []
	nr := 0
	st := -1
	x := 0
	while (x < bw)
		{
		if (cnt[x] >= 2)
			{
			if (st < 0)
				st := x
			}
		else if (st >= 0)
			{
			nr++
			rs[nr] := st
			re[nr] := x - 1
			st := -1
			}
		x++
		}
	if (st >= 0)
		{
		nr++
		rs[nr] := st
		re[nr] := bw - 1
		}
	if (nr < 1)
		return {st: "empty", n: n}
	ms := []
	me := []
	nm := 0
	ri := 1
	while (ri <= nr)
		{
		if (nm > 0 and (rs[ri] - me[nm] - 1) <= gap)
			me[nm] := re[ri]
		else
			{
			nm++
			ms[nm] := rs[ri]
			me[nm] := re[ri]
			}
		ri++
		}
	bestN := -1
	a := 0
	b := 0
	mi := 1
	while (mi <= nm)
		{
		cs := 0
		x := ms[mi]
		while (x <= me[mi])
			{
			cs := cs + cnt[x]
			x++
			}
		if (cs > bestN)
			{
			bestN := cs
			a := ms[mi]
			b := me[mi]
			}
		mi++
		}
	gS := -1
	gE := -1
	gN := 0
	bS := -1
	bE := -1
	bN := -1
	y := m
	while (y < bh - m)
		{
		rn := 0
		x := a
		while (x <= b)
			{
			if (x >= m and x < bw - m and NumGet(dd, (y * bw + x) * 2, "UShort") >= D)
				rn++
			x++
			}
		if (rn > 0)
			{
			if (gS >= 0 and y - gE - 1 > gap)
				{
				if (gN > bN)
					{
					bS := gS
					bE := gE
					bN := gN
					}
				gS := -1
				}
			if (gS < 0)
				{
				gS := y
				gN := 0
				}
			gE := y
			gN := gN + rn
			}
		y++
		}
	if (gS >= 0 and gN > bN)
		{
		bS := gS
		bE := gE
		bN := gN
		}
	if (bS < 0)
		return {st: "empty", n: n}
	iw := b - a + 1
	ihh := bE - bS + 1
	ni := bN
	if (iw * 100 < 45 * ih or iw * 100 > 170 * ih or ihh * 100 < 55 * ih or ihh * 100 > 135 * ih)
		return {st: "junk", n: n}
	if (ni * 100 < 10 * iw * ihh or ni * 100 > 92 * iw * ihh)
		return {st: "junk", n: n}
	hd := []
	hi := 0
	while (hi <= 765)
		{
		hd[hi] := 0
		hi++
		}
	y := bS
	while (y <= bE)
		{
		x := a
		while (x <= b)
			{
			dv := NumGet(dd, (y * bw + x) * 2, "UShort")
			if (dv > 765)
				dv := 765
			hd[dv] := hd[dv] + 1
			x++
			}
		y++
		}
	tn := iw * ihh
	acc := 0
	pk := 765
	hi := 0
	while (hi <= 765)
		{
		acc := acc + hd[hi]
		if (acc * 100 >= 98 * tn)
			{
			pk := hi
			break
			}
		hi++
		}
	dn := Round(pk * 0.35)
	if (dn < D)
		dn := D
	if (pk - dn < 20)
		return {st: "junk", n: n}
	grid := []
	gsum := 0
	gi := 0
	while (gi < 12)
		{
		gj := 0
		while (gj < 12)
			{
			sy0 := (ihh * gi) // 12
			sy1 := (ihh * (gi + 1)) // 12
			if (sy1 <= sy0)
				sy1 := sy0 + 1
			sx0 := (iw * gj) // 12
			sx1 := (iw * (gj + 1)) // 12
			if (sx1 <= sx0)
				sx1 := sx0 + 1
			ct := 0.0
			cn := 0
			yy := sy0
			while (yy < sy1)
				{
				xx := sx0
				while (xx < sx1)
					{
					dv := NumGet(dd, ((bS + yy) * bw + a + xx) * 2, "UShort")
					if (dv > 765)
						dv := 765
					fv := (dv - dn) / (pk - dn)
					if (fv > 1)
						fv := 1
					if (fv > 0)
						ct := ct + fv
					cn++
					xx++
					}
				yy++
				}
			gv := Floor(ct / cn * 100)
			grid[gi * 12 + gj] := gv
			gsum := gsum + gv
			gj++
			}
		gi++
		}
	if (gsum < 1)
		return {st: "junk", n: n}
	gmean := gsum / 144
	gi := 0
	while (gi < 144)
		{
		grid[gi] := Round(grid[gi] / gmean * 20)
		gi++
		}
	sr := 0
	sg := 0
	sb := 0
	sc := 0
	y := bS
	while (y <= bE)
		{
		roff := ((y0 + y) * TotemW + x0) * 4
		x := a
		while (x <= b)
			{
			dv := NumGet(dd, (y * bw + x) * 2, "UShort")
			if (dv > 765)
				dv := 765
			if (dv >= dn)
				{
				pv := NumGet(pTotemBits + 0, roff + (x * 4), "UInt")
				sb := sb + (pv & 0xFF)
				sg := sg + ((pv >> 8) & 0xFF)
				sr := sr + ((pv >> 16) & 0xFF)
				sc++
				}
			x++
			}
		y++
		}
	if (sc < 4)
		return {st: "junk", n: n}
	ar2 := sr // sc
	ag2 := sg // sc
	ab2 := sb // sc
	mx2 := (ar2 > ag2) ? ar2 : ag2
	if (ab2 > mx2)
		mx2 := ab2
	mn2 := (ar2 < ag2) ? ar2 : ag2
	if (ab2 < mn2)
		mn2 := ab2
	isat := (mx2 > 0) ? ((mx2 - mn2) * 100) // mx2 : 0
	ihue := (isat >= 12) ? TotemHue(ar2, ag2, ab2) : -1
	return {st: "icon", n: n, g: grid, ar: Round(iw * 100 / ihh), hue: ihue, sat: isat, x0: x0 + a, x1: x0 + b, y0: y0 + bS, y1: y0 + bE}
}
