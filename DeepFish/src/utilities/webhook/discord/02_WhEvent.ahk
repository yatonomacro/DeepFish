
WhEvent(kind, detail := "") {
	global WebhookOn, WebhookURL, WebhookOnAlert, WebhookShot, ActiveProfile
	if (!WebhookOn or WebhookURL = "")
		return
	if (kind = "start")
		j := WhBuildJson("Macro started", "", 3066993, WhCommonFields(), "DeepFish")
	else if (kind = "stop")
		{
		if (!WebhookOnAlert)
			return
		j := WhBuildJson("Macro stopped", "The macro is no longer running.", 15158332, WhCommonFields(), "DeepFish")
		}
	else if (kind = "stall")
		{
		if (!WebhookOnAlert)
			return
		j := WhBuildJson("No fish caught recently", "The macro is running but has not landed a fish for a while.", 15844367, WhCommonFields(), "DeepFish")
		if (WebhookShot)
			{
			cf := WhCommonFields()
			WhSendShot(WhBuildJson("No fish caught recently", "The macro is running but has not landed a fish for a while.", 15844367, cf, "DeepFish", "shot.jpg"), j)
			return
			}
		}
	else if (kind = "summary")
		{
		j := WhBuildJson("Status report", "", 3447003, WhCommonFields(), "DeepFish")
		if (WebhookShot)
			{
			cf := WhCommonFields()
			WhSendShot(WhBuildJson("Status report", "", 3447003, cf, "DeepFish", "shot.jpg"), j)
			return
			}
		}
	else if (kind = "catch")
		j := WhBuildJson("Fish caught", "", 10181046, WhCommonFields(), "DeepFish")
	else if (kind = "totem")
		j := WhBuildJson("Totem used", detail, 15105570, WhCommonFields(), "DeepFish")
	else if (kind = "aquarium")
		j := WhBuildJson("Aquarium", detail, 1752220, WhCommonFields(), "DeepFish")
	else if (kind = "keeper")
		j := WhBuildJson("Keeperbound recharge", detail, 11342935, WhCommonFields(), "DeepFish")
	else
		return
	WhSendAsync(j)
}
