
ManiaStep(t) {
	global pNoteBits, NoteW, NoteH, WindowHeight, ManiaLead, BarCalculationFailsafe
	global TqHitY, TqRingTop, TqV, TqVs, TqNoteD, TqDs, TqNotes, TqRef, TqLastRing, TqLastLive, TqStarted, TqT0
	global TqExpired, TqPrevT, TqDl
	static fr := [0.1230, 0.3740, 0.6220, 0.8750]
	static keys := ["d", "f", "j", "k"]
	gapT := (TqPrevT >= 0) ? (t - TqPrevT) : 0.0
	TqPrevT := t
	if (gapT > 0 and gapT < 0.1)
		TqDl := (TqDl <= 0) ? gapT : ((TqDl * 0.9) + (gapT * 0.1))
	ts := t
	if (gapT > 0 and gapT < 0.1)
		ts := t - (((gapT < 1.0 / 60) ? gapT : (1.0 / 60)) / 2.0)
	if (!pNoteBits or NoteH < 120)
		{
		if (!TqStarted and (t - TqT0) > BarCalculationFailsafe)
			{
			TqExpired := true
			return false
			}
		return true
		}
	hh := WindowHeight
	nring := TqRings(agree)
	if (!TqStarted)
		{
		if (agree < 3)
			{
			if ((t - TqT0) > BarCalculationFailsafe)
				{
				TqExpired := true
				return false
				}
			return true
			}
		TqStarted := true
		TqLastRing := t
		TqLastLive := t
		if (TqDs.Length() = 0 and TqRingTop >= 0 and TqHitY >= 0)
			TqNoteD := 2.0 * (TqHitY - TqRingTop)
		}
	if (nring >= 1)
		{
		TqLastRing := t
		TqLastLive := t
		}
	hitY := (TqHitY >= 0) ? TqHitY : (NoteH - (hh * 0.0767))
	ringR := (TqRingTop >= 0) ? (hitY - TqRingTop) : (hh * 0.049)
	top := hitY - (1.6 * ringR) - 3
	rd := 2.0 * ringR
	minH := TqNoteD * 0.5
	maxOne := TqNoteD * 1.35
	lead := ManiaLead / 1000.0
	rowb := NoteW * 4
	moving := false
	li := 1
	while (li <= 4)
		{
		base := pNoteBits + (Round(NoteW * fr[li]) * 4)
		rf := TqRef[li]
		sr := rf[1] + rf[2] + rf[3]
		mb := []
		mh := []
		st := -1
		y := 0
		while (y <= NoteH)
			{
			colp := false
			if (y < NoteH)
				{
				v := NumGet(base + 0, y * rowb, "UInt")
				cb := v & 0xFF
				cg := (v >> 8) & 0xFF
				cr := (v >> 16) & 0xFF
				mx := (cr > cg) ? ((cr > cb) ? cr : cb) : ((cg > cb) ? cg : cb)
				mn := (cr < cg) ? ((cr < cb) ? cr : cb) : ((cg < cb) ? cg : cb)
				colp := (mx > 90 and (mx - mn) > 35)
				}
			if (colp)
				{
				if (st < 0)
					st := y
				}
			else if (st >= 0)
				{
				ye := y - 1
				rh := ye - st + 1
				if (ye < top and rh >= minH)
					{
					yc := Floor(ye - (TqNoteD / 2.0))
					if (yc < st)
						yc := st
					v := NumGet(base + 0, yc * rowb, "UInt")
					pb := v & 0xFF
					pg := (v >> 8) & 0xFF
					pr := (v >> 16) & 0xFF
					sp := pr + pg + pb
					if (sp > 0 and sr > 0)
						{
						kr := sp / sr
						dmax := Abs((pr / sp) - (rf[1] / sr))
						dg := Abs((pg / sp) - (rf[2] / sr))
						db := Abs((pb / sp) - (rf[3] / sr))
						if (dg > dmax)
							dmax := dg
						if (db > dmax)
							dmax := db
						if (kr >= 0.35 and kr <= 0.90 and dmax <= 0.06)
							{
							if (rh <= maxOne)
								{
								mb.Push(ye + 0.0)
								mh.Push(rh)
								}
							else
								{
								kk := Round(rh / TqNoteD)
								if (kk < 2)
									kk := 2
								j := 0
								while (j < kk)
									{
									mb.Push(ye - ((rh - TqNoteD) * j / (kk - 1)))
									mh.Push(0)
									j++
									}
								}
							}
						}
					}
				st := -1
				}
			y++
			}
		i := 2
		while (i <= mb.Length())
			{
			xb := mb[i]
			xh := mh[i]
			j := i - 1
			while (j >= 1 and mb[j] < xb)
				{
				mb[j + 1] := mb[j]
				mh[j + 1] := mh[j]
				j--
				}
			mb[j + 1] := xb
			mh[j + 1] := xh
			i++
			}
		lane := TqNotes[li]
		used := []
		Loop, % lane.Length()
			used.Push(false)
		for mi, bot in mb
			{
			rh := mh[mi]
			best := 0
			bd := 1000000000.0
			i := 1
			while (i <= lane.Length())
				{
				if (!used[i])
					{
					nt := lane[i]
					dtt := t - nt.tb
					d := Abs(bot - (nt.bot + (TqV * dtt)))
					win := hh * 0.012
					if (0.3 * TqV * dtt > win)
						win := 0.3 * TqV * dtt
					win += TqV / 30.0
					if (d <= win and d < bd)
						{
						best := i
						bd := d
						}
					}
				i++
				}
			if (!best)
				{
				anc := (rh > 0 and rh >= rd * 0.85 and rh <= rd * 1.15)
				lane.Push({bot: bot, tb: ts, ta: ts + ((hitY + (TqNoteD / 2.0) - bot) / TqV), n: 1, nm: 0, fired: false, b0: (anc ? bot : -1.0), t0: (anc ? ts : -1.0)})
				used.Push(true)
				continue
				}
			used[best] := true
			nt := lane[best]
			dt := ts - nt.tb
			disp := bot - nt.bot
			nt.n := nt.n + 1
			if (Abs(disp) < 1)
				continue
			single := (rh > 0 and rh >= rd * 0.85 and rh <= rd * 1.15)
			if (single and nt.t0 < 0)
				{
				nt.b0 := bot
				nt.t0 := ts
				}
			else if (single and ts - nt.t0 >= 0.25)
				{
				vs := (bot - nt.b0) / (ts - nt.t0)
				if (vs >= hh * 0.25 and vs <= hh * 1.6)
					{
					TqVs.Push(vs)
					if (TqVs.Length() > 25)
						TqVs.RemoveAt(1)
					if (TqVs.Length() >= 3)
						TqV := TqMedian(TqVs)
					}
				}
			if (rh > 0 and rh >= rd * 0.6 and rh <= rd * 1.4)
				{
				TqDs.Push(rh)
				if (TqDs.Length() > 25)
					TqDs.RemoveAt(1)
				if (TqDs.Length() >= 5)
					TqNoteD := TqMedian(TqDs)
				}
			if (dt > 0.004 and disp >= (0.7 * TqV * dt) - 3 and disp <= (1.3 * TqV * dt) + 3)
				{
				nt.nm := nt.nm + 1
				if (nt.nm >= 2)
					moving := true
				}
			nt.bot := bot
			nt.tb := ts
			if (!nt.fired)
				nt.ta := ts + ((hitY + (TqNoteD / 2.0) - bot) / TqV)
			}
		i := 2
		while (i <= lane.Length())
			{
			x := lane[i]
			j := i - 1
			while (j >= 1 and lane[j].ta > x.ta)
				{
				lane[j + 1] := lane[j]
				j--
				}
			lane[j + 1] := x
			i++
			}
		half := (TqDl < 0.05) ? (TqDl / 2.0) : 0.0
		for i, nt in lane
			{
			if (!nt.fired and nt.nm >= 2 and t + half >= nt.ta - lead)
				{
				send % "{" . keys[li] . "}"
				nt.fired := true
				break
				}
			}
		kept := []
		for i, nt in lane
			{
			if (nt.ta < t - 0.30)
				continue
			if (!nt.fired and (t - nt.tb) > 0.15)
				{
				pp := nt.bot + (TqV * (t - nt.tb))
				if (pp < top)
					{
					dup := false
					for j, o in lane
						{
						if (o.tb = ts and Abs(pp - o.bot) <= TqNoteD)
							{
							dup := true
							break
							}
						}
					if (dup)
						continue
					}
				}
			kept.Push(nt)
			}
		TqNotes[li] := kept
		li++
		}
	if (moving)
		TqLastLive := t
	return ((t - TqLastLive) <= 0.5 and (t - TqLastRing) <= 2.0)
}
