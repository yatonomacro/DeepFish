if (SpecialRod = "Castbound" and CastStatic
	and RunLeft > FishBarLeft + 2 and (RunLeft + RunWidth) < FishBarRight - 2
	and Abs(PosError) <= RunWidth * 0.5)
	{
	NoteAcc := NoteAcc + 0.5
	if (NoteAcc >= 1)
		{
		NoteAcc := NoteAcc - 1
		WantDown := true
		}
	else
		WantDown := false
	}
else if (FishX < MinReach)
	{
	WantDown := false
	}
else if (FishX > MaxReach)
	{
	WantDown := true
	}
else if (CtrHold)
	{
	CtrKp := 0.0122 * CtrRs
	CtrKd := 0.00488 * CtrRs
	if (dtP > 0 and dtP < 0.1)
		{
		CtrBias := CtrBias - (0.25 * CtrKp * PosError * dtP)
		if (CtrBias > 0.2)
			CtrBias := 0.2
		if (CtrBias < -0.2)
			CtrBias := -0.2
		}
	CtrDuty := 0.463 + CtrBias - (CtrKp * PosError) - (CtrKd * RelVel)
	if (CtrDuty < 0)
		CtrDuty := 0
	if (CtrDuty > 1)
		CtrDuty := 1
	CtrAcc := CtrAcc + CtrDuty
	if (CtrAcc >= 1)
		{
		CtrAcc := CtrAcc - 1
		WantDown := true
		}
	else
		WantDown := false
	}
else if (SpecialRod = "Castbound")
	{
	CastSdm := StoppingDistanceMultiplier
	if (CastSdm <= 0)
		CastSdm := 3.0
	CastStopA := 1000.0 * (3.0 / CastSdm)
	CastSigma := PosError + ((RelVel * Abs(RelVel)) / (2 * CastStopA))
	CastDead := RunWidth * 0.02
	if (CastDead < 2)
		CastDead := 2
	if (CastSigma > CastDead)
		WantDown := false
	else if (CastSigma < -CastDead)
		WantDown := true
	else
		WantDown := PrecisionDown
	}
else if (SpecialRod = "Halibut Harpoon" and TargetIsNote)
	{
	HaliSigma := PosError + (RelVel * 0.55)
	HaliDead := RunWidth * 0.02
	if (HaliDead < 2)
		HaliDead := 2
	if (HaliSigma > HaliDead)
		WantDown := false
	else if (HaliSigma < -HaliDead)
		WantDown := true
	else
		WantDown := PrecisionDown
	}
else if (FishX >= RunLeft and FishX <= (RunLeft + RunWidth))
	{
	if (SpecialRod = "Noiseform")
		{
		if (NoiseFishFresh)
			NoiseStaleN := 0
		else
			NoiseStaleN := NoiseStaleN + 1
		if (PrecisionDown and Abs(Round(BarX) - NoiseLastBarX) <= 2 and Abs(PosError) > 100)
			NoiseStuckN := NoiseStuckN + 1
		else if (Abs(Round(BarX) - NoiseLastBarX) > 2)
			{
			NoiseStuckN := 0
			NoiseLastBarX := Round(BarX)
			}
		if (NoiseStuckN >= NoiseN6 and !PrecisionDown)
			{
			NoiseStuckRel := NoiseStuckRel + 1
			if (NoiseStuckRel >= 12)
				{
				NoiseStuckN := 0
				NoiseStuckRel := 0
				NoiseLastBarX := Round(BarX)
				}
			}
		else
			NoiseStuckRel := 0
		ZoneSlack := 0
		if (NoiseZoneTgt >= 0)
			ZoneSlack := Round(CaptureW * 0.030)
		if (NoiseZoneTgt >= 0 and ZoneSlack > 0 and Abs(PosError) <= ZoneSlack)
			NoiseOnZoneN := NoiseOnZoneN + 1
		else
			NoiseOnZoneN := 0
		if (ZoneSlack > 0 and Abs(PosError) <= ZoneSlack)
			WantDown := ((PosError + (RelVel * 0.12)) > 0) ? false : true
		else
			{
			ControlOut := Kp*PosError + Kd*RelVel*0.60
			WantDown := (ControlOut > 0) ? false : true
			}
		}
	else if (SteadyTarget and Abs(PosError) <= NoteHoldZone(RunWidth))
		{
		NoteDuty := DutyAvg - (PosError / (NoteHoldZone(RunWidth) * 5.4)) - (BarVel * 0.0016)
		if (NoteDuty < 0)
			NoteDuty := 0
		if (NoteDuty > 1)
			NoteDuty := 1
		NoteAcc := NoteAcc + NoteDuty
		if (NoteAcc >= 1)
			{
			NoteAcc := NoteAcc - 1
			WantDown := true
			}
		else
			WantDown := false
		}
	else if (PosError < -StopDist)
		WantDown := true
	else if (PosError > StopDist)
		WantDown := false
	else
		{
		NoteAcc := 0
		CtrLook := (Kp > 0) ? (Kd / Kp) : 0.12
		if (CtrLook < 0.02)
			CtrLook := 0.02
		CtrMax := SteadyTarget ? 0.25 : 1.50
		if (CtrLook > CtrMax)
			CtrLook := CtrMax
		WantDown := ((PosError + (RelVel * CtrLook)) > 0) ? false : true
		}
	}
else
	{
	if (SpecialRod = "Noiseform")
		ControlOut := Kp*PosError + Kd*RelVel*0.60
	else if (SteadyTarget)
		{
		OutLook := (Kp > 0) ? (Kd / Kp) : 0.12
		if (OutLook < 0.02)
			OutLook := 0.02
		if (OutLook > 0.25)
			OutLook := 0.25
		ControlOut := Kp * (PosError + (RelVel * OutLook))
		}
	else
		ControlOut := Kp*PosError + Kd*RelVel
	WantDown := (ControlOut > 0) ? false : true
	}

PrecisionApply:
if (SpecialRod = "Noiseform" and WantDown and !PrecisionDown and NoiseFoundStreak < NoiseN6)
	WantDown := false
if (SpecialRod = "Noiseform" and NoiseStuckN >= NoiseN6)
	WantDown := false
if (SpecialRod = "Noiseform" and WantDown and !PrecisionDown and NoiseStaleN >= NoiseN6
	and !(NoiseZoneTgt >= 0 and NoiseZOK))
	{
	NoiseStaleBlk := NoiseStaleBlk + 1
	if (NoiseStaleBlk < NoiseN15)
		WantDown := false
	else
		NoiseStaleBlk := 0
	}
else
	NoiseStaleBlk := 0
if (SpecialRod = "Dreambreaker" and !DbInv and DbSeenQ)
	{
	DllCall("QueryPerformanceCounter", "Int64*", DbNowQ)
	if ((DbMoveQ and (DbNowQ - DbMoveQ) / QpcFreq >= 1.4) or ((DbNowQ - DbSeenQ) / QpcFreq >= 3.1))
		DbInv := true
	}
if (SpecialRod = "Dreambreaker" and DbInv)
	WantDown := !WantDown
if (WantDown)
	gosub, PrecisionHold
else
	gosub, PrecisionRelease
goto BarMinigame2
