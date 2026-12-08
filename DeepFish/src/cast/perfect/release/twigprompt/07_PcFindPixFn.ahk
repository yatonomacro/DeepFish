
PcFindPixFn() {
	static pFn := "", Hex := "5356575531C04889CE4D63C039D00F8D180100000FB61E0FB66E010FB67E024189DA452B11790341F7DA453B510C0F8F310000004189EA452B5104790341F7DA453B510C0F8F1B0000004189FA452B5108790341F7DA453B510C0F8F05000000E9A2000000458B51104183FA010F852E00000083FD500F8E9B0000004189EA4129FA4183FA160F8E8B0000004189EA4129DA4183FA160F8E7B000000E9660000004183FA020F856C00000081FFC80000000F8E6000000081FDC80000000F8E5400000081FBC80000000F8E480000004189DA4189DB4439D57E034189EA4439DD7D034189EB4439D77E034189FA4439DF7D034189FB4529DA4183FA200F8D15000000E90000000041837914000F841F000000E90B00000041837914000F850F000000FFC04C01C6E9E0FEFFFFB8FFFFFFFF5D5F5E5BC3"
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
	tw := 240
	VarSetCapacity(tBits, tw * 4, 0)
	seed := 4242
	Loop, %tw%
		{
		seed := Mod(seed * 1103515245 + 12345, 2147483648)
		v := (seed >> 8) & 0xFFFFFF
		m := Mod(A_Index, 23)
		if (m = 3)
			v := 0x61AC4A
		else if (m = 9)
			v := 0xF8FCFF
		else if (m = 14)
			v := 0x30C030
		else if (m = 19)
			v := 0xE0FFE0
		NumPut(v, tBits, (A_Index - 1) * 4, "UInt")
		}
	VarSetCapacity(prm, 24, 0)
	same := true
	sawHit := false
	sawMiss := false
	for i, pt in [[0x4A,0xAC,0x61,20,1,0], [0x4A,0xAC,0x61,20,1,1], [0xF3,0xFE,0xFF,25,2,0], [0xF3,0xFE,0xFF,25,2,1], [0x4A,0xAC,0x61,5,0,0], [0x10,0x20,0x30,0,0,0]]
		{
		Loop, 6
			NumPut(pt[A_Index], prm, (A_Index - 1) * 4, "Int")
		for j, S in [[0, 4], [tw - 1, -4], [5, 12]]
			{
			Loop, 8
				{
				st := S[1] + ((S[2] > 0) ? (A_Index - 1) * 5 : -(A_Index - 1) * 5)
				c := (S[2] > 0) ? ((tw - 1 - st) // (S[2] // 4) + 1) : (st + 1)
				a := DllCall(p, "Ptr", &tBits + st * 4, "Int", c, "Int", S[2], "Ptr", &prm, "Int")
				b := PcFindPixAhk(&tBits + st * 4, c, S[2], pt[1], pt[2], pt[3], pt[4], pt[5], pt[6])
				if (a != b)
					same := false
				if (a >= 0)
					sawHit := true
				else
					sawMiss := true
				}
			}
		}
	if (!same or !sawHit or !sawMiss)
		{
		DllCall("VirtualFree", "Ptr", p, "Ptr", 0, "UInt", 0x8000)
		return 0
		}
	pFn := p
	return pFn
}
