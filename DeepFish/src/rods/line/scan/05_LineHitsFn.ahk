
LineHitsFn() {
	static pFn := "", Hex := "53565755415431C04531D24189D349C1E3024539C20F8D5B000000498BF2490FAFF34801CE0FB61E0FB67E0101FB0FB67E0201FBBF0100000039D77D310FB62CBE440FB664BE014401E5440FB664BE024401E54189EC4129DC790341F7DC4183FC367E0441FF04B989EBFFC7EBCBFFC04183C203EB9C415C5D5F5E5BC3"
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
	tw := 157, th := 23
	VarSetCapacity(tBits, tw * th * 4, 0)
	seed := 12345
	Loop, % tw * th
		{
		seed := Mod(seed * 1103515245 + 12345, 2147483648)
		v := (seed >> 8) & 0xFFFFFFFF
		if (Mod(A_Index, 7) < 3)
			v := v & 0x3F3F3F3F
		NumPut(v, tBits, (A_Index - 1) * 4, "UInt")
		}
	VarSetCapacity(hA, tw * 4, 0)
	VarSetCapacity(hB, tw * 4, 0)
	rA := LineHitsAhk(&tBits, tw, th, &hA)
	rB := DllCall(p, "Ptr", &tBits, "Int", tw, "Int", th, "Ptr", &hB, "Int")
	same := (rA = rB)
	anyHit := false
	Loop, %tw%
		{
		a := NumGet(hA, (A_Index - 1) * 4, "UInt")
		if (a != NumGet(hB, (A_Index - 1) * 4, "UInt"))
			same := false
		if (a)
			anyHit := true
		}
	if (!same or !anyHit)
		{
		DllCall("VirtualFree", "Ptr", p, "Ptr", 0, "UInt", 0x8000)
		return 0
		}
	pFn := p
	return pFn
}

PinionScan() {
	global pCaptureBits, CaptureW, CaptureH, FishBarLeft, BarScanRow
	global FishColor, FishBarColorTolerance, NoteColor, NoteColorTolerance
	global PinFishX, PinNoteX, PinFound
	PinFishX := -1
	PinNoteX := -1
	PinFound := false
	row := BarScanRow
	if (row < 0 or row >= CaptureH)
		row := CaptureH // 2
	rowOff := row * CaptureW * 4

	fb := ToBGR(ColMain(FishColor))
	fB := (fb >> 16) & 0xFF
	fG := (fb >> 8) & 0xFF
	fR := fb & 0xFF
	ftol := FishBarColorTolerance
	if (ftol < 4)
		ftol := 4

	nb := ToBGR(NoteColor)
	nB := (nb >> 16) & 0xFF
	nG := (nb >> 8) & 0xFF
	nR := nb & 0xFF
	ntol := NoteColorTolerance
	if (ntol < 4)
		ntol := 4

	bestW := 0
	fRunS := -1
	fRunE := -1
	nRunS := -1
	nRunE := -1
	x := 0
	while (x <= CaptureW)
		{
		isF := false
		isN := false
		if (x < CaptureW)
			{
			px := NumGet(pCaptureBits + 0, rowOff + (x*4), "UInt")
			b := px & 0xFF
			g := (px >> 8) & 0xFF
			r := (px >> 16) & 0xFF
			isF := (Abs(b - fB) <= ftol and Abs(g - fG) <= ftol and Abs(r - fR) <= ftol)
			isN := (Abs(b - nB) <= ntol and Abs(g - nG) <= ntol and Abs(r - nR) <= ntol)
			}
		if (isF)
			{
			if (fRunS < 0)
				fRunS := x
			fRunE := x
			}
		else if (fRunS >= 0)
			{
			w := fRunE - fRunS + 1
			if (w >= 3 and w <= 25 and w > bestW)
				{
				bestW := w
				PinFishX := FishBarLeft + ((fRunS + fRunE) / 2)
				}
			fRunS := -1
			}
		if (isN)
			{
			if (nRunS < 0)
				nRunS := x
			nRunE := x
			}
		else if (nRunS >= 0)
			{
			w := nRunE - nRunS + 1
			if (w >= 2 and w <= 10 and PinNoteX < 0)
				PinNoteX := FishBarLeft + ((nRunS + nRunE) / 2)
			nRunS := -1
			}
		x++
		}
	PinFound := (PinFishX >= 0)
	return PinFound
}
