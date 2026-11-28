
;====================================================================================================;

TotemHasByName(nm) {
	global TotemWeather, TotemEvents, TotemTime
	if (nm = "Day" or nm = "Night")
		return (TotemTime = nm)
	if (nm = "Clearcast")
		return (TotemWeather = "Clear")
	if (nm = "Tempest")
		return (TotemWeather = "Rain")
	if (nm = "Windset")
		return (TotemWeather = "Windy")
	if (nm = "Smokescreen")
		return (TotemWeather = "Foggy")
	if (nm = "Shiny" or nm = "Sparkling")
		return (InStr(TotemEvents, "Shiny,") or InStr(TotemEvents, "Sparkling,")) ? true : false
	return InStr(TotemEvents, nm . ",") ? true : false
}

TotemHas(nm) {
	global TotemAssume
	if (TotemHasByName(nm))
		return true
	for aNm, aSig in TotemAssume
		{
		if (aNm = nm or ((nm = "Shiny" or nm = "Sparkling") and (aNm = "Shiny" or aNm = "Sparkling")))
			return true
		}
	return false
}

TotemIsEventName(nm) {
	return (nm = "Aurora" or nm = "Starfall" or nm = "Eclipse" or nm = "Shiny" or nm = "Sparkling" or nm = "Mutation")
}

TotemGroupOf(nm) {
	if (nm = "Shiny" or nm = "Sparkling" or nm = "Mutation")
		return "Shiny,Sparkling,Mutation"
	return ""
}

TotemGroupBusy(nm) {
	grp := TotemGroupOf(nm)
	if (grp = "")
		return false
	for i, other in StrSplit(grp, ",")
		{
		if (other = nm or ((nm = "Shiny" or nm = "Sparkling") and (other = "Shiny" or other = "Sparkling")))
			continue
		if (TotemHas(other))
			return true
		}
	return false
}

TotemOnCooldown(nm) {
	global TotemCool
	return (TotemCool.HasKey(nm) and A_TickCount < TotemCool[nm]) ? true : false
}

TotemSigDist(a, b) {
	pa := StrSplit(a, "/")
	pb := StrSplit(b, "/")
	if (pa.MaxIndex() < 4 or pb.MaxIndex() < 4)
		return 999999
	ga := pa[4]
	gb := pb[4]
	d := 0
	i := 0
	while (i < 144)
		{
		dv := SubStr(ga, i * 3 + 1, 3) - SubStr(gb, i * 3 + 1, 3)
		d := d + ((dv < 0) ? 0 - dv : dv)
		i++
		}
	d := d + Abs(pa[3] - pb[3]) * 8
	sa := pa[2] + 0
	sb := pb[2] + 0
	if (pa[1] >= 0 and pb[1] >= 0 and sa >= 20 and sb >= 20)
		{
		hd := Abs(pa[1] - pb[1])
		if (hd > 180)
			hd := 360 - hd
		d := d + hd * 20 + Abs(sa - sb) * 15
		}
	else if (sa < 20 and sb < 20)
		d := d + Abs(sa - sb) * 15
	else
		d := d + 2000
	return d
}

TotemSlotCount() {
	global TotemEvents
	if (TotemEvents = "")
		return 0
	return StrSplit(RTrim(TotemEvents, ","), ",").MaxIndex()
}

TotemSlotName(k) {
	global TotemEvents
	if (TotemEvents = "" or k < 1)
		return ""
	ns := StrSplit(RTrim(TotemEvents, ","), ",")
	return (k <= ns.MaxIndex()) ? ns[k] : ""
}

TotemSlotSig(k) {
	global TotemEvtSigs
	if (TotemEvtSigs = "" or k < 1)
		return ""
	ss := StrSplit(RTrim(TotemEvtSigs, ","), ",")
	return (k <= ss.MaxIndex()) ? ss[k] : ""
}

TotemSlotOfName(nm) {
	global TotemEvents
	if (TotemEvents = "")
		return 0
	for i, n in StrSplit(RTrim(TotemEvents, ","), ",")
		{
		if (n = nm or ((nm = "Shiny" or nm = "Sparkling") and (n = "Shiny" or n = "Sparkling")))
			return i
		}
	return 0
}

TotemSortByD(arr) {
	i := 2
	while (i <= arr.MaxIndex())
		{
		v := arr[i]
		j := i - 1
		while (j >= 1 and arr[j].d > v.d)
			{
			arr[j + 1] := arr[j]
			j--
			}
		arr[j + 1] := v
		i++
		}
	return arr
}

TotemBindNear() {
	global TotemAssume, TotemAssumeMiss, TotemTaken, TotemSlotN, TotemBound
	TotemBound := {}
	cand := []
	for nm, sig in TotemAssume
		{
		if (TotemHasByName(nm))
			continue
		k := 1
		while (k <= TotemSlotN)
			{
			if (!TotemTaken.HasKey(k) and TotemSlotName(k) = "?")
				{
				d := TotemSigDist(TotemSlotSig(k), sig)
				if (d <= 1900)
					cand.Push({d: d, nm: nm, k: k})
				}
			k++
			}
		}
	TotemSortByD(cand)
	for i, c in cand
		{
		if (TotemBound.HasKey(c.nm) or TotemTaken.HasKey(c.k))
			continue
		TotemAssumeSet(c.nm, c.k)
		TotemTaken[c.k] := c.nm
		TotemBound[c.nm] := 1
		}
	for nm, sig in TotemAssume
		{
		if (TotemHasByName(nm))
			{
			TotemAssumeMiss[nm] := 0
			TotemBound[nm] := 1
			}
		}
}
