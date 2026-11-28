
SwTplScore(m, kn, z) {
	global SwTplF, SwTplFBuf
	if (!kn.HasKey("TpCnt"))
		SwTplPrep(m, kn)
	n := kn.TpCnt
	if (n < 16)
		return -9
	sa := kn.TpSumA
	saa := kn.TpSumAA
	best := -9
	if (kn.HasKey("TpPV"))
		{
		VarSetCapacity(sums, 216, 0)
		DllCall(SwTplSumFn(), "Ptr", kn.TpPV, "Ptr", kn.TpPO, "Int", n, "Ptr", &SwTplFBuf + z * 2048, "Ptr", &sums)
		Loop 9
			{
			o := (A_Index - 1) * 24
			sb := NumGet(sums, o, "Double")
			sbb := NumGet(sums, o + 8, "Double")
			sab := NumGet(sums, o + 16, "Double")
			num := sab - sa * sb / n
			den := (saa - sa * sa / n) * (sbb - sb * sb / n)
			if (den <= 0.000001)
				continue
			sc := num / Sqrt(den)
			if (sc > best)
				best := sc
			}
		return best
		}
	cv := kn.TpVals
	base := z * 256 + 1
	Loop 9
		{
		of := kn.TpOffs[A_Index]
		sb := 0
		sbb := 0
		sab := 0
		Loop % n
			{
			vb := SwTplF[base + of[A_Index]]
			va := cv[A_Index]
			sb := sb + vb
			sbb := sbb + vb * vb
			sab := sab + va * vb
			}
		num := sab - sa * sb / n
		den := (saa - sa * sa / n) * (sbb - sb * sb / n)
		if (den <= 0.000001)
			continue
		sc := num / Sqrt(den)
		if (sc > best)
			best := sc
		}
	return best
}

SwTplPrep(m, kn) {
	cv := []
	cj := []
	ci := []
	n := 0
	sa := 0
	saa := 0
	Loop 16
		{
		j := A_Index - 1
		Loop 16
			{
			i := A_Index - 1
			if (!kn[j * 16 + i + 1])
				continue
			va := m[j * 16 + i + 1]
			n++
			sa := sa + va
			saa := saa + va * va
			cv.Push(va)
			cj.Push(j)
			ci.Push(i)
			}
		}
	kn.TpCnt := n
	kn.TpSumA := sa
	kn.TpSumAA := saa
	if (SwTplSumFn())
		{
		kn.SetCapacity("TpBV", n * 8 + 8)
		kn.SetCapacity("TpBO", 9 * n * 4 + 8)
		pv := kn.GetAddress("TpBV")
		po := kn.GetAddress("TpBO")
		Loop % n
			NumPut(cv[A_Index], pv + (A_Index - 1) * 8, 0, "Double")
		q := 0
		Loop 3
			{
			dx := A_Index - 2
			Loop 3
				{
				dy := A_Index - 2
				Loop % n
					{
					NumPut(Mod(cj[A_Index] - dy + 16, 16) * 16 + Mod(ci[A_Index] - dx + 16, 16), po + q * 4, 0, "Int")
					q++
					}
				}
			}
		kn.TpPV := pv
		kn.TpPO := po
		return
		}
	of := []
	Loop 3
		{
		dx := A_Index - 2
		Loop 3
			{
			dy := A_Index - 2
			o := []
			Loop % n
				o.Push(Mod(cj[A_Index] - dy + 16, 16) * 16 + Mod(ci[A_Index] - dx + 16, 16))
			of.Push(o)
			}
		}
	kn.TpVals := cv
	kn.TpOffs := of
}

SwTplSumFn() {
	static pFn := "", Hex := "534C8B5424304531DB4183FB097D5B660F57C0660F57C9660F57D231C04439C07D2E48631A4883C204F2410F101CD9F20F1024C1F20F58C3660F28EBF20F59EBF20F58CDF20F59E3F20F58D4FFC0EBCDF2410F1102F2410F114A08F2410F1152104983C21841FFC3EB9F5BC3"
	if (pFn != "")
		return pFn
	pFn := 0
	if (A_PtrSize != 8)
		return 0
	n := StrLen(Hex) // 2
	p := DllCall("VirtualAlloc", "Ptr", 0, "Ptr", n, "UInt", 0x3000, "UInt", 0x04, "Ptr")
	if (!p)
		return 0
	Loop, %n%
		NumPut("0x" . SubStr(Hex, 2 * A_Index - 1, 2), p + 0, A_Index - 1, "UChar")
	if (!DllCall("VirtualProtect", "Ptr", p, "Ptr", n, "UInt", 0x20, "UIntP", oldProt))
		{
		DllCall("VirtualFree", "Ptr", p, "Ptr", 0, "UInt", 0x8000)
		return 0
		}
	tn := 20
	VarSetCapacity(tv, tn * 8, 0)
	VarSetCapacity(tofs, 9 * tn * 4, 0)
	VarSetCapacity(ttpl, 256 * 8, 0)
	VarSetCapacity(tout, 216, 0)
	Loop 256
		NumPut(Mod((A_Index - 1) * 13, 255) / 255.0, ttpl, (A_Index - 1) * 8, "Double")
	Loop % tn
		NumPut(Mod((A_Index - 1) * 7, 5) / 4.0, tv, (A_Index - 1) * 8, "Double")
	Loop % 9 * tn
		NumPut(Mod((A_Index - 1) * 37 + 11, 256), tofs, (A_Index - 1) * 4, "Int")
	DllCall(p, "Ptr", &tv, "Ptr", &tofs, "Int", tn, "Ptr", &ttpl, "Ptr", &tout)
	Loop 9
		{
		s := A_Index - 1
		sb := 0
		sbb := 0
		sab := 0
		Loop % tn
			{
			c := A_Index - 1
			vb := NumGet(ttpl, NumGet(tofs, (s * tn + c) * 4, "Int") * 8, "Double")
			va := NumGet(tv, c * 8, "Double")
			sb := sb + vb
			sbb := sbb + vb * vb
			sab := sab + va * vb
			}
		if (NumGet(tout, s * 24, "Double") != sb or NumGet(tout, s * 24 + 8, "Double") != sbb or NumGet(tout, s * 24 + 16, "Double") != sab)
			{
			DllCall("VirtualFree", "Ptr", p, "Ptr", 0, "UInt", 0x8000)
			return 0
			}
		}
	pFn := p
	return pFn
}
