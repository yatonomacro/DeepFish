
RbRing(ByRef cx, ByRef cy, ByRef R) {
	global pNoteBits, NoteW, NoteFullH, RbSin, RbCos
	if (!IsObject(RbSin))
		RbSetGeo(cx, cy, R)
	xs := [], ys := []
	Loop, 16
		{
		k := (A_Index - 1) * 45
		s := RbSin[k + 1], c := RbCos[k + 1]
		r := Floor(0.85 * R)
		re := Ceil(1.2 * R)
		hit := -1
		while (r <= re)
			{
			ok := true
			Loop, 2
				{
				x := Round(cx + (r + A_Index - 1) * s), y := Round(cy - (r + A_Index - 1) * c)
				if (x < 0 or y < 0 or x > NoteW - 1 or y > NoteFullH - 1)
					{
					ok := false
					break
					}
				v := NumGet(pNoteBits + (y * NoteW + x) * 4, 0, "UInt")
				if (!((v & 255) <= 18 and ((v >> 8) & 255) <= 18 and ((v >> 16) & 255) <= 18))
					{
					ok := false
					break
					}
				}
			if (ok)
				{
				hit := r - 0.5
				break
				}
			r++
			}
		if (hit > 0)
			xs.Push(hit * s), ys.Push(-hit * c)
		}
	Loop, 2
		{
		n := xs.Length()
		if (n < 10)
			return false
		a11 := 0, a12 := 0, a13 := 0, a22 := 0, a23 := 0, b1 := 0, b2 := 0, b3 := 0
		Loop, %n%
			{
			x := xs[A_Index], y := ys[A_Index], z := -(x * x + y * y)
			a11 += x * x, a12 += x * y, a13 += x, a22 += y * y, a23 += y
			b1 += x * z, b2 += y * z, b3 += z
			}
		det := a11 * (a22 * n - a23 * a23) - a12 * (a12 * n - a23 * a13) + a13 * (a12 * a23 - a22 * a13)
		if (Abs(det) < 1e-9)
			return false
		d1 := b1 * (a22 * n - a23 * a23) - a12 * (b2 * n - a23 * b3) + a13 * (b2 * a23 - a22 * b3)
		d2 := a11 * (b2 * n - b3 * a23) - b1 * (a12 * n - a23 * a13) + a13 * (a12 * b3 - b2 * a13)
		d3 := a11 * (a22 * b3 - a23 * b2) - a12 * (a12 * b3 - b2 * a13) + b1 * (a12 * a23 - a22 * a13)
		D := d1 / det, E := d2 / det, F := d3 / det
		ncx := -D / 2, ncy := -E / 2
		rr := ncx * ncx + ncy * ncy - F
		if (rr <= 0)
			return false
		rin := Sqrt(rr)
		worst := 0, wi := 0
		Loop, %n%
			{
			e := Abs(Sqrt((xs[A_Index] - ncx) ** 2 + (ys[A_Index] - ncy) ** 2) - rin)
			if (e > worst)
				worst := e, wi := A_Index
			}
		if (worst <= 1.5 + 0.01 * rin)
			{
			cx += ncx, cy += ncy, R := rin * 1.017
			return true
			}
		xs.RemoveAt(wi), ys.RemoveAt(wi)
		}
	return false
}

RbNeedle(pred) {
	global pNoteBits, RbTNc, RbTNf1, RbTNf2
	pb := pNoteBits
	wf := []
	any := false
	for i, o in RbTNc
		{
		w := 0
		if (o >= 0)
			{
			v := NumGet(pb + o, 0, "UInt"), b := v & 255, g := (v >> 8) & 255, r := (v >> 16) & 255
			if (b >= 170 and g >= 170 and r >= 170)
				{
				mn := b < g ? b : g
				mn := mn < r ? mn : r
				mx := b > g ? b : g
				mx := mx > r ? mx : r
				if (mx - mn <= 45)
					w := 1, any := true
				}
			}
		wf.Push(w)
		}
	if (!any)
		return -1
	s0 := 0
	Loop, 180
		{
		if (!wf[A_Index])
			{
			s0 := A_Index - 1
			break
			}
		}
	if (wf[s0 + 1])
		return -1
	best := -1, bd := 0, rs := -1, k := 1
	while (k <= 181)
		{
		j := Mod(s0 + k, 180)
		on := k <= 180 and wf[j + 1]
		if (on and rs < 0)
			rs := s0 + k
		else if (!on and rs >= 0)
			{
			ln := s0 + k - rs
			mid := Mod((rs + (ln - 1) / 2.0) * 2.0, 360.0)
			d := pred = "" ? -ln : Abs(RodWrap(mid - pred))
			if (best < 0 or d < bd)
				best := rs, bl := ln, bd := d
			rs := -1
			}
		k++
		}
	if (best < 0 or bl > 8)
		return -1
	lo := best * 4 - 6, hi := (best + bl - 1) * 4 + 6
	sw := 0, sa := 0, f := -1, l := -1, k := lo
	while (k <= hi)
		{
		j := Mod(k, 720)
		j := j < 0 ? j + 720 : j
		c := 0
		for i, tb in [RbTNf1, RbTNf2]
			{
			o := tb[j + 1]
			if (o < 0)
				continue
			v := NumGet(pb + o, 0, "UInt"), b := v & 255, g := (v >> 8) & 255, r := (v >> 16) & 255
			if (b < 170 or g < 170 or r < 170)
				continue
			mn := b < g ? b : g
			mn := mn < r ? mn : r
			mx := b > g ? b : g
			mx := mx > r ? mx : r
			if (mx - mn <= 45)
				c++
			}
		if (c)
			{
			sw += c, sa += c * k
			if (f < 0)
				f := k
			l := k
			}
		k++
		}
	if (sw < 2 or (l - f + 1) * 0.5 > 16)
		return -1
	a := Mod(sa / sw * 0.5, 360.0)
	return a < 0 ? a + 360.0 : a
}
