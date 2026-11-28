
NfClassify(slot, ref, n, R, cxs, ByRef strong) {
	global NfRing, NfRowBytes, NfKS, pNfDiffRow, NfPrm, NfOut, NfWhy, NfPrmBuf, NfOutBuf
	strong := false
	if (!NfPrm)
		{
		VarSetCapacity(NfPrmBuf, 24, 0)
		VarSetCapacity(NfOutBuf, 24, 0)
		NfPrm := &NfPrmBuf
		NfOut := &NfOutBuf
		}
	NumPut(36, NfPrm + 0, 0, "Int"), NumPut(8, NfPrm + 0, 4, "Int"), NumPut(NfOut, NfPrm + 0, 16, "Int64")
	w := []
	fl := []
	fr := []
	gchg := 0
	tint := 0
	sl := 0
	slr := 0
	cnt := 0
	mA := Round((cxs - 1.2 * R) / 2)
	mB := Round((cxs + 1.2 * R) / 2)
	lA := 0
	lB := Round((cxs - 1.25 * R) / 2)
	rA := Round((cxs + 1.25 * R) / 2)
	rB := n - 1
	if (mA < 0)
		mA := 0
	if (mB > n - 1)
		mB := n - 1
	if (lB < 4 or rB - rA < 4 or mB - mA < 20)
		return ""
	k := 0
	while (k < 11)
		{
		pc := &NfRing + ((slot * 11 + k) * NfRowBytes)
		pr := &NfRing + ((ref * 11 + k) * NfRowBytes)
		for mi, mo in [lA, rA]
			{
			mn := (mo = lA) ? (lB - lA + 1) : (rB - rA + 1)
			if (pNfDiffRow)
				rv := DllCall(pNfDiffRow, "Ptr", pc + mo * 8, "Ptr", pr + mo * 8, "Int", mn, "Ptr", NfPrm, "Int")
			else
				rv := NfDiffRowAhk(pc + mo * 8, pr + mo * 8, mn, NfPrm)
			if (rv and NumGet(NfOut + 0, 4, "Int") - NumGet(NfOut + 0, 0, "Int") >= 4)
				{
				gchg := gchg + 1
				break
				}
			}
		if (pNfDiffRow)
			rv := DllCall(pNfDiffRow, "Ptr", pc + mA * 8, "Ptr", pr + mA * 8, "Int", mB - mA + 1, "Ptr", NfPrm, "Int")
		else
			rv := NfDiffRowAhk(pc + mA * 8, pr + mA * 8, mB - mA + 1, NfPrm)
		if (rv)
			{
			a := mA + NumGet(NfOut + 0, 0, "Int")
			b := mA + NumGet(NfOut + 0, 4, "Int")
			w[k + 1] := (b - a) * 2 / R
			fl[k + 1] := a
			fr[k + 1] := b
			tint += NumGet(NfOut + 0, 8, "Int")
			sl += NumGet(NfOut + 0, 12, "Int")
			slr += NumGet(NfOut + 0, 16, "Int")
			cnt += b - a + 1
			}
		else
			{
			w[k + 1] := 0
			fl[k + 1] := -1
			fr[k + 1] := -1
			}
		k++
		}
	if (cnt < 1)
		return ""
	if (gchg >= 5)
		{
		if ((sl - slr) / (cnt * 3) > -6)
			return ""
		tok := 0
		bok := 0
		Loop, 3
			{
			if (w[A_Index] <= 1.5)
				tok += 1
			if (w[A_Index + 8] >= 1.9 and w[A_Index + 8] <= 2.3)
				bok += 1
			}
		if (tok < 2 or bok < 2)
			return ""
		}
	shape := NfShape(w)
	gm := tint / cnt
	dl := (sl - slr) / (cnt * 3)
	if (shape = "" and gm >= 40)
		{
		gok := 0
		for i, v in [w[4], w[5], w[6], w[7], w[8]]
			if (v >= 1.5 and v <= 2.4)
				gok := gok + 1
		if (gok >= 3)
			shape := "CIR"
		}
	if (shape = "")
		return ""
	kind := ""
	if (shape = "CIR" and gm >= 25)
		{
		kind := "GREEN"
		strong := (gm >= 45)
		}
	else if (shape = "SQ" and dl >= 10)
		{
		kind := "WHITE"
		strong := (dl >= 20)
		}
	else if (shape = "TRI" and dl <= -6)
		{
		kind := "BLACK"
		strong := (dl <= -15)
		}
	if (kind = "")
		return ""
	if (gchg >= 5)
		{
		if (kind != "BLACK")
			{
			strong := false
			return ""
			}
		gext := 0
		k := 0
		while (k < 11)
			{
			pc := &NfRing + ((slot * 11 + k) * NfRowBytes)
			pr := &NfRing + ((ref * 11 + k) * NfRowBytes)
			for mi, mo in [lA, rA]
				{
				mn := (mo = lA) ? (lB - lA + 1) : (rB - rA + 1)
				if (pNfDiffRow)
					rv := DllCall(pNfDiffRow, "Ptr", pc + mo * 8, "Ptr", pr + mo * 8, "Int", mn, "Ptr", NfPrm, "Int")
				else
					rv := NfDiffRowAhk(pc + mo * 8, pr + mo * 8, mn, NfPrm)
				if (rv and (NumGet(NfOut + 0, 4, "Int") - NumGet(NfOut + 0, 0, "Int") + 1) * 2 >= mn)
					{
					gext := gext + 1
					break
					}
				}
			k++
			}
		if (gext >= 5)
			{
			strong := false
			return ""
			}
		}
	if (kind = "BLACK")
		{
		dk := 0
		tot := 0
		for i, yv in [-0.2, 0.0, 0.2, 0.4, 0.6]
			{
			hw := 0.40 + 0.6 * yv
			pc := &NfRing + ((slot * 11 + i + 3) * NfRowBytes)
			pr := &NfRing + ((ref * 11 + i + 3) * NfRowBytes)
			for j2, sg in [-1, 1]
				{
				ja := Round((cxs + sg * 0.2 * R) / 2)
				jb := Round((cxs + sg * hw * R) / 2)
				j := (ja < jb) ? ja : jb
				je := (ja < jb) ? jb : ja
				while (j <= je)
					{
					o := j * 8
					sc := NumGet(pc + 0, o, "UChar") + NumGet(pc + 0, o + 1, "UChar") + NumGet(pc + 0, o + 2, "UChar")
					sr := NumGet(pr + 0, o, "UChar") + NumGet(pr + 0, o + 1, "UChar") + NumGet(pr + 0, o + 2, "UChar")
					tot += 1
					if (sr - sc >= 36 and sc * 5 <= sr * 4)
						dk += 1
					j += 2
					}
				}
			}
		if (tot < 1 or dk * 10 < tot * 6)
			{
			strong := false
			return ""
			}
		}
	okr := 0
	k := 0
	while (k < 11)
		{
		a := fl[k + 1]
		b := fr[k + 1]
		if (a >= 0 and b - a >= 4)
			{
			pc := &NfRing + ((slot * 11 + k) * NfRowBytes)
			firstHit := -1
			lastHit := -1
			j := a
			while (j <= b)
				{
				o := j * 8
				pb := NumGet(pc + 0, o, "UChar"), pg := NumGet(pc + 0, o + 1, "UChar"), prr := NumGet(pc + 0, o + 2, "UChar")
				mx := (pb > pg) ? pb : pg
				if (prr > mx)
					mx := prr
				mn := (pb < pg) ? pb : pg
				if (prr < mn)
					mn := prr
				if (kind = "BLACK")
					hit := (mx <= 95)
				else if (kind = "WHITE")
					hit := (mn >= 200 and mx - mn <= 40)
				else
					hit := (pg >= 150 and pg - ((pb > prr) ? pb : prr) >= 50)
				if (hit)
					{
					if (firstHit < 0)
						firstHit := j
					lastHit := j
					}
				j++
				}
			if (firstHit >= 0 and (firstHit - a) <= 0.35 * (b - a) and (b - lastHit) <= 0.35 * (b - a))
				okr := okr + 1
			}
		k++
		}
	if (okr < 5)
		{
		strong := false
		return ""
		}
	NfWhy := shape . " g" . Round(gm) . " dL" . Round(dl)
	return kind
}
