
;====================================================================================================;

AquariumHandleNew:
AqLstN := AqBtnN
AqLstX := []
AqLstY := []
AqLstK := []
AqI := 1
while (AqI <= AqLstN)
	{
	AqLstX.Push(AqBtnCX[AqI])
	AqLstY.Push(AqBtnCY[AqI])
	AqLstK.Push(AqBtnKind[AqI])
	AqI++
	}

AqI := 1
while (AqI <= AqLstN)
	{
	if (!MacroRunning or AqDone >= AqCap)
		break
	AqCx := AqLstX[AqI]
	AqCy := AqLstY[AqI]
	AqKind := AqLstK[AqI]
	AqContentX := AqCx + AqShiftAcc
	if (AqContentX <= AqSeenMax + AqHalf)
		{
		AqI++
		continue
		}
	AqSeenMax := AqContentX
	if (AqKind = "buy" and AqUseOnly)
		{
		AqHitShop := true
		break
		}
	if (AqKind = "buy" and AqBuys >= AquariumMaxBuys)
		{
		AqI++
		continue
		}
	AqDone++
	if (AqKind = "buy")
		{
		tooltip, Action: Buy Fish Food, %TooltipX%, %Tooltip8%, 8
		AqBuys++
		}
	else
		{
		tooltip, Action: Use Fish Food, %TooltipX%, %Tooltip8%, 8
		AqUses++
		}
	AqTap(AqCx, AqCy)
	sleep %AquariumStepDelay%
	AqScan()
	AqI++
	}
AqScan()
return

;====================================================================================================;

StopSweep:
StopSweepTicks++
Loop, 10
	tooltip, , , , % A_Index + 6
gosub, HideHud
if (StopSweepTicks >= 60)
	{
	settimer, StopSweep, off
	gosub, RefreshHints
	}
return
