
RbFishRow(o, tol, bx, ya, yb, x0, x1) {
	global pCaptureBits, CaptureW, RbFishC, FishBarLeft
	p := pCaptureBits + ya * CaptureW * 4
	q := pCaptureBits + yb * CaptureW * 4
	best := -1, bd := "", rs := -1, re := -1, x := x0
	while (x <= x1 + 1)
		{
		hit := false
		if (x <= x1)
			{
			v := NumGet(p + x * 4, 0, "UInt"), r := (v >> 16) & 255, g := (v >> 8) & 255, b := v & 255
			hit := ((b >= r + 10 and b >= g + 4 and b >= 50 and b <= 170 and Abs(r - g) <= 16) or (r >= bx[1] and r <= bx[2] and g >= bx[3] and g <= bx[4] and b >= bx[5] and b <= bx[6] and ColorListHitPx(o, v, tol)))
			}
		if (hit)
			{
			if (rs < 0 or x - re > 2)
				rs := x
			re := x
			}
		else if (rs >= 0 and x - re > 2)
			{
			if (re - rs >= 1)
				{
				c := (rs + re) // 2
				ok := false
				k := c - 3
				while (k <= c + 3 and !ok)
					{
					if (k >= 0 and k < CaptureW)
						{
						v := NumGet(q + k * 4, 0, "UInt"), r := (v >> 16) & 255, g := (v >> 8) & 255, b := v & 255
						ok := ((b >= r + 10 and b >= g + 4 and b >= 50 and b <= 170 and Abs(r - g) <= 16) or (r >= bx[1] and r <= bx[2] and g >= bx[3] and g <= bx[4] and b >= bx[5] and b <= bx[6] and ColorListHitPx(o, v, tol)))
						}
					k++
					}
				if (ok)
					{
					d := (RbFishC != "" and RbFishC >= 0) ? Abs(FishBarLeft + c - RbFishC) : -(re - rs)
					if (bd = "" or d < bd)
						best := (rs + re) / 2.0, bd := d
					}
				}
			rs := -1
			}
		x++
		}
	return best
}
