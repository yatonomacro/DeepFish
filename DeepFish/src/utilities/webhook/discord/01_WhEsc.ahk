
WhEsc(t) {
	t := StrReplace(t, "\", "\\")
	t := StrReplace(t, """", "\""")
	t := StrReplace(t, "`r", "")
	t := StrReplace(t, "`n", "\n")
	t := StrReplace(t, "`t", " ")
	return t
}

WhField(nm, val, inline := true) {
	return "{""name"":""" . WhEsc(nm) . """,""value"":""" . WhEsc(val) . """,""inline"":" . (inline ? "true" : "false") . "}"
}

WhStamp() {
	ts := A_NowUTC
	FormatTime, d, %ts%, yyyy-MM-dd
	FormatTime, t, %ts%, HH:mm:ss
	return d . "T" . t . ".000Z"
}

WhBuildJson(title, desc, color, fieldsJson, footer, img := "") {
	j := "{""username"":""DeepFish"",""embeds"":[{"
	j .= """title"":""" . WhEsc(title) . ""","
	if (desc != "")
		j .= """description"":""" . WhEsc(desc) . ""","
	j .= """color"":" . color . ","
	if (fieldsJson != "")
		j .= """fields"":[" . fieldsJson . "],"
	if (img != "")
		j .= """image"":{""url"":""attachment://" . img . """},"
	j .= """footer"":{""text"":""" . WhEsc(footer) . """},"
	j .= """timestamp"":""" . WhStamp() . """"
	j .= "}]}"
	return j
}

WhPost(json) {
	global WebhookURL
	if (WebhookURL = "" or InStr(WebhookURL, "discord") = 0)
		return false
	try
		{
		req := ComObjCreate("WinHttp.WinHttpRequest.5.1")
		req.SetTimeouts(4000, 4000, 4000, 6000)
		req.Open("POST", WebhookURL, false)
		req.SetRequestHeader("Content-Type", "application/json; charset=utf-8")
		req.Send(json)
		}
	catch e
		return false
	return true
}

WhTick:
if (!WebhookOn or WebhookURL = "" or !MacroRunning)
	return
if (WebhookSummaryMin >= 1 and (A_TickCount - WhLastSummary) >= (WebhookSummaryMin * 60000))
	{
	WhLastSummary := A_TickCount
	WhEvent("summary")
	}
if (WebhookOnAlert and !WhStalled and WebhookStallMin >= 1)
	{
	WhRef := WhLastCatchTick ? WhLastCatchTick : WhStartTick
	if (WhRef and (A_TickCount - WhRef) >= (WebhookStallMin * 60000))
		{
		WhStalled := true
		WhEvent("stall")
		}
	}
return

;====================================================================================================;

WhSendShot(json, fallback := "") {
	global WebhookURL
	if (WebhookURL = "")
		return false
	cu := A_WinDir . "\System32\curl.exe"
	if (!FileExist(cu))
		return WhSendAsync(fallback != "" ? fallback : json)
	stamp := A_TickCount
	jf := A_Temp . "\deepfish_wh_" . stamp . ".json"
	pf := A_Temp . "\deepfish_shot_" . stamp . ".jpg"
	sf := A_Temp . "\deepfish_shot_" . stamp . ".ps1"
	FileDelete, %jf%
	FileAppend, % json, %jf%, UTF-8-RAW
	if (!FileExist(jf))
		return false
	sw := A_ScreenWidth
	sh := A_ScreenHeight
	tw := sw // 2
	if (tw > 1280)
		tw := 1280
	if (tw < 640)
		tw := 640
	th := Round(sh * tw / sw)
	ps := "Add-Type -AssemblyName System.Drawing`n"
	ps .= "$ErrorActionPreference='SilentlyContinue'`n"
	ps .= "$W=" . sw . "; $H=" . sh . "; $TW=" . tw . "; $TH=" . th . "`n"
	ps .= "$J='" . jf . "'; $P='" . pf . "'; $S='" . sf . "'`n"
	ps .= "$C='" . cu . "'; $U='" . WebhookURL . "'`n"
	ps .= "$b=New-Object System.Drawing.Bitmap $W,$H`n"
	ps .= "$g=[System.Drawing.Graphics]::FromImage($b)`n"
	ps .= "$g.CopyFromScreen(0,0,0,0,$b.Size)`n"
	ps .= "$t=New-Object System.Drawing.Bitmap $TW,$TH`n"
	ps .= "$g2=[System.Drawing.Graphics]::FromImage($t)`n"
	ps .= "$g2.InterpolationMode='HighQualityBicubic'`n"
	ps .= "$g2.DrawImage($b,0,0,$TW,$TH)`n"
	ps .= "$enc=[System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }`n"
	ps .= "$ep=New-Object System.Drawing.Imaging.EncoderParameters 1`n"
	ps .= "$ep.Param[0]=New-Object System.Drawing.Imaging.EncoderParameter -ArgumentList ([System.Drawing.Imaging.Encoder]::Quality), ([long]70)`n"
	ps .= "$t.Save($P,$enc,$ep)`n"
	ps .= "$g.Dispose(); $g2.Dispose(); $b.Dispose(); $t.Dispose()`n"
	ps .= "$ca=@('-s','-m','30','-F',""payload_json=<$J"",'-F',""files[0]=@$P;filename=shot.jpg"",$U)`n"
	ps .= "& $C @ca`n"
	ps .= "Remove-Item $J,$P,$S -Force -ErrorAction SilentlyContinue`n"
	FileDelete, %sf%
	FileAppend, % ps, %sf%, UTF-8-RAW
	if (!FileExist(sf))
		{
		FileDelete, %jf%
		return false
		}
	Run, powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%sf%", , Hide
	return true
}

WhSendAsync(json) {
	global WebhookURL
	if (WebhookURL = "")
		return false
	tf := A_Temp . "\deepfish_wh_" . A_TickCount . ".json"
	FileDelete, %tf%
	FileAppend, % json, %tf%, UTF-8-RAW
	if (!FileExist(tf))
		return false
	cu := A_WinDir . "\System32\curl.exe"
	if (FileExist(cu))
		{
		cmd := A_ComSpec . " /c """"" . cu . """ -s -m 15 -H ""Content-Type: application/json"" --data-binary @""" . tf . """ """ . WebhookURL . """ & del """ . tf . """"""
		Run, %cmd%, , Hide
		return true
		}
	WhPost(json)
	FileDelete, %tf%
	return true
}

WhRuntimeText() {
	global WhStartTick
	if (!WhStartTick)
		return "0h 0m"
	ms := A_TickCount - WhStartTick
	tsec := ms // 1000
	th := tsec // 3600
	tm := Mod(tsec, 3600) // 60
	return th . "h " . tm . "m"
}

WhCommonFields() {
	global WhCatches, WhStartTick, ActiveProfile
	global TotemAuto, TotemTime, TotemWeather
	ms := WhStartTick ? (A_TickCount - WhStartTick) : 0
	hrs := (ms > 0) ? (ms / 3600000.0) : 0
	rate := (hrs > 0.01) ? Round(WhCatches / hrs) : 0
	f := WhField("Runtime", WhRuntimeText(), true)
	f .= "," . WhField("Fish", WhCatches . "", true)
	f .= "," . WhField("Per hour", rate . "", true)
	f .= "," . WhField("Profile", ActiveProfile, true)
	if (TotemAuto)
		{
		st := (TotemTime = "" ? "?" : TotemTime)
		st .= " / " . (TotemWeather = "" ? "?" : TotemWeather)
		f .= "," . WhField("Server", st, true)
		}
	return f
}
