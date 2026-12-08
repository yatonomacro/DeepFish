
NfPx(x, y) {
	global pNoteBits, NoteW, NoteH
	xx := Round(x)
	yy := Round(y)
	if (xx < 0)
		xx := 0
	if (xx > NoteW - 1)
		xx := NoteW - 1
	if (yy < 0)
		yy := 0
	if (yy > NoteH - 1)
		yy := NoteH - 1
	return NumGet(pNoteBits + 0, ((yy * NoteW) + xx) * 4, "UInt")
}

NfLum(x, y) {
	v := NfPx(x, y)
	return ((v & 0xFF) + ((v >> 8) & 0xFF) + ((v >> 16) & 0xFF)) / 3
}

NfIsGreen(x, y) {
	v := NfPx(x, y)
	pb := v & 0xFF, pg := (v >> 8) & 0xFF, pr := (v >> 16) & 0xFF
	return (pg >= 110 and pg - pr >= 60 and pg - pb >= 15) ? 1 : 0
}

NfBuildPts(R) {
	global NfSP, NfSPR
	NfSPR := R
	NfSP := {disc: [], edge: [], sq: [], sqo: [], tri: [], side: [], corn: [], tout: [], glyph: []}
	yy := -0.8
	while (yy <= 0.81)
		{
		xx := -0.8
		while (xx <= 0.81)
			{
			if (xx * xx + yy * yy <= 0.7225 and Abs(xx) > 0.12)
				NfSP.disc.Push([xx * R, yy * R])
			xx += 0.2
			}
		yy += 0.2
		}
	a := 0
	while (a < 8)
		{
		NfSP.edge.Push([1.12 * R * Cos(a * 0.7853981634), 1.12 * R * Sin(a * 0.7853981634)])
		a++
		}
	yy := -0.75
	while (yy <= 0.76)
		{
		xx := -0.75
		while (xx <= 0.76)
			{
			if (Abs(xx) > 0.15)
				NfSP.sq.Push([xx * R, yy * R])
			xx += 0.25
			}
		yy += 0.25
		}
	v := -0.9
	while (v <= 0.91)
		{
		NfSP.sqo.Push([-1.25 * R, v * R]), NfSP.sqo.Push([1.25 * R, v * R]), NfSP.sqo.Push([v * R, -1.25 * R]), NfSP.sqo.Push([v * R, 1.25 * R])
		v += 0.3
		}
	yy := -0.5
	while (yy <= 0.81)
		{
		hw := 0.65 + 0.5 * yy
		if (hw < 0.05)
			hw := 0.05
		xx := -1.0
		while (xx <= 1.01)
			{
			if (Abs(xx) <= hw - 0.2 and Abs(xx) > 0.15)
				NfSP.tri.Push([xx * R, yy * R])
			xx += 0.2
			}
		yy += 0.2
		}
	for i, yv in [-0.6, -0.35, -0.1]
		{
		hw := 0.65 + 0.5 * yv
		NfSP.side.Push([-(hw + 0.25) * R, yv * R]), NfSP.side.Push([(hw + 0.25) * R, yv * R])
		}
	NfSP.corn := [[-0.65 * R, 0.55 * R], [0.65 * R, 0.55 * R], [-0.45 * R, 0.7 * R], [0.45 * R, 0.7 * R]]
	NfSP.glyph := [[0, -0.40 * R], [0, -0.25 * R], [0, -0.10 * R], [0, 0.05 * R], [0, 0.20 * R], [0, 0.50 * R]
		, [-0.05 * R, -0.20 * R], [0.05 * R, -0.20 * R], [-0.05 * R, 0.10 * R], [0.05 * R, 0.10 * R]]
	NfSP.tout := [[-0.8 * R, -0.85 * R], [0.8 * R, -0.85 * R], [-1.1 * R, -0.5 * R], [1.1 * R, -0.5 * R], [-1.25 * R, 0], [1.25 * R, 0], [-0.45 * R, -1.05 * R], [0.45 * R, -1.05 * R]]
}
