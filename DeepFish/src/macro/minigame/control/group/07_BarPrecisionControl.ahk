BlindAcc := BlindAcc + DutyAvg
if (BlindAcc >= 1)
	{
	BlindAcc := BlindAcc - 1
	gosub, PrecisionHold
	}
else
	gosub, PrecisionRelease
goto BarMinigame2

BarPrecisionControl:

if (!FoundBar)
	{
	if (SpecialRod = "Castbound" and CastBlindN < 40)
		{
		CastBlindN := CastBlindN + 1
		NoteAcc := NoteAcc + DutyAvg
		if (NoteAcc >= 1)
			{
			NoteAcc := NoteAcc - 1
			WantDown := true
			}
		else
			WantDown := false
		goto PrecisionApply
		}
	if (SpecialRod = "Remembrance" or SpecialRod = "MiguRod" or SpecialRod = "Halibut Harpoon" or SpecialRod = "Tryhard Rod" or SpecialRod = "Stellarwave Melody" or SpecialRod = "Recordbreaker")
		{
		gosub, PrecisionRelease
		goto BarMinigame2
		}
	ArrowX := FindArrowX()
	if (ArrowX < 0)
		{
		gosub, PrecisionRelease
		goto BarMinigame2
		}
	MoveHudBarC(ArrowX)
	WantDown := (ArrowX > FishX) ? false : true
	goto PrecisionApply
	}

BarX := RunLeft + (RunWidth/2)
CastBlindN := 0
MoveHudBarSpan(RunLeft, RunWidth)
if (SpecialRod = "Dreambreaker" and !DbInv)
	{
	DllCall("QueryPerformanceCounter", "Int64*", DbNowQ)
	if (DbX0 < 0)
		{
		DbX0 := BarX
		if (!DbSeenQ)
			DbSeenQ := DbNowQ
		}
	else if (!DbMoveQ and Abs(BarX - DbX0) > Max(6, 12 * WindowHeight / 1440))
		DbMoveQ := DbNowQ
	}

; --- velocities -------------------------------------------------------------------------------
DllCall("QueryPerformanceCounter", "Int64*", tNowP)
if (PrevSampleT > 0)
	{
	dtP := (tNowP - PrevSampleT) / QpcFreq
	if (dtP > 0.0005)
		{
		rawBarVel := (BarX - PrevBarX) / dtP
		rawFishVel := (FishX - PrevFishX) / dtP
		if (Abs(FishX - PrevFishX) > 100)
			{
			rawFishVel := 0
			FishVel := 0
			}
		if (TargetIsNote)
			{
			rawFishVel := 0
			FishVel := 0
			}
		VsA := VelocitySmoothing
		if (SpecialRod = "Noiseform" and NoiseRate > 1 and VsA > 0 and VsA < 1)
			VsA := 1 - ((1 - VsA) ** NoiseRate)
		if (SpecialRod != "Noiseform" and VsA < 0.6)
			VsA := 0.6
		BarVel := VsA*rawBarVel + (1-VsA)*BarVel
		FishVel := VsA*rawFishVel + (1-VsA)*FishVel
		PrevBarX := BarX
		PrevFishX := FishX
		PrevSampleT := tNowP
		}
	}
else
	{
	PrevBarX := BarX
	PrevFishX := FishX
	PrevSampleT := tNowP
	}

PosError := BarX - FishX             
RelVel := BarVel - FishVel

SteadyTarget := (TargetIsNote and SpecialRod != "Halibut Harpoon")

if (SpecialRod = "Noiseform")
	{
	StopDist := Abs(RelVel) * StoppingDistanceMultiplier * 0.04
	if (StopDist < CaptureW * 0.01)
		StopDist := CaptureW * 0.01
	if (StopDist > RunWidth * 0.5)
		StopDist := RunWidth * 0.5
	}
else
	StopDist := Abs(RelVel) * StoppingDistanceMultiplier
if (SteadyTarget and SpecialRod != "Noiseform")
	StopDist := StopDist * 1.6

; --- reachable span ---------------------------------------------------------------------------
HalfW := RunWidth/2
MinReach := TrackLeft + HalfW
MaxReach := TrackRight - HalfW
CtrRs := (ResolutionScaling > 0) ? ResolutionScaling : 1
CtrZoneE := 36 / CtrRs
if (CtrZoneE > RunWidth * 0.35)
	CtrZoneE := RunWidth * 0.35
CtrZoneV := 120 / CtrRs
CtrHold := (SpecialRod != "Requiem" and !SteadyTarget
	and Abs(PosError) <= CtrZoneE and Abs(RelVel) <= CtrZoneV)
if (SpecialRod = "Noiseform" and (FishX < RunLeft or FishX > RunLeft + RunWidth))
	{
	if (NoiseFishFresh)
		NoiseStaleN := 0
	NoiseStuckN := 0
	NoiseStuckRel := 0
	NoiseLastBarX := Round(BarX)
	}

