
TotemReadStateAt(thrOverride := 0) {
	global pTotemBits, TotemW, TotemH
	global TotemTime, TotemWeather, TotemEvents, TotemDbg, TotemEvtSigs
	TotemTime := ""
	TotemWeather := ""
	TotemEvents := ""
	TotemEvtSigs := ""
	TotemDbg := ""
	if (!pTotemBits or TotemW < 24 or TotemH < 12)
		return false
	TotemSoftInit()
	TotemEvtInit()
	hmx := []
	hi := 0
	while (hi < 256)
		{
		hmx[hi] := 0
		hi++
		}
	tbBw := Round(TotemH * 0.5)
	if (tbBw < 4)
		tbBw := 4
	tbN := (TotemW + tbBw - 1) // tbBw
	hb := []
	hi := 0
	while (hi < tbN * 256)
		{
		hb[hi] := 0
		hi++
		}
	tot := TotemW * TotemH
	ty := 0
	while (ty < TotemH)
		{
		roff := ty * TotemW * 4
		boff := 0
		nxt := tbBw
		tx := 0
		while (tx < TotemW)
			{
			if (tx >= nxt)
				{
				boff := boff + 256
				nxt := nxt + tbBw
				}
			pv := NumGet(pTotemBits + 0, roff + (tx*4), "UInt")
			qb := pv & 0xFF
			qg := (pv >> 8) & 0xFF
			qr := (pv >> 16) & 0xFF
			pl := (qr + qg + qb) // 3
			hb[boff + pl] := hb[boff + pl] + 1
			qmx := (qr > qg) ? qr : qg
			if (qb > qmx)
				qmx := qb
			hmx[qmx] := hmx[qmx] + 1
			tx++
			}
		ty++
		}
	need50 := tot // 2
	need97 := (tot * 97) // 100
	acc := 0
	p97 := -1
	hi := 0
	while (hi < 256)
		{
		bi := 0
		while (bi < tbN)
			{
			acc := acc + hb[bi * 256 + hi]
			bi++
			}
		if (acc >= need97)
			{
			p97 := hi
			break
			}
		hi++
		}
	if (p97 < 0)
		p97 := 255
	thrBase := p97
	if (thrBase > 215)
		thrBase := 215
	thrBlk := []
	bi := 0
	while (bi < tbN)
		{
		if (thrOverride > 0)
			{
			thrBlk[bi] := thrOverride
			bi++
			continue
			}
		ba := (bi < 2) ? 0 : bi - 2
		bb := (bi + 2 > tbN - 1) ? tbN - 1 : bi + 2
		ltot := 0
		bj := ba
		while (bj <= bb)
			{
			ltot := ltot + ((bj < tbN - 1) ? tbBw : (TotemW - bj * tbBw)) * TotemH
			bj++
			}
		lneed := ltot // 2
		lacc := 0
		p50l := 255
		hi := 0
		while (hi < 256)
			{
			bj := ba
			while (bj <= bb)
				{
				lacc := lacc + hb[bj * 256 + hi]
				bj++
				}
			if (lacc >= lneed)
				{
				p50l := hi
				break
				}
			hi++
			}
		thr := thrBase
		if (thr < p50l + 40)
			thr := p50l + 40
		if (thr < 150)
			thr := 150
		if (thr > 250)
			thr := 250
		thrBlk[bi] := thr
		bi++
		}
	acc := 0
	p50mx := 255
	hi := 0
	while (hi < 256)
		{
		acc := acc + hmx[hi]
		if (acc >= need50)
			{
			p50mx := hi
			break
			}
		hi++
		}
	colUp := p50mx + 40
	VarSetCapacity(tsMask, tot, 0)
	tsGap := Round(TotemH * 0.075)
	if (tsGap < 2)
		tsGap := 2
	tsMinW := Round(TotemH * 0.2)
	if (tsMinW < 6)
		tsMinW := 6
	tsTrim := Round(TotemH * 0.08)
	if (tsTrim < 2)
		tsTrim := 2
	cnt := []
	ctop := []
	cbot := []
	tx := 0
	while (tx < TotemW)
		{
		cnt[tx] := 0
		ctop[tx] := 9999
		cbot[tx] := -1
		tx++
		}
	ty := 0
	while (ty < TotemH)
		{
		roff := ty * TotemW * 4
		bi := 0
		thr := thrBlk[0]
		nxt := tbBw
		tx := 0
		while (tx < TotemW)
			{
			if (tx >= nxt)
				{
				bi := bi + 1
				thr := thrBlk[bi]
				nxt := nxt + tbBw
				}
			pv := NumGet(pTotemBits + 0, roff + (tx*4), "UInt")
			qb := pv & 0xFF
			qg := (pv >> 8) & 0xFF
			qr := (pv >> 16) & 0xFF
			pl := (qr + qg + qb) // 3
			qmx := (qr > qg) ? qr : qg
			if (qb > qmx)
				qmx := qb
			qmn := (qr < qg) ? qr : qg
			if (qb < qmn)
				qmn := qb
			qs := (qmx > 0) ? ((qmx - qmn) * 100) // qmx : 0
			if (pl >= thr or (qs >= 40 and qmx >= 160 and qmx >= colUp))
				{
				NumPut(1, tsMask, ty * TotemW + tx, "UChar")
				cnt[tx] := cnt[tx] + 1
				if (ty < ctop[tx])
					ctop[tx] := ty
				if (ty > cbot[tx])
					cbot[tx] := ty
				}
			tx++
			}
		ty++
		}
	rs := []
	re := []
	nr := 0
	st := -1
	tx := 0
	while (tx < TotemW)
		{
		if (cnt[tx] >= 2)
			{
			if (st < 0)
				st := tx
			}
		else if (st >= 0)
			{
			nr++
			rs[nr] := st
			re[nr] := tx - 1
			st := -1
			}
		tx++
		}
	if (st >= 0)
		{
		nr++
		rs[nr] := st
		re[nr] := TotemW - 1
		}
	ms := []
	me := []
	nm := 0
	ri := 1
	while (ri <= nr)
		{
		if (nm > 0 and (rs[ri] - me[nm] - 1) <= tsGap)
			me[nm] := re[ri]
		else
			{
			nm++
			ms[nm] := rs[ri]
			me[nm] := re[ri]
			}
		ri++
		}
	keepS := []
	keepE := []
	nk := 0
	mi := 1
	while (mi <= nm)
		{
		if ((me[mi] - ms[mi] + 1) >= tsMinW)
			{
			nk++
			keepS[nk] := ms[mi]
			keepE[nk] := me[mi]
			}
		mi++
		}
	tsA := []
	tsB := []
	tsY0 := []
	tsY1 := []
	tsN := 0
	ki := 1
	while (ki <= nk)
		{
		a := keepS[ki]
		b := keepE[ki]
		gS := -1
		gE := -1
		gN := 0
		bS := -1
		bE := -1
		bN := -1
		ty := 0
		while (ty < TotemH)
			{
			rn := 0
			roff := ty * TotemW
			tx := a
			while (tx <= b)
				{
				rn := rn + NumGet(tsMask, roff + tx, "UChar")
				tx++
				}
			if (rn > 0)
				{
				if (gS >= 0 and ty - gE - 1 > tsTrim)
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
					gS := ty
					gN := 0
					}
				gE := ty
				gN := gN + rn
				}
			ty++
			}
		if (gS >= 0 and gN > bN)
			{
			bS := gS
			bE := gE
			bN := gN
			}
		if (bS >= 0 and (bE - bS + 1) >= TotemH * 0.35)
			{
			tsN++
			tsA[tsN] := a
			tsB[tsN] := b
			tsY0[tsN] := bS
			tsY1[tsN] := bE
			}
		ki++
		}
	if (tsN < 3)
		return false
	tsHS := tsY1[tsN] - tsY0[tsN] + 1
	tsHT := tsY1[tsN - 1] - tsY0[tsN - 1] + 1
	tsHW := tsY1[tsN - 2] - tsY0[tsN - 2] + 1
	tsArS := (tsB[tsN] - tsA[tsN] + 1) / tsHS
	tsArT := (tsB[tsN - 1] - tsA[tsN - 1] + 1) / tsHT
	tsArW := (tsB[tsN - 2] - tsA[tsN - 2] + 1) / tsHW
	tsHx := (tsHS > tsHT) ? tsHS : tsHT
	if (tsHW > tsHx)
		tsHx := tsHW
	tsHn := (tsHS < tsHT) ? tsHS : tsHT
	if (tsHW < tsHn)
		tsHn := tsHW
	if (tsArS < 0.75 or tsArS > 1.45 or tsArT < 0.5 or tsArT > 1.15 or tsArW < 0.8 or tsArW > 1.9 or tsHx > 2 * tsHn)
		return false
	if (TotemSoftDesc(tsA[tsN - 1], tsB[tsN - 1], tsY0[tsN - 1], tsY1[tsN - 1], tsG, tsAr))
		{
		tsNm := TotemSoftBest(tsG, tsAr, ",Day,Night,", tsD, tsNx)
		TotemSoftBest(tsG, tsAr, ",Clear,Foggy,Windy,Rain,Stormy,", tsWD, tsWN)
		TotemDbg .= tsNm . "(" . tsD . "/" . tsNx . ") "
		if (tsWD <= tsD)
			return false
		if (tsD <= 4000 and tsNx - tsD >= 300)
			TotemTime := tsNm
		}
	TotemWeather := "Unknown"
	if (TotemSoftDesc(tsA[tsN - 2], tsB[tsN - 2], tsY0[tsN - 2], tsY1[tsN - 2], tsG, tsAr))
		{
		tsNm := TotemSoftBest(tsG, tsAr, ",Clear,Foggy,Windy,Rain,Stormy,", tsD, tsNx)
		TotemSoftBest(tsG, tsAr, ",Day,Night,", tsWD, tsWN)
		TotemDbg .= tsNm . "(" . tsD . "/" . tsNx . ") "
		if (tsD < tsWD and tsD <= 2800 and tsNx - tsD >= 300)
			TotemWeather := tsNm
		}
	p4 := (tsA[tsN] + tsB[tsN]) - (tsA[tsN - 2] + tsB[tsN - 2])
	ih := tsY1[tsN - 1] - tsY0[tsN - 1] + 1
	ym := Round(TotemH * 0.1)
	if (ym < 1)
		ym := 1
	if (240 * TotemH <= 100 * p4 and 100 * p4 <= 380 * TotemH)
		{
		half := p4 // 8
		ya := (tsY0[tsN - 1] < tsY0[tsN - 2]) ? tsY0[tsN - 1] : tsY0[tsN - 2]
		ya := ya - ym
		if (ya < 0)
			ya := 0
		yb := (tsY1[tsN - 1] > tsY1[tsN - 2]) ? tsY1[tsN - 1] : tsY1[tsN - 2]
		yb := yb + ym
		if (yb > TotemH - 1)
			yb := TotemH - 1
		k := 1
		Loop
			{
			q := (tsA[tsN - 2] + tsB[tsN - 2]) * 2 - k * p4
			cx := (q + 2) // 4
			x0 := cx - half
			x1 := cx + half
			if (x0 < 0)
				break
			sl := TotemSlotRead(x0, x1, ya, yb, ih, tsGap, 60)
			if (sl.st != "icon")
				{
				TotemDbg .= "slot" . k . ":" . sl.st . " "
				break
				}
			eNm := TotemEvtBest(sl.g, sl.ar, sl.hue, sl.sat, eD, eNx)
			TotemDbg .= eNm . "(" . Round(eD) . "/" . Round(eNx) . ") "
			sg := ""
			gi := 0
			while (gi < 144)
				{
				gv := sl.g[gi]
				if (gv > 999)
					gv := 999
				sg .= SubStr("00" . gv, -2)
				gi++
				}
			TotemEvtSigs .= sl.hue . "/" . sl.sat . "/" . sl.ar . "/" . sg . ","
			if (eD <= 2800 and eNx - eD >= 500)
				TotemEvents .= eNm . ","
			else
				TotemEvents .= "?,"
			k++
			}
		}
	return true
}
