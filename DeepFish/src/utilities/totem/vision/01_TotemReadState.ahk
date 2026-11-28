
TotemReadState() {
	global TotemTime, TotemWeather, TotemEvents, TotemDbg, TotemEvtSigs
	kOk := TotemReadStateAt(0)
	if (kOk and TotemTime != "")
		return true
	if (!kOk)
		return false
	kWeather := TotemWeather
	kEvents := TotemEvents
	kSigs := TotemEvtSigs
	kDbg := TotemDbg
	kTime := ""
	for kI, kThr in [215, 190]
		{
		if (TotemReadStateAt(kThr))
			{
			kOk := true
			if (TotemTime != "")
				{
				kTime := TotemTime
				break
				}
			}
		}
	TotemTime := kTime
	TotemWeather := kWeather
	TotemEvents := kEvents
	TotemEvtSigs := kSigs
	TotemDbg := kDbg
	return kOk
}
