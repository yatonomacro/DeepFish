
NoiseHasMark(arr, n, x, tol) {
	i := 1
	while (i <= n)
		{
		if (Abs(arr[i] - x) <= tol)
			return true
		i++
		}
	return false
}

NoiseScan() {
	global pCaptureBits, CaptureW, CaptureH, FishBarLeft, QpcFreq, FishColor, FishBarColorTolerance
	global NoiseBarL, NoiseBarW, NoiseFishX, NoiseFound, NoiseScanned, NoiseFishFresh
	global NoisePrevC, NoisePrevT, NoiseFishPrev, NoiseFishT, NoiseStillX, NoiseStillC, NoiseWCal, NoiseJumpN
	global NoiseWCnt, NoiseWVote, NoiseZOK, NoiseZoneTgt
	global NoiseLastD, NoiseOscN, NoiseVelC
	global NoiseRowOff
	global NoiseCoastN
	global NoiseEHist
	global NoiseJumpHold
	global NoiseRate, NoiseRateT, NoiseN6, NoiseN8, NoiseN15, NoiseN45
	global NoiseAltW, NoiseAltN, NoiseZSeenT
	global NoiseBandT, NoiseBandB, NoiseRlW, NoiseRlN
	if (NoiseScanned)
		return NoiseFound
	NoiseScanned := true
	DllCall("QueryPerformanceCounter", "Int64*", rtnow)
	rdt := (NoiseRateT > 0) ? ((rtnow - NoiseRateT) / QpcFreq) : 0
	NoiseRateT := rtnow
	if (rdt > 0 and rdt < 0.25)
		{
		rnow := rdt / 0.040
		if (rnow < 1)
			rnow := 1
		NoiseRate := (NoiseRate * 0.8) + (rnow * 0.2)
		}
	if (NoiseRate < 1)
		NoiseRate := 1
	NoiseN6 := (NoiseRate <= 1) ? 6 : Max(2, Round(6 / NoiseRate))
	NoiseN8 := (NoiseRate <= 1) ? 8 : Max(2, Round(8 / NoiseRate))
	NoiseN15 := (NoiseRate <= 1) ? 15 : Max(3, Round(15 / NoiseRate))
	NoiseN45 := (NoiseRate <= 1) ? 45 : Max(8, Round(45 / NoiseRate))
	NoiseFound := false
	NoiseFishX := -1
	NoiseFishFresh := false
	y0 := Round(CaptureH * 0.10)
	y1 := Round(CaptureH * 0.35)
	if (y1 - y0 < 2)
		{
		y0 := 0
		y1 := CaptureH
		}
	step := 1
	ncol := CaptureW // step
	if (ncol < 40)
		return false
	bmWmax := Round(CaptureW * 0.008) + 2
	bvStep := CaptureH // 13
	if (bvStep < 1)
		bvStep := 1
	bvTot := 0
	byq := 0
	while (byq < CaptureH)
		{
		bvTot++
		byq += bvStep
		}
	bvNeed := Round(bvTot * 0.60)
	if (bvNeed < 3)
		bvNeed := 3
	bmN := 0
	bmX := []
	if (NoiseBandT > -99)
		{
		bT0 := pCaptureBits + (NoiseBandT * CaptureW * 4)
		bT2 := bT0 + (2 * CaptureW * 4)
		bB0 := pCaptureBits + ((NoiseBandB - 4) * CaptureW * 4)
		bRow := CaptureW * 4
		brun := -1
		bx := 0
		while (bx <= CaptureW)
			{
			bIsEdge := false
			if (bx < CaptureW)
				{
				v := NumGet(bT2 + 0, bx*4, "UInt")
				if (!(v & 0xF0F0F0) and (v & 0xFF) <= 6 and ((v >> 8) & 0xFF) <= 10 and ((v >> 16) & 0xFF) <= 6)
					{
					tMiss := 0
					bMiss := 0
					bk := 0
					while (bk < 5)
						{
						if (bk != 2)
							{
							v := NumGet(bT0 + 0, (bk*bRow) + bx*4, "UInt")
							if !(!(v & 0xF0F0F0) and (v & 0xFF) <= 6 and ((v >> 8) & 0xFF) <= 10 and ((v >> 16) & 0xFF) <= 6)
								tMiss++
							}
						v := NumGet(bB0 + 0, (bk*bRow) + bx*4, "UInt")
						if !(!(v & 0xF0F0F0) and (v & 0xFF) <= 6 and ((v >> 8) & 0xFF) <= 10 and ((v >> 16) & 0xFF) <= 6)
							bMiss++
						if (tMiss > 1 or bMiss > 1)
							break
						bk++
						}
					if (bk >= 5)
						bIsEdge := true
					}
				}
			if (bIsEdge)
				{
				if (brun < 0)
					brun := bx
				}
			else if (brun >= 0)
				{
				if (bx - brun <= bmWmax)
					{
					bmN++
					bmX[bmN] := (brun + bx - 1) // 2
					}
				brun := -1
				}
			bx++
			}
		}
	if (bmN = 0)
		{
		brun := -1
		bx := 0
		while (bx <= CaptureW)
			{
			bIsEdge := false
			if (bx < CaptureW)
				{
				bHit := 0
				bSeen := 0
				by2 := 0
				while (by2 < CaptureH)
					{
					v := NumGet(pCaptureBits + 0, (by2*CaptureW + bx)*4, "UInt")
					bSeen++
					if (!(v & 0xF0F0F0) and (v & 0xFF) <= 6 and ((v >> 8) & 0xFF) <= 10 and ((v >> 16) & 0xFF) <= 6)
						bHit++
					if ((bHit + (bvTot - bSeen)) < bvNeed)
						break
					by2 += bvStep
					}
				if (bHit >= bvNeed)
					bIsEdge := true
				}
			if (bIsEdge)
				{
				if (brun < 0)
					brun := bx
				}
			else if (brun >= 0)
				{
				if (bx - brun <= bmWmax)
					{
					bmN++
					bmX[bmN] := (brun + bx - 1) // 2
					}
				brun := -1
				}
			bx++
			}
		if (bmN >= 2)
			{
			lmid := CaptureH // 2
			lPT := -99
			lPB := -99
			lHit := false
			li := 1
			while (li <= bmN and !lHit)
				{
				lx := bmX[li]
				v := NumGet(pCaptureBits + 0, (lmid*CaptureW + lx)*4, "UInt")
				if (!(v & 0xF0F0F0) and (v & 0xFF) <= 6 and ((v >> 8) & 0xFF) <= 10 and ((v >> 16) & 0xFF) <= 6)
					{
					lt := lmid
					while (lt > -18)
						{
						v := NumGet(pCaptureBits + ((lt - 1)*CaptureW + lx)*4, 0, "UInt")
						if !(!(v & 0xF0F0F0) and (v & 0xFF) <= 6 and ((v >> 8) & 0xFF) <= 10 and ((v >> 16) & 0xFF) <= 6)
							break
						lt--
						}
					lb := lmid
					while (lb < CaptureH + 19)
						{
						v := NumGet(pCaptureBits + ((lb + 1)*CaptureW + lx)*4, 0, "UInt")
						if !(!(v & 0xF0F0F0) and (v & 0xFF) <= 6 and ((v >> 8) & 0xFF) <= 10 and ((v >> 16) & 0xFF) <= 6)
							break
						lb++
						}
					if (lt > -18 and lt < 0 and lb >= CaptureH and lb < CaptureH + 19 and (lb - lt + 1) >= CaptureH * 1.2 and (lb - lt + 1) <= CaptureH * 1.7)
						{
						if (lPT > -99 and Abs(lt - lPT) <= 1 and Abs(lb - lPB) <= 1)
							{
							NoiseBandT := Max(lt, lPT)
							NoiseBandB := Min(lb, lPB)
							lHit := true
							}
						lPT := lt
						lPB := lb
						}
					}
				li++
				}
			}
		}
	NoiseEHist.Push(bmX.Clone())
	if (NoiseEHist.Length() > 20)
		NoiseEHist.RemoveAt(1)
	if (bmN >= 2 and NoiseEHist.Length() >= 20)
		{
		sN := 0
		sKeep := []
		si := 1
		while (si <= bmN)
			{
			sx := bmX[si]
			scnt := 0
			sh := 1
			while (sh <= NoiseEHist.Length())
				{
				harr := NoiseEHist[sh]
				sj := 1
				while (sj <= harr.Length())
					{
					if (Abs(harr[sj] - sx) <= 2)
						{
						scnt++
						break
						}
					sj++
					}
				sh++
				}
			if (scnt < 18 or (NoisePrevC >= 0 and NoiseWCal >= 40 and (Abs(sx - (NoisePrevC - (NoiseWCal / 2))) <= 4 or Abs(sx - (NoisePrevC + (NoiseWCal / 2))) <= 4)))
				{
				sN++
				sKeep[sN] := sx
				}
			si++
			}
		if (sN >= 2)
			{
			bmN := sN
			bmX := sKeep
			}
		}
	if (bmN >= 2 and !NoiseZOK and bmX[1] > 3 and bmX[bmN] < CaptureW - 4)
		{
		wobs := bmX[bmN] - bmX[1]
		if (wobs >= CaptureW * 0.15 and wobs <= CaptureW * 0.45)
			{
			wq := (wobs // 4) * 4
			if (!NoiseWCnt.HasKey(wq))
				NoiseWCnt[wq] := 0
			if (NoiseWCnt[wq] < 40)
				NoiseWCnt[wq] := NoiseWCnt[wq] + 1
			if (NoiseWCal >= 40 and wq != NoiseWCal)
				{
				if (!NoiseWCnt.HasKey(NoiseWCal))
					NoiseWCnt[NoiseWCal] := 0
				if (NoiseWCnt[NoiseWCal] > 0)
					NoiseWCnt[NoiseWCal] := NoiseWCnt[NoiseWCal] - 1
				}
			wLead := 0
			if (NoiseWCal >= 40 and NoiseWCnt.HasKey(NoiseWCal))
				wLead := NoiseWCnt[NoiseWCal]
			if (NoiseWCal < 40 or NoiseWCnt[wq] > wLead)
				{
				NoiseWVote := NoiseWCnt[wq]
				NoiseWCal := wq
				}
			}
		}
	wexp := (NoiseWCal >= 40) ? NoiseWCal : (CaptureW * 0.303)
	wtol := Round(CaptureW * 0.016)
	if (wtol < 10)
		wtol := 10
	pairOK := false
	pi := 1
	while (pi <= bmN)
		{
		pj := pi + 1
		while (pj <= bmN)
			{
			if (Abs((bmX[pj] - bmX[pi]) - wexp) <= wtol)
				pairOK := true
			pj++
			}
		pi++
		}
	arwOK := false
	if (!pairOK)
		{
		ay0 := Round(CaptureH * 0.46)
		ay1 := Round(CaptureH * 0.87)
		if (ay1 <= ay0 + 1)
			{
			ay0 := CaptureH // 2
			ay1 := ay0 + 2
			}
		acnt := []
		astep := 2
		ax := 0
		while (ax < CaptureW)
			{
			cc := 0
			ay := ay0
			while (ay < ay1)
				{
				v := NumGet(pCaptureBits + 0, (ay*CaptureW + ax)*4, "UInt")
				if (((((v & 0xFF) + ((v >> 8) & 0xFF) + ((v >> 16) & 0xFF)) // 3)) <= 12)
					cc++
				ay += 4
				}
			acnt[ax] := cc
			ax += astep
			}
		awmin := Round(CaptureW * 0.019)
		awmax := Round(CaptureW * 0.09)
		bestAw := 0
		bestAa := -1
		bestAb := -1
		ra := -1
		ax := 0
		while (ax <= CaptureW)
			{
			isa := (ax < CaptureW and acnt[ax] >= 1)
			if (isa)
				{
				if (ra < 0)
					ra := ax
				}
			else if (ra >= 0)
				{
			rb := ax - astep
				aw := rb - ra + 1
				if (aw >= awmin and aw <= awmax and aw > bestAw)
					{
					bestAw := aw
					bestAa := ra
					bestAb := rb
					}
				ra := -1
				}
		ax += astep
			}
		if (bestAw > 0)
			{
			th := bestAw // 3
			if (th < 1)
				th := 1
			lsum := 0
			rsum := 0
			kk := 0
			while (kk < th)
				{
				lsum += acnt[bestAa + kk]
				rsum += acnt[bestAb - kk]
				kk++
				}
		useW := (NoiseWCal >= 40) ? NoiseWCal : (CaptureW * 0.30)
			ains := Round(useW * 0.125)
			acx := (bestAa + bestAb) // 2
			if (rsum > lsum)
				{
				barRp := acx + ains
			barLp := barRp - Round(useW)
				}
			else
				{
				barLp := acx - ains
			barRp := barLp + Round(useW)
				}
			if (barLp < 0)
			barLp := barLp
			if (barRp > CaptureW - 1)
			barRp := barRp
			if (barRp - barLp >= 40)
				{
				arwL := barLp
				arwR := barRp
				arwOK := true
				}
			}
		}
	wexp := (NoiseWCal >= 40) ? NoiseWCal : (CaptureW * 0.303)
	wtol := Round(CaptureW * 0.016)
	if (wtol < 10)
		wtol := 10
	nrun := 0
	if (!pairOK and !arwOK)
		{
		lum := []
		gex := []
		hist := []
		bi := 0
		while (bi < 64)
			{
			hist[bi] := 0
			bi++
			}
		i := 0
		while (i < ncol)
			{
			x := i * step
			s := 0
			sg := 0
			smx := 0
			c := 0
			y := y0
			while (y < y1)
				{
				v := NumGet(pCaptureBits + 0, (y*CaptureW + x)*4, "UInt")
				pb := (v & 0xFF)
				pg := ((v >> 8) & 0xFF)
				pr := ((v >> 16) & 0xFF)
				s += (pr + pg + pb) // 3
				sg += pg
				smx += (pr > pb) ? pr : pb
				c++
				y += 2
				}
			if (c < 1)
				c := 1
			lv := s // c
			lum[i] := lv
			gex[i] := (sg - smx) // c
			bi := lv // 4
			if (bi > 63)
				bi := 63
			if (bi < 0)
				bi := 0
			hist[bi] := hist[bi] + 1
			i++
			}
		need := Round(ncol * 0.20)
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
		need := Round(ncol * 0.98)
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
		if (pk - bg < 40)
			return false
		thr := bg + ((pk - bg) * 0.45)
		gapmax := Round(ncol * 0.025)
		if (gapmax < 5)
			gapmax := 5
		minw := Round(ncol * 0.22)
		if (minw < 20)
			minw := 20
		rs := -1
		re := -1
		gap := 0
		nrun := 0
		rA := []
		rB := []
		i := 0
		while (i <= ncol)
			{
			isb := (i < ncol and lum[i] >= thr)
			if (isb)
				{
				if (rs < 0)
					rs := i
				re := i
				gap := 0
				}
			else if (rs >= 0)
				{
				gap++
				if (gap > gapmax or i = ncol)
					{
					gsum := 0
					gn := 0
					gi := rs
					while (gi <= re)
						{
						gsum += gex[gi]
						gn++
						gi++
						}
					if (gn < 1)
						gn := 1
					if (re - rs + 1 >= minw and (gsum // gn) >= 25)
						{
						nrun++
						rA[nrun] := rs
						rB[nrun] := re
						}
					rs := -1
					gap := 0
					}
				}
			i++
			}
		}
	gotBar := (nrun >= 1)
	bs := -99999
	be := -1
	DllCall("QueryPerformanceCounter", "Int64*", tnow)
	fresh := (NoisePrevT > 0 and ((tnow - NoisePrevT) / QpcFreq) < 0.6)
	if (gotBar)
		{
		bestI := 0
		bestSc := -999999
		k := 1
		while (k <= nrun)
			{
			w := rB[k] - rA[k] + 1
			cx := ((rA[k] + rB[k]) * step) // 2
			sc := w
			if (fresh)
				sc := w - (Abs(cx - NoisePrevC) // step)
			if (sc > bestSc)
				{
				bestSc := sc
				bestI := k
				}
			k++
			}
		bs := rA[bestI]
		be := rB[bestI]
		if (NoiseWCal < 40 and rA[bestI] > 0 and rB[bestI] < ncol - 1)
			NoiseWCal := (be - bs + 1) * step
		}
	bdL := 0
	bdOK := false
	bdR := -1
	bdBest := 999999
	bdPair := false
	bdFresh := (NoisePrevT > 0 and NoisePrevC >= 0 and ((tnow - NoisePrevT) / QpcFreq) < 0.8)
	arwC := arwOK ? ((arwL + arwR) // 2) : -99999
	mirL := NoisePrevC - (wexp / 2)
	mirR := NoisePrevC + (wexp / 2)
	mirTol := Round(CaptureW * 0.03)
	if (mirTol < 12)
		mirTol := 12
	bi2 := 1
	while (bi2 <= bmN)
		{
		bj := bi2 + 1
		while (bj <= bmN)
			{
			sep := bmX[bj] - bmX[bi2]
			isMirror := (bdFresh and ((Abs(bmX[bj] - mirL) <= mirTol and bmX[bi2] < mirL - (wexp / 2))
				or (Abs(bmX[bi2] - mirR) <= mirTol and bmX[bj] > mirR + (wexp / 2))))
			if (Abs(sep - wexp) <= wtol and !isMirror)
				{
				cc := (bmX[bi2] + bmX[bj]) // 2
				scr := Abs(sep - wexp) * 2
				if (bdFresh)
					scr += Abs(cc - NoisePrevC)
				else if (arwOK)
					scr += Abs(cc - arwC)
				if (scr < bdBest)
					{
					bdBest := scr
					bdL := bmX[bi2]
					bdOK := true
					bdR := bmX[bj]
					bdPair := true
					}
				}
			bj++
			}
		bi2++
		}
	if (bdPair and arwOK and !bdFresh and Abs(((bdL + bdR) // 2) - arwC) > Round(CaptureW * 0.07))
		{
		bdOK := false
		bdPair := false
		}
	DllCall("QueryPerformanceCounter", "Int64*", altNow)
	if (NoiseZOK)
		NoiseZSeenT := altNow
	altWin := (!NoiseZOK and NoiseZSeenT > 0 and ((altNow - NoiseZSeenT) / QpcFreq) < 4.0)
	if (bdPair or !altWin)
		NoiseAltN := 0
	else if (NoiseWCal >= 40)
		{
		altBest := -1
		altL := 0
		altR := 0
		ai := 1
		while (ai <= bmN)
			{
			aj := ai + 1
			while (aj <= bmN)
				{
				asep := bmX[aj] - bmX[ai]
				arat := (asep * 100) // NoiseWCal
				if ((arat >= 50 and arat <= 92) or (arat >= 108 and arat <= 150))
					{
					if (NoiseAltW > 0)
						asc := Abs(asep - NoiseAltW)
					else if (NoiseFishPrev >= 0)
						asc := Abs(((bmX[ai] + bmX[aj]) // 2) - NoiseFishPrev)
					else
						asc := 0
					if (altBest < 0 or asc < altBest)
						{
						altBest := asc
						altL := bmX[ai]
						altR := bmX[aj]
						}
					}
				aj++
				}
			ai++
			}
		if (altBest < 0)
			{
			NoiseAltN := 0
			NoiseAltW := 0
			}
		else if (NoiseAltW > 0 and Abs((altR - altL) - NoiseAltW) <= 4)
			NoiseAltN := NoiseAltN + 1
		else
			{
			NoiseAltW := altR - altL
			NoiseAltN := 1
			}
		if (NoiseAltN >= 3)
			{
			NoiseWCal := altR - altL
			NoiseWCnt := {}
			NoiseWVote := 0
			NoiseJumpN := 0
			NoiseOscN := 0
			NoiseCoastN := 0
			NoiseAltN := 0
			NoiseAltW := 0
			bdL := altL
			bdR := altR
			bdOK := true
			bdPair := true
			bdFresh := false
			wexp := NoiseWCal
			}
		}
	if (!bdPair and NoiseWCal >= 40 and bmN >= 2)
		{
		rlN := 0
		ri := 1
		while (ri < bmN)
			{
			rj := ri + 1
			while (rj <= bmN)
				{
				rsep := bmX[rj] - bmX[ri]
				if (rsep >= CaptureW * 0.15 and rsep <= CaptureW * 0.45)
					{
					rlN++
					rlL := bmX[ri]
					rlR := bmX[rj]
					}
				rj++
				}
			ri++
			}
		if (rlN = 1 and Abs((rlR - rlL) - NoiseWCal) > wtol and (NoisePrevC < 0 or Abs(((rlL + rlR) // 2) - NoisePrevC) <= CaptureW * 0.3))
			{
			if (NoiseRlW > 0 and Abs((rlR - rlL) - NoiseRlW) <= 3)
				NoiseRlN := NoiseRlN + 1
			else
				{
				NoiseRlW := rlR - rlL
				NoiseRlN := 1
				}
			if (NoiseRlN >= 2)
				{
				NoiseWCal := rlR - rlL
				NoiseWCnt := {}
				NoiseWVote := 0
				NoiseJumpN := 0
				NoiseOscN := 0
				NoiseCoastN := 0
				NoiseRlN := 0
				NoiseRlW := 0
				bdL := rlL
				bdR := rlR
				bdOK := true
				bdPair := true
				bdFresh := false
				wexp := NoiseWCal
				}
			}
		else
			NoiseRlN := 0
		}
	if (!bdOK)
		{
		bi2 := 1
		while (bi2 <= bmN)
			{
			cLx := bmX[bi2]
			cRx := Round(bmX[bi2] + wexp)
			cc := (cLx + cRx) // 2
			scr := bdFresh ? Abs(cc - NoisePrevC) : (arwOK ? Abs(cc - arwC) : 40)
			if (cRx < CaptureW - 3 and !(NoiseFishPrev >= 0 and Abs(cRx - NoiseFishPrev) <= 12) and !NoiseHasMark(bmX, bmN, cRx, wtol))
				scr += CaptureW // 2
			if (NoiseWCal >= 40 and cRx > CaptureW + (CaptureW // 60))
				scr += CaptureW
			if (scr < bdBest)
				{
				bdBest := scr
				bdL := cLx
				bdOK := true
				bdR := cRx
				}
			cRx := bmX[bi2]
			cLx := Round(bmX[bi2] - wexp)
			cc := (cLx + cRx) // 2
			scr := bdFresh ? Abs(cc - NoisePrevC) : (arwOK ? Abs(cc - arwC) : 60)
			if (cLx > 2 and !(NoiseFishPrev >= 0 and Abs(cLx - NoiseFishPrev) <= 12) and !NoiseHasMark(bmX, bmN, cLx, wtol))
				scr += CaptureW // 2
			if (NoiseWCal >= 40 and cLx < -(CaptureW // 60))
				scr += CaptureW
			if (scr < bdBest)
				{
				bdBest := scr
				bdL := cLx
				bdOK := true
				bdR := cRx
				}
			bi2++
			}
		}
	if (!bdOK and arwOK and NoiseWCal >= 40)
		{
		bdL := arwL
		bdOK := true
		bdR := arwR
		}
	if (bdOK and bdFresh and NoiseCoastN = 0)
		{
		ccF := (bdL + bdR) // 2
		if (Abs(ccF - NoisePrevC) > Round(CaptureW * 0.12 * NoiseRate))
			{
			NoiseJumpN := NoiseJumpN + 1
			if (NoiseJumpN < NoiseN8)
				bdOK := false
			else
				NoiseJumpN := 0
			}
		}
	if (bdOK and bdR - bdL >= 40)
		{
		bs := bdL // step
		be := bdR // step
		gotBar := true
		if (bdPair and NoiseWVote < 2)
			{
			if (NoiseWCal < 40)
				NoiseWCal := bdR - bdL
			else if (Abs((bdR - bdL) - NoiseWCal) <= NoiseWCal * 0.10)
				NoiseWCal := (NoiseWCal * 0.90) + ((bdR - bdL) * 0.10)
			}
		}
	if (gotBar and bs >= 0 and bdFresh and NoiseCoastN = 0)
		{
		ccF2 := ((bs + be) * step) // 2
		if (Abs(ccF2 - NoisePrevC) > Round(CaptureW * 0.12 * NoiseRate))
			{
			NoiseJumpN := NoiseJumpN + 1
			if (NoiseJumpN < NoiseN15)
				gotBar := false
			else
				NoiseJumpN := 0
			}
		else
			NoiseJumpN := 0
		}
	if (gotBar and bdFresh and NoisePrevC >= 0)
		{
		ccF3 := ((bs + be) * step) // 2
		dNow := ccF3 - NoisePrevC
		if (NoiseLastD != 0 and (dNow * NoiseLastD) < 0 and Abs(dNow) > Round(CaptureW * 0.02 * NoiseRate) and NoiseOscN < NoiseN6)
			{
			NoiseOscN := NoiseOscN + 1
			oHalf := (be - bs) // 2
			bs := (NoisePrevC // step) - oHalf
			be := (NoisePrevC // step) + oHalf
			}
		else
			{
			NoiseOscN := 0
			NoiseLastD := dNow
			NoiseVelC := ((NoiseVelC * 6) + (dNow * 4)) // 10
			}
		}
	if (gotBar and NoiseWCal >= 40)
		{
		cwid := (be - bs + 1) * step
		if (Abs(cwid - NoiseWCal) > (NoiseWCal // 4))
			gotBar := false
		}
	if (!gotBar)
		{
		if (NoisePrevC >= 0 and NoiseWCal >= 40 and NoiseCoastN < NoiseN6)
			{
			NoiseCoastN := NoiseCoastN + 1
			cstep := NoiseVelC
			cmax := Round(CaptureW * 0.035 * NoiseRate)
			if (cmax < 25)
				cmax := 25
			if (cstep > cmax)
				cstep := cmax
			if (cstep < -cmax)
				cstep := -cmax
			predC := NoisePrevC + cstep
			if (predC < 0)
				predC := 0
			if (predC > CaptureW)
				predC := CaptureW
			bs := Round((predC - (NoiseWCal / 2)) / step)
			be := Round((predC + (NoiseWCal / 2)) / step)
			gotBar := true
			}
		else
			return false
		}
	else
		NoiseCoastN := 0
	NoiseBarL := FishBarLeft + (bs * step)
	NoiseBarW := (be - bs + 1) * step
	NoiseFound := true
	NoisePrevC := ((bs + be) * step) // 2
	NoisePrevT := tnow
	if (Abs(NoisePrevC - NoiseStillX) <= 2)
		NoiseStillC := NoiseStillC + 1
	else
		{
		NoiseStillC := 0
		NoiseStillX := NoisePrevC
		}
	if (NoiseStillC >= NoiseN45)
		{
		NoisePrevT := 0
		NoiseStillC := 0
		}
	fbgr := ToBGR(ColMain(FishColor))
	ftB := (fbgr >> 16) & 0xFF
	ftG := (fbgr >> 8) & 0xFF
	ftR := fbgr & 0xFF
	ftol := FishBarColorTolerance
	if (ftol < 6)
		ftol := 6
	frow := CaptureH // 2
	fneed := (NoiseZOK or NoiseZoneTgt >= 0) ? 3 : 4
	fwmax := Round(CaptureW * 0.028)
	if (fwmax < 8)
		fwmax := 8
	edgeM := Round(CaptureW * 0.016)
	if (edgeM < 10)
		edgeM := 10
	barA := bs * step
	barB := be * step
	nf := 0
	fX := []
	fx2 := 0
	while (fx2 < CaptureW)
		{
		pv := NumGet(pCaptureBits + 0, (frow*CaptureW + fx2)*4, "UInt")
		if ((Abs((pv & 0xFF) - ftB) <= ftol and Abs(((pv >> 8) & 0xFF) - ftG) <= ftol and Abs(((pv >> 16) & 0xFF) - ftR) <= ftol) or (((pv >> 8) & 0xFF) >= 34 and ((pv >> 8) & 0xFF) <= 104 and ((pv >> 16) & 0xFF) <= 52 and (pv & 0xFF) <= 76 and ((pv >> 8) & 0xFF) >= ((pv >> 16) & 0xFF) + 10 and ((pv >> 8) & 0xFF) >= (pv & 0xFF) + 4 and ((((pv >> 16) & 0xFF) + ((pv >> 8) & 0xFF) + (pv & 0xFF)) // 3) >= 14 and ((((pv >> 16) & 0xFF) + ((pv >> 8) & 0xFF) + (pv & 0xFF)) // 3) <= 74))
			{
			fst := fx2
			while (fx2 < CaptureW)
				{
				pv := NumGet(pCaptureBits + 0, (frow*CaptureW + fx2)*4, "UInt")
				if !((Abs((pv & 0xFF) - ftB) <= ftol and Abs(((pv >> 8) & 0xFF) - ftG) <= ftol and Abs(((pv >> 16) & 0xFF) - ftR) <= ftol) or (((pv >> 8) & 0xFF) >= 34 and ((pv >> 8) & 0xFF) <= 104 and ((pv >> 16) & 0xFF) <= 52 and (pv & 0xFF) <= 76 and ((pv >> 8) & 0xFF) >= ((pv >> 16) & 0xFF) + 10 and ((pv >> 8) & 0xFF) >= (pv & 0xFF) + 4 and ((((pv >> 16) & 0xFF) + ((pv >> 8) & 0xFF) + (pv & 0xFF)) // 3) >= 14 and ((((pv >> 16) & 0xFF) + ((pv >> 8) & 0xFF) + (pv & 0xFF)) // 3) <= 74))
					break
				fx2++
				}
			fw := fx2 - fst
			if (fw >= 3 and fw <= fwmax)
				{
				fcx := fst + (fw // 2)
				fhits := 0
				fk := 1
				while (fk <= 5)
					{
					fy := Floor(CaptureH * (fk*2 - 1) / 10)
					if (fy >= CaptureH)
						fy := CaptureH - 1
					pv := NumGet(pCaptureBits + 0, (fy*CaptureW + fcx)*4, "UInt")
					if (NoiseIsCore(pv, ftB, ftG, ftR, ftol))
						fhits++
					fk++
					}
				if (fhits >= fneed and Abs(fcx - barA) > edgeM and Abs(fcx - barB) > edgeM)
					{
					gSum := 0
					gN := 0
					fy := 2
					while (fy < CaptureH - 2)
						{
						v := NumGet(pCaptureBits + 0, (fy*CaptureW + fcx)*4, "UInt")
						gSum += ((v >> 8) & 0xFF)
						gN++
						fy++
						}
					if (gN < 1)
						gN := 1
					ownG := gSum // gN
					maxL := 0
					maxR := 0
					kk := 1
					while (kk <= 4)
						{
						xx := fst - kk
						if (xx < 0)
							xx := 0
						v := NumGet(pCaptureBits + 0, (frow*CaptureW + xx)*4, "UInt")
						gv := (v >> 8) & 0xFF
						if (gv > maxL)
							maxL := gv
						xx := fx2 - 1 + kk
						if (xx > CaptureW - 1)
							xx := CaptureW - 1
						v := NumGet(pCaptureBits + 0, (frow*CaptureW + xx)*4, "UInt")
						gv := (v >> 8) & 0xFF
						if (gv > maxR)
							maxR := gv
						kk++
						}
					if (maxL >= ownG + 80 and maxR >= ownG + 80)
						{
						nf++
						fX[nf] := fcx
						}
					}
				}
			}
		else
			fx2++
		}
	if (NoiseBandT > -99)
		{
		pTop := Max(-17, NoiseBandT - Round(CaptureH * 0.41) + 1)
		pBot := NoiseBandT - 2
		if (pBot - pTop >= 4)
			{
			pr0 := pCaptureBits + (((pTop + pBot) // 2) * CaptureW * 4)
			pr1 := pCaptureBits + ((pTop + 1) * CaptureW * 4)
			pr2 := pCaptureBits + ((pBot - 1) * CaptureW * 4)
			nc := 0
			cX := []
			fk := 1
			while (fk <= nf)
				{
				pv := NumGet(pr0 + 0, fX[fk]*4, "UInt")
				if ((pv & 0xFF) <= 52 and ((pv >> 16) & 0xFF) <= 12 and ((pv >> 8) & 0xFF) >= 40 and ((pv >> 8) & 0xFF) <= 80 and ((pv >> 8) & 0xFF) >= (pv & 0xFF) + 8)
					{
					pv := NumGet(pr1 + 0, fX[fk]*4, "UInt")
					if ((pv & 0xFF) <= 52 and ((pv >> 16) & 0xFF) <= 12 and ((pv >> 8) & 0xFF) >= 40 and ((pv >> 8) & 0xFF) <= 80 and ((pv >> 8) & 0xFF) >= (pv & 0xFF) + 8)
						{
						pv := NumGet(pr2 + 0, fX[fk]*4, "UInt")
						if ((pv & 0xFF) <= 52 and ((pv >> 16) & 0xFF) <= 12 and ((pv >> 8) & 0xFF) >= 40 and ((pv >> 8) & 0xFF) <= 80 and ((pv >> 8) & 0xFF) >= (pv & 0xFF) + 8)
							{
							nc++
							cX[nc] := fX[fk]
							}
						}
					}
				fk++
				}
			if (nc >= 1)
				{
				fX := cX
				nf := nc
				}
			else
				{
				mN := 0
				mX := []
				mx2 := 0
				while (mx2 < CaptureW)
					{
					pv := NumGet(pr0 + 0, mx2*4, "UInt")
					if ((pv & 0xFF) <= 52 and ((pv >> 16) & 0xFF) <= 12 and ((pv >> 8) & 0xFF) >= 40 and ((pv >> 8) & 0xFF) <= 80 and ((pv >> 8) & 0xFF) >= (pv & 0xFF) + 8)
						{
						mst := mx2
						while (mx2 < CaptureW)
							{
							pv := NumGet(pr0 + 0, mx2*4, "UInt")
							if !((pv & 0xFF) <= 52 and ((pv >> 16) & 0xFF) <= 12 and ((pv >> 8) & 0xFF) >= 40 and ((pv >> 8) & 0xFF) <= 80 and ((pv >> 8) & 0xFF) >= (pv & 0xFF) + 8)
								break
							mx2++
							}
						mw := mx2 - mst
						if (mw >= 3 and mw <= Max(8, Round(CaptureW * 0.014)))
							{
							mcx := mst + (mw // 2)
							pv := NumGet(pr1 + 0, mcx*4, "UInt")
							if ((pv & 0xFF) <= 52 and ((pv >> 16) & 0xFF) <= 12 and ((pv >> 8) & 0xFF) >= 40 and ((pv >> 8) & 0xFF) <= 80 and ((pv >> 8) & 0xFF) >= (pv & 0xFF) + 8)
								{
								pv := NumGet(pr2 + 0, mcx*4, "UInt")
								if ((pv & 0xFF) <= 52 and ((pv >> 16) & 0xFF) <= 12 and ((pv >> 8) & 0xFF) >= 40 and ((pv >> 8) & 0xFF) <= 80 and ((pv >> 8) & 0xFF) >= (pv & 0xFF) + 8)
									{
									ownG := (NumGet(pr0 + 0, mcx*4, "UInt") >> 8) & 0xFF
									maxL := 0
									maxR := 0
									kk := 1
									while (kk <= 4)
										{
										xx := Max(0, mst - kk)
										gv := (NumGet(pr0 + 0, xx*4, "UInt") >> 8) & 0xFF
										if (gv > maxL)
											maxL := gv
										xx := Min(CaptureW - 1, mx2 - 1 + kk)
										gv := (NumGet(pr0 + 0, xx*4, "UInt") >> 8) & 0xFF
										if (gv > maxR)
											maxR := gv
										kk++
										}
									if (maxL >= ownG + 80 and maxR >= ownG + 80)
										{
										mN++
										mX[mN] := mcx
										}
									}
								}
							}
						}
					else
						mx2++
					}
				if (mN >= 1)
					{
					fX := mX
					nf := mN
					}
				}
			}
		}
	if (nf < 1)
		{
		if (NoiseFishT > 0 and NoiseFishPrev >= 0 and ((tnow - NoiseFishT) / QpcFreq) < 1.2)
			NoiseFishX := FishBarLeft + NoiseFishPrev
		return true
		}
	fpick := fX[1]
	if (NoiseFishT > 0 and NoiseFishPrev >= 0 and ((tnow - NoiseFishT) / QpcFreq) < 0.35)
		{
		fjmax := Round(CaptureW * 0.10)
		if (fjmax < 100)
			fjmax := 100
		fnear := false
		fk2 := 1
		while (fk2 <= nf)
			{
			if (Abs(fX[fk2] - NoiseFishPrev) <= fjmax)
				fnear := true
			fk2++
			}
		if (!fnear)
			{
			NoiseFishX := FishBarLeft + NoiseFishPrev
			return true
			}
		}
	if (NoiseFishT > 0 and ((tnow - NoiseFishT) / QpcFreq) < 0.6)
		{
		fbestd := 999999
		k := 1
		while (k <= nf)
			{
			fd := Abs(fX[k] - NoiseFishPrev)
			if (fd < fbestd)
				{
				fbestd := fd
				fpick := fX[k]
				}
			k++
			}
		}
	NoiseFishX := FishBarLeft + fpick
	NoiseFishFresh := true
	NoiseFishPrev := fpick
	NoiseFishT := tnow
	return true
}
