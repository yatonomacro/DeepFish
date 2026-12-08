
TotemBindRest() {
	global TotemAssume, TotemAssumeMiss, TotemAssumeSlot, TotemAssumeCnt, TotemAssumeSrc, TotemAssumeAt
	global TotemTaken, TotemSlotN, TotemCheckNo, TotemCool, TotemBound
	for nm, sig in TotemAssume.Clone()
		{
		if (TotemBound.HasKey(nm))
			continue
		k := TotemAssumeSlot[nm]
		if (k and !TotemTaken.HasKey(k) and TotemSlotN = TotemAssumeCnt[nm] and TotemSlotName(k) = "?" and TotemSigDist(TotemSlotSig(k), sig) <= 2800)
			{
			TotemAssumeSet(nm, k)
			TotemTaken[k] := nm
			continue
			}
		if (!TotemAssumeMiss[nm])
			TotemAssumeMiss[nm] := TotemCheckNo
		else if (TotemCheckNo > TotemAssumeMiss[nm])
			{
			if (TotemAssumeSrc[nm] = "pop" and A_TickCount - TotemAssumeAt[nm] < 120000)
				TotemCool[nm] := A_TickCount + 180000
			TotemAssume.Delete(nm)
			TotemAssumeMiss.Delete(nm)
			TotemAssumeSlot.Delete(nm)
			TotemAssumeCnt.Delete(nm)
			TotemAssumeSrc.Delete(nm)
			TotemAssumeAt.Delete(nm)
			}
		}
}

TotemNewUnknownSlot(oldSigs) {
	global TotemTaken, TotemSlotN
	os := (oldSigs = "") ? [] : StrSplit(RTrim(oldSigs, ","), ",")
	pairs := []
	for j, o in os
		{
		k := 1
		while (k <= TotemSlotN)
			{
			d := TotemSigDist(TotemSlotSig(k), o)
			if (d <= 1900)
				pairs.Push({d: d, j: j, k: k})
			k++
			}
		}
	TotemSortByD(pairs)
	usedJ := {}
	usedK := {}
	for i, p in pairs
		{
		if (usedJ.HasKey(p.j) or usedK.HasKey(p.k))
			continue
		usedJ[p.j] := 1
		usedK[p.k] := 1
		}
	k := 1
	while (k <= TotemSlotN)
		{
		if (TotemSlotName(k) = "?" and !usedK.HasKey(k) and !TotemTaken.HasKey(k))
			{
			if (k <= os.MaxIndex() and !usedJ.HasKey(k) and TotemSigDist(TotemSlotSig(k), os[k]) <= 2800)
				{
				k++
				continue
				}
			return k
			}
		k++
		}
	return 0
}

TotemAssumeSet(nm, k) {
	global TotemAssume, TotemAssumeMiss, TotemAssumeSlot, TotemAssumeCnt
	TotemAssume[nm] := TotemSlotSig(k)
	TotemAssumeMiss[nm] := 0
	TotemAssumeSlot[nm] := k
	TotemAssumeCnt[nm] := TotemSlotCount()
}

TotemCoolText() {
	global TotemCool
	txt := ""
	for nm, until in TotemCool
		{
		left := until - A_TickCount
		if (left <= 0)
			continue
		secs := left // 1000
		txt .= (txt = "" ? "" : "     ") . nm . ((nm = "Sundial") ? ": time unchanged (" : ": no effect (") . (secs // 60) . ":" . SubStr("0" . Mod(secs, 60), -1) . ")"
		}
	return txt
}

TotemAssumeText() {
	global TotemAssume
	txt := ""
	for nm, sig in TotemAssume
		{
		if (!TotemHasByName(nm))
			txt .= (txt = "" ? "" : ", ") . nm
		}
	return txt
}

TotemNeedsTime(nm) {
	if (nm = "Day" or nm = "Night")
		return nm
	if (nm = "Aurora" or nm = "Starfall")
		return "Night"
	if (nm = "Eclipse")
		return "Day"
	return ""
}

TotemIsWeather(nm) {
	return (nm = "Tempest" or nm = "Windset" or nm = "Smokescreen")
}

TotemConflict(nm) {
	global TotemSel1, TotemSel2, TotemSel3
	b := TotemNeedsTime(nm)
	if (b = "")
		return false
	for i, sel in [TotemSel1, TotemSel2, TotemSel3]
		{
		a := TotemNeedsTime(sel)
		if (a != "")
			return (a != b)
		}
	return false
}

TotemIsWeatherState(nm) {
	return (nm = "Clearcast" or nm = "Tempest" or nm = "Windset" or nm = "Smokescreen")
}

TotemWeatherConflict(nm) {
	global TotemSel1, TotemSel2, TotemSel3
	if (!TotemIsWeatherState(nm))
		return false
	for i, sel in [TotemSel1, TotemSel2, TotemSel3]
		{
		if (TotemIsWeatherState(sel))
			return (sel != nm)
		}
	return false
}

TotemPickClash(a, b, hard := false) {
	if (a = "" or b = "" or a = "None" or b = "None")
		return false
	if (a = b)
		return true
	ta := TotemNeedsTime(a)
	tb := TotemNeedsTime(b)
	if (ta != "" and tb != "")
		return (ta != tb or (!hard and (a = ta or b = tb)))
	if (TotemIsWeatherState(a) and TotemIsWeatherState(b))
		return true
	ga := TotemGroupOf(a)
	return (ga != "" and ga = TotemGroupOf(b))
}

TotemTimeCovered(v, w1, w2) {
	if (v != "Day" and v != "Night")
		return false
	return ((w1 != v and TotemNeedsTime(w1) = v) or (w2 != v and TotemNeedsTime(w2) = v))
}

TotemSelSanitize() {
	global TotemSel1, TotemSel2, TotemSel3
	if (TotemSel1 = "")
		TotemSel1 := "None"
	if (TotemSel2 = "")
		TotemSel2 := "None"
	if (TotemSel3 = "")
		TotemSel3 := "None"
	if (TotemPickClash(TotemSel1, TotemSel2, true))
		TotemSel2 := "None"
	if (TotemPickClash(TotemSel1, TotemSel3, true) or TotemPickClash(TotemSel2, TotemSel3, true))
		TotemSel3 := "None"
	if (TotemTimeCovered(TotemSel1, TotemSel2, TotemSel3))
		TotemSel1 := "None"
	if (TotemTimeCovered(TotemSel2, TotemSel1, TotemSel3))
		TotemSel2 := "None"
	if (TotemTimeCovered(TotemSel3, TotemSel1, TotemSel2))
		TotemSel3 := "None"
	if (TotemPickClash(TotemSel1, TotemSel2))
		TotemSel2 := "None"
	if (TotemPickClash(TotemSel1, TotemSel3) or TotemPickClash(TotemSel2, TotemSel3))
		TotemSel3 := "None"
}
