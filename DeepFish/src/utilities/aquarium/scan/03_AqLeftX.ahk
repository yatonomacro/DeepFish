
AqLeftX() {
	global AqBtnN, AqBtnCX
	return (AqBtnN >= 1) ? AqBtnCX[1] : -99999
}

AqScrollHome() {
	global AquariumScrollSteps, AqBtnN
	tries := 0
	same := 0
	last := -99999
	while (tries < 20)
		{
		tries++
		if (!AqWheel(AquariumScrollSteps, -1))
			return false
		AqScan()
		cur := AqLeftX()
		if (AqBtnN >= 1 and cur = last)
			{
			same++
			if (same >= 1)
				return true
			}
		else
			same := 0
		last := cur
		}
	return true
}

AqMeasurePitch() {
	global AqBtnN, AqBtnCX, AqCardPitch, AqBtnW
	AqCardPitch := 0
	if (AqScan() < 1)
		return false
	if (AqBtnN >= 2)
		{
		best := 0
		i := 2
		while (i <= AqBtnN)
			{
			d := AqBtnCX[i] - AqBtnCX[i-1]
			if (d > best)
				best := d
			i++
			}
		AqCardPitch := best
		}
	if (AqCardPitch < 20)
		AqCardPitch := Round(AqBtnW * 1.15)
	return (AqCardPitch >= 20)
}
