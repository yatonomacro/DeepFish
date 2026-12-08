
LullScan() {
	global LullFrames, LullCalN, LullR, LullBg, LullSecN, LullSecA, LullSecB
	global LullArmA, LullClrT, LullActive, LullHitSec
	global LullArmDelta, LullTrigPct, LullClearMs, LullRadiusPct, CaptureW
	LullHitSec := 0
	probe := (LullR > 0) ? LullR : Round(CaptureW * LullRadiusPct / 100)
	v := LullRing(probe)
	vmn := 999
	vmx := -1
	d := 180
	while (d <= 360)
		{
		if (v[d] != "" and v[d] >= 0)
			{
			if (v[d] < vmn)
				vmn := v[d]
			if (v[d] > vmx)
				vmx := v[d]
			}
		d := d + 2
		}
	if (vmx < 0 or vmx < 120)
		{
		LullActive := false
		return false
		}
	LullActive := true
	LullFrames := LullFrames + 1
	if (LullR <= 0)
		{
		LullCalStep()
		if (LullCalN >= 26)
			{
			LullPickRadius()
			LullFindSectors()
			}
		return false
		}
	dv := LullArmDelta
	if (dv < 15)
		dv := 15
	if (dv > 200)
		dv := 200
	tp := LullTrigPct
	if (tp < 3)
		tp := 3
	if (tp > 90)
		tp := 90
	cm := LullClearMs
	if (cm < 20)
		cm := 20
	if (cm > 2000)
		cm := 2000
	now := A_TickCount
	hit := false
	i := 1
	while (i <= LullSecN)
		{
		ka := LullSecA[i]
		dk := 0
		n := 0
		d := ka
		while (d <= LullSecB[i])
			{
			if (v[d] != "" and v[d] >= 0 and LullBg[d] != "")
				{
				n := n + 1
				if (Abs(v[d] - LullBg[d]) >= dv)
					dk := dk + 1
				}
			d := d + 2
			}
		if (n > 0 and (dk * 100) >= (n * tp))
			{
			LullClrT[ka] := 0
			if (LullArmA[ka] = "" or LullArmA[ka])
				{
				LullArmA[ka] := false
				LullHitSec := i
				hit := true
				}
			}
		else
			{
			if (LullClrT[ka] = "" or LullClrT[ka] = 0)
				LullClrT[ka] := now
			if ((now - LullClrT[ka]) >= cm)
				LullArmA[ka] := true
			}
		i := i + 1
		}
	return hit
}
