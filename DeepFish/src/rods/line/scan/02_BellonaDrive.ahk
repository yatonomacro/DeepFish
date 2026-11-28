
BellonaDrive(sd) {
	global BelA, BelB, BelF, BelOK, BelPrevF, BelPrevB, BelPrevT, BelVel, BelBVel, BelDown, QpcFreq
	global BelSide, BelAcc, BelBias, WindowWidth
	if (!BelOK[sd])
		return
	bar := (BelA[sd] + BelB[sd]) / 2
	fish := BelF[sd]
	if (fish < 0)
		{
		if (BelSide[sd] = 0)
			return
		BelAcc[sd] := 0
		BellonaSet(sd, BelSide[sd] > 0)
		return
		}
	rs := WindowWidth / 2560
	if (rs <= 0)
		rs := 1
	BelSide[sd] := (fish > bar) ? 1 : -1
	DllCall("QueryPerformanceCounter", "Int64*", tn)
	dt := 0
	if (BelPrevT[sd] > 0)
		{
		dt := (tn - BelPrevT[sd]) / QpcFreq
		if (dt > 0.0005 and dt < 0.5)
			{
			BelVel[sd]  := BelVel[sd]  * 0.4 + ((fish - BelPrevF[sd]) / dt) * 0.6
			BelBVel[sd] := BelBVel[sd] * 0.4 + ((bar  - BelPrevB[sd]) / dt) * 0.6
			}
		}
	BelPrevT[sd] := tn
	BelPrevF[sd] := fish
	BelPrevB[sd] := bar
	e := bar - fish
	rel := BelBVel[sd] - BelVel[sd]
	if (Abs(e) <= 36 * rs and Abs(rel) <= 120 * rs)
		{
		kp := 0.0122 / rs
		kd := 0.00488 / rs
		if (dt > 0 and dt < 0.1)
			{
			BelBias[sd] := BelBias[sd] - (0.25 * kp * e * dt)
			if (BelBias[sd] > 0.2)
				BelBias[sd] := 0.2
			if (BelBias[sd] < -0.2)
				BelBias[sd] := -0.2
			}
		duty := 0.463 + BelBias[sd] - (kp * e) - (kd * rel)
		if (duty < 0)
			duty := 0
		if (duty > 1)
			duty := 1
		BelAcc[sd] := BelAcc[sd] + duty
		if (BelAcc[sd] >= 1)
			{
			BelAcc[sd] := BelAcc[sd] - 1
			want := true
			}
		else
			want := false
		}
	else
		want := ((e + (rel * 0.5)) < 0)
	BellonaSet(sd, want)
}

BellonaSet(sd, want) {
	global BelDown
	btn := (sd = 1) ? "LButton" : "RButton"
	if (want and (!BelDown[sd] or !GetKeyState(btn)))
		{
		if (sd = 1)
			send {lbutton down}
		else
			send {rbutton down}
		BelDown[sd] := true
		}
	else if (!want and (BelDown[sd] or GetKeyState(btn)))
		{
		if (sd = 1)
			send {lbutton up}
		else
			send {rbutton up}
		BelDown[sd] := false
		}
}

BellonaRelease() {
	global BelDown
	send {lbutton up}
	send {rbutton up}
	BelDown := [false, false]
}
