
NoiseIsCore(pv, cB, cG, cR, ctol) {
	vb := pv & 0xFF
	vg := (pv >> 8) & 0xFF
	vr := (pv >> 16) & 0xFF
	if (Abs(vb - cB) <= ctol and Abs(vg - cG) <= ctol and Abs(vr - cR) <= ctol)
		return true
	if (vg < 34 or vg > 104)
		return false
	if (vr > 52 or vb > 76)
		return false
	if (vg < vr + 10 or vg < vb + 4)
		return false
	vl := (vr + vg + vb) // 3
	if (vl < 14 or vl > 74)
		return false
	return true
}

NfNow() {
	global NfFakeT, QpcFreq
	if (NfFakeT)
		return NfFakeT
	DllCall("QueryPerformanceCounter", "Int64*", t)
	return t
}

NfLoadBlob(hex) {
	if (A_PtrSize != 8)
		return 0
	n := StrLen(hex) // 2
	p := DllCall("VirtualAlloc", "Ptr", 0, "Ptr", n, "UInt", 0x3000, "UInt", 0x04, "Ptr")
	if (!p)
		return 0
	Loop, %n%
		NumPut("0x" . SubStr(hex, 2 * A_Index - 1, 2), p + 0, A_Index - 1, "UChar")
	if (!DllCall("VirtualProtect", "Ptr", p, "Ptr", n, "UInt", 0x20, "UIntP", oldProt))
		{
		DllCall("VirtualFree", "Ptr", p, "Ptr", 0, "UInt", 0x8000)
		return 0
		}
	return p
}

NfNativeInit() {
	global NfNativeReady, pNfDiffRow, pNfIconHist
	static NfDiffHex := "5356575541544155415641574889CE4889D7418B5904498B691031C04531DB41BCFFFFFFFF41BDFFFFFFFF4439C00F8DAE000000440FB636440FB63F4529FE4585F6790341F7DE4589F2440FB67601440FB67F014529FE4585F6790341F7DE4501F2440FB67602440FB67F024529FE4585F6790341F7DE4501F241D1E34183E30F453B117E044183CB014589DF4183E7014589DE41D1EE4183E6014501F74589DE41C1EE024183E6014501F74589DE41C1EE034183E6014501F74183FF037C154183FC007D0C4189C44183EC0379034531E44189C5FFC04801DE4801DFE949FFFFFF4183FC000F8C8C0000004489E0480FAFC34889CE4801C64889D74801C74531D24531DB31D24489E04439E80F8F48000000440FB636440FB67E010FB64E024501F34501FB4101CB4439F17D034489F14129CF4501FA440FB6374401F2440FB677014401F2440FB677024401F2FFC04801DE4801DFE9AFFFFFFF4489650044896D044489550844895D0C895510B801000000E90200000031C0415F415E415D415C5D5F5E5BC3"
	static NfIconHex := "535657554154415541564157418B19418B69044531ED4183FD030F8DE8000000498B41104589EF440FAFFA41C1E7024889C74C01FF4989FA4189D7456BFF0C4D01FA4531F6453B710C0F8DB10000004489E8410FAF410C4401F0410341080FAFC2C1E0024889CE4801C64531DB41BCFFFFFFFF4139D30F8D5B0000000FB60639D87C200FB6460139D87C180FB6460239D87C104283049F014183FC007D2D4589DCEB284183FC007C224489D84429E039E87C124589E74539DF7D0A438304BA0141FFC7EBF141BCFFFFFFFF41FFC34883C604E99CFFFFFF4183FC007C1B89D04429E039E87C124589E74139D77D0A438304BA0141FFC7EBF141FFC6E945FFFFFF41FFC5E90EFFFFFF415F415E415D415C5D5F5E5BC3"
	if (NfNativeReady)
		return
	NfNativeReady := true
	pNfDiffRow := 0
	pNfIconHist := 0
	p1 := NfLoadBlob(NfDiffHex)
	p2 := NfLoadBlob(NfIconHex)
	VarSetCapacity(prm, 24, 0)
	VarSetCapacity(c1, 40 * 8, 0)
	VarSetCapacity(r1, 40 * 8, 0)
	Loop, 40
		{
		v := Mod(A_Index * 7, 200)
		o := (A_Index - 1) * 8
		NumPut(v, c1, o, "UChar"), NumPut(v + 3, c1, o + 1, "UChar"), NumPut(v + 1, c1, o + 2, "UChar")
		NumPut(v, r1, o, "UChar"), NumPut(v + 3, r1, o + 1, "UChar"), NumPut(v + 1, r1, o + 2, "UChar")
		if (A_Index >= 11 and A_Index <= 20)
			NumPut(v + 90, r1, o, "UChar")
		}
	VarSetCapacity(o1, 24, 0)
	VarSetCapacity(o2, 24, 0)
	NumPut(36, prm, 0, "Int"), NumPut(8, prm, 4, "Int")
	NumPut(&o1, prm, 16, "Int64")
	rvN := p1 ? DllCall(p1, "Ptr", &c1, "Ptr", &r1, "Int", 40, "Ptr", &prm, "Int") : -9
	NumPut(&o2, prm, 16, "Int64")
	rvA := NfDiffRowAhk(&c1, &r1, 40, &prm)
	ok1 := (p1 != 0 and rvN = rvA and rvA = 1)
	Loop, 5
		if (NumGet(o1, (A_Index - 1) * 4, "Int") != NumGet(o2, (A_Index - 1) * 4, "Int"))
			ok1 := false
	if (ok1)
		pNfDiffRow := p1
	w := 30
	h := 12
	VarSetCapacity(img, w * h * 4, 0)
	Loop, % w * h
		{
		x := Mod(A_Index - 1, w)
		y := (A_Index - 1) // w
		v := ((x >= 8 and x <= 18 and y >= 3 and y <= 9) or (x = 24 and y >= 2)) ? 230 : 40
		o := (A_Index - 1) * 4
		NumPut(v, img, o, "UChar"), NumPut(v, img, o + 1, "UChar"), NumPut(v, img, o + 2, "UChar")
		}
	VarSetCapacity(h1, w * 6 * 4, 0)
	VarSetCapacity(h2, w * 6 * 4, 0)
	NumPut(200, prm, 0, "Int"), NumPut(5, prm, 4, "Int"), NumPut(3, prm, 8, "Int"), NumPut(3, prm, 12, "Int")
	NumPut(&h1, prm, 16, "Int64")
	if (p2)
		DllCall(p2, "Ptr", &img, "Int", w, "Int", h, "Ptr", &prm)
	NumPut(&h2, prm, 16, "Int64")
	NfIconHistAhk(&img, w, h, &prm)
	ok2 := (p2 != 0 and NumGet(h2, 12 * 4, "Int") = 3 and NumGet(h2, (3 * w + 12) * 4, "Int") = 3 and NumGet(h2, (3 * w + 24) * 4, "Int") = 0)
	Loop, % w * 6
		if (NumGet(h1, (A_Index - 1) * 4, "Int") != NumGet(h2, (A_Index - 1) * 4, "Int"))
			ok2 := false
	if (ok2)
		pNfIconHist := p2
}

NfDiffRowAhk(pCur, pRef, n, pPrm) {
	T := NumGet(pPrm + 0, 0, "Int")
	step := NumGet(pPrm + 0, 4, "Int")
	pOut := NumGet(pPrm + 0, 16, "Int64")
	sr := 0
	first := -1
	last := -1
	i := 0
	while (i < n)
		{
		o := i * step
		d := Abs(NumGet(pCur + 0, o, "UChar") - NumGet(pRef + 0, o, "UChar")) + Abs(NumGet(pCur + 0, o + 1, "UChar") - NumGet(pRef + 0, o + 1, "UChar")) + Abs(NumGet(pCur + 0, o + 2, "UChar") - NumGet(pRef + 0, o + 2, "UChar"))
		sr := ((sr << 1) & 0xF) | ((d > T) ? 1 : 0)
		if (((sr & 1) + ((sr >> 1) & 1) + ((sr >> 2) & 1) + ((sr >> 3) & 1)) >= 3)
			{
			if (first < 0)
				first := (i >= 3) ? (i - 3) : 0
			last := i
			}
		i++
		}
	if (first < 0)
		return 0
	tint := 0
	sl := 0
	slr := 0
	j := first
	while (j <= last)
		{
		o := j * step
		cb := NumGet(pCur + 0, o, "UChar"), cg := NumGet(pCur + 0, o + 1, "UChar"), cr := NumGet(pCur + 0, o + 2, "UChar")
		tint += cg - ((cb > cr) ? cb : cr)
		sl += cb + cg + cr
		slr += NumGet(pRef + 0, o, "UChar") + NumGet(pRef + 0, o + 1, "UChar") + NumGet(pRef + 0, o + 2, "UChar")
		j++
		}
	NumPut(first, pOut + 0, 0, "Int"), NumPut(last, pOut + 0, 4, "Int"), NumPut(tint, pOut + 0, 8, "Int"), NumPut(sl, pOut + 0, 12, "Int"), NumPut(slr, pOut + 0, 16, "Int")
	return 1
}
