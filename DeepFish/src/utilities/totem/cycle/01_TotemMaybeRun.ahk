

; --- Noiseform zone gimmick -------------------------------------------------------------------

TotemMaybeRun:
if (!TotemAuto or !MacroRunning)
	return
if (TotemLastCheck and (A_TickCount - TotemLastCheck) < (TotemPollSec * 1000))
	return
TotemLastCheck := A_TickCount
if (WhLastCatchTick)
	{
	TotemSinceCatch := A_TickCount - WhLastCatchTick
	if (TotemSinceCatch >= 0 and TotemSinceCatch < 2000)
		sleep % 2000 - TotemSinceCatch
	}
gosub, TotemRunCycle
return

;====================================================================================================;

TotemRunCycle:
TotemDidPop := false
TotemPass := 0
TotemCyclePopped := ","
TotemCheckNo++
TotemLoop:
TotemPass++
if (TotemPass > 6 or !MacroRunning)
	goto TotemDone
if (!TotemStripInit())
	goto TotemDone
TotemPrevSig := ""
TotemSettleN := 0
TotemSettled := false
Loop, 8
	{
	if (!MacroRunning)
		goto TotemDone
	TotemSig := ""
	if (TotemCaptureStrip() and TotemReadState())
		TotemSig := TotemTime . "|" . TotemWeather . "|" . TotemEvents
	if (TotemSig != "" and TotemSig = TotemPrevSig)
		{
		TotemSettled := true
		break
		}
	TotemPrevSig := TotemSig
	TotemSettleN := TotemSettleN + 1
	sleep 250
	}
if (!TotemSettled)
	goto TotemDone
TotemSlotN := TotemSlotCount()
TotemTaken := {}
for TotemAsI, TotemAsNm in [TotemSel1, TotemSel2, TotemSel3]
	{
	if (!TotemIsEventName(TotemAsNm))
		continue
	TotemAsK := TotemSlotOfName(TotemAsNm)
	if (TotemAsK)
		{
		TotemAssumeSet(TotemAsNm, TotemAsK)
		TotemAssumeSrc[TotemAsNm] := "name"
		TotemTaken[TotemAsK] := TotemAsNm
		}
	}
TotemBindNear()
if (TotemLastPop != "")
	{
	if (TotemLastPop = "Sundial")
		TotemSeen := (TotemTime = TotemWantTime)
	else
		TotemSeen := TotemHas(TotemLastPop)
	if (!TotemSeen and TotemIsEventName(TotemLastPop))
		{
		TotemAsK := TotemNewUnknownSlot(TotemLastPopSigs)
		if (TotemAsK)
			{
			TotemAssumeSet(TotemLastPop, TotemAsK)
			TotemAssumeSrc[TotemLastPop] := "pop"
			TotemAssumeAt[TotemLastPop] := A_TickCount
			TotemTaken[TotemAsK] := TotemLastPop
			TotemBound[TotemLastPop] := 1
			TotemCool.Delete(TotemLastPop)
			TotemSeen := true
			}
		}
	if (!TotemSeen and !TotemOnCooldown(TotemLastPop))
		TotemCool[TotemLastPop] := A_TickCount + ((TotemLastPop = "Sundial") ? 90000 : 180000)
	if (TotemSeen or !TotemIsEventName(TotemLastPop) or A_TickCount > TotemLastPopUntil)
		TotemLastPop := ""
	}
TotemBindRest()
for TotemAsNm, TotemAsV in TotemCool.Clone()
	{
	if (TotemAsNm != "Sundial" and TotemHas(TotemAsNm))
		TotemCool.Delete(TotemAsNm)
	}
if (TotemLastPop != "")
	goto TotemDone
TotemNext := ""
TotemNextKey := ""
TotemFor := ""
for i, sel in [TotemSel1, TotemSel2, TotemSel3]
	{
	if (sel = "" or sel = "None")
		continue
	if (sel = "Day" or sel = "Night")
		tkey := TotemKeySundial
	else
		{
		tkv := "TotemKey" . sel
		tkey := %tkv%
		}
	if (tkey = "")
		continue
	if (TotemHas(sel))
		continue
	if (TotemGroupBusy(sel))
		continue
	if (TotemOnCooldown(sel))
		continue
	if (TotemWeatherConflict(sel))
		continue
	if (TotemIsWeatherState(sel) and TotemWeather = "Unknown")
		continue
	tneed := TotemNeedsTime(sel)
	if (tneed != "" and TotemTime = "")
		continue
	if (tneed != "" and TotemTime != "" and TotemTime != tneed)
		{
		if (TotemConflict(sel))
			continue
		if (TotemKeySundial = "" or TotemOnCooldown("Sundial"))
			continue
		TotemNext := "Sundial"
		TotemFor := sel
		TotemNextKey := TotemKeySundial
		TotemWantTime := tneed
		break
		}
	if (sel = "Day" or sel = "Night")
		continue
	TotemNext := sel
	TotemFor := sel
	TotemNextKey := tkey
	break
	}
if (TotemNext = "")
	goto TotemDone
if (InStr(TotemCyclePopped, "," . TotemNext . ","))
	goto TotemDone
tooltip, Current Task: Totem - %TotemNext%, %TooltipX%, %Tooltip7%, 7
send {%TotemNextKey%}
sleep 300
click
TotemDidPop := true
TotemCyclePopped .= TotemNext . ","
TotemLastPop := TotemNext
TotemLastPopSigs := TotemEvtSigs
TotemLastPopUntil := A_TickCount + 60000
if (TotemNext = "Sundial")
	WhEvent("totem", "Sundial Totem - changing the time to " . TotemWantTime
		. ((TotemFor = "Day" or TotemFor = "Night") ? "" : " for the " . TotemFor . " Totem"))
else
	WhEvent("totem", TotemNext . " Totem")
if (TotemNext = "Sundial")
	{
	TotemWaited := 0
	while (MacroRunning and TotemWaited < 40000)
		{
		sleep 1000
		TotemWaited := TotemWaited + 1000
		TotemWaitS := TotemWaited // 1000
		tooltip, Current Task: Totem - waiting for %TotemWantTime% (%TotemWaitS%s), %TooltipX%, %Tooltip7%, 7
		if (!TotemCaptureStrip())
			continue
		TotemReadState()
		if (TotemTime = TotemWantTime)
			break
		}
	}
else
	sleep %TotemActDelay%
if (!MacroRunning)
	goto TotemDone
goto TotemLoop

TotemDone:
if (TotemDidPop and RodSlotKey != "")
	{
	send {%RodSlotKey%}
	sleep 400
	}
return
