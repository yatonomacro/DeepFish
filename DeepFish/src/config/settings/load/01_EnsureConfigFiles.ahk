
;====================================================================================================;

EnsureConfigFiles:

if !InStr(FileExist(ProfilesDir), "D")
	FileCreateDir, %ProfilesDir%

if !FileExist(DefaultProfileFile)
	gosub, BuildDefaultProfile

if !FileExist(SettingsFile)
	{
	IniWrite, Default, %SettingsFile%, Profiles, ActiveProfile
	IniWrite, p, %SettingsFile%, Hotkeys, StartStop
	IniWrite, o, %SettingsFile%, Hotkeys, Reload
	IniWrite, m, %SettingsFile%, Hotkeys, Exit
	IniWrite, 0, %SettingsFile%, GUI, AlwaysOnTop
	IniWrite, 0, %SettingsFile%, GUI, KeepOpen
	IniWrite, 0, %SettingsFile%, GUI, AutoSave
	IniWrite, 0, %SettingsFile%, Meta, FirstRunDone
	}

return

;====================================================================================================;

;====================================================================================================;

LoadSettingsFile:

IniRead, ActiveProfile, %SettingsFile%, Profiles, ActiveProfile, Default
IniRead, TotemGlobal, %SettingsFile%, Totem, Global, 0
IniRead, StartStopKey, %SettingsFile%, Hotkeys, StartStop, p
IniRead, ReloadKey, %SettingsFile%, Hotkeys, Reload, o
IniRead, ExitKey, %SettingsFile%, Hotkeys, Exit, m
IniRead, GuiAlwaysOnTop, %SettingsFile%, GUI, AlwaysOnTop, 0
if (GuiAlwaysOnTop != 1)
	GuiAlwaysOnTop := 0
IniRead, GuiKeepOpen, %SettingsFile%, GUI, KeepOpen, 0
if (GuiKeepOpen != 1)
	GuiKeepOpen := 0
IniRead, GuiAutoSave, %SettingsFile%, GUI, AutoSave, 0
if (GuiAutoSave != 1)
	GuiAutoSave := 0
IniRead, ReadThisAccepted, %SettingsFile%, GUI, ReadThisAccepted, 0
if (ReadThisAccepted != 1)
	ReadThisAccepted := 0
hReadThisLockMsg := 0
IniRead, WebhookURL, %SettingsFile%, Webhook, URL, %A_Space%
if (WebhookURL = "ERROR")
	WebhookURL := ""
IniRead, WebhookOn, %SettingsFile%, Webhook, Enabled, 0
IniRead, WebhookShot, %SettingsFile%, Webhook, Screenshot, 0
IniRead, WebhookSummaryMin, %SettingsFile%, Webhook, SummaryMinutes, 10
IniRead, WebhookStallMin, %SettingsFile%, Webhook, StallMinutes, 10
IniRead, WebhookOnCatch, %SettingsFile%, Webhook, OnCatch, 0
IniRead, WebhookOnAlert, %SettingsFile%, Webhook, OnAlert, 0
if (WebhookOn != 1)
	WebhookOn := 0
if (WebhookShot != 1)
	WebhookShot := 0
if (WebhookOnCatch != 1)
	WebhookOnCatch := 0
if (WebhookOnAlert != 1)
	WebhookOnAlert := 0
if (WebhookSummaryMin < 1)
	WebhookSummaryMin := 10
if (WebhookStallMin < 1)
	WebhookStallMin := 10

ActiveProfileFile := ProfilesDir . "\" . ActiveProfile . ".ini"
if !FileExist(ActiveProfileFile)
	{
	ActiveProfile := "Default"
	ActiveProfileFile := DefaultProfileFile
	IniWrite, Default, %SettingsFile%, Profiles, ActiveProfile
	}

return

;====================================================================================================;

LoadActiveProfile:

ConfigWarnings := ""

for i, f in ProfileFields
	{
	sec := f[1]
	key := f[2]
	def := f[3]
	type := f[4]
	SrcFile := (sec = "Aquarium" or sec = "Keeper" or (TotemGlobal and sec = "Totem")) ? SettingsFile : ActiveProfileFile
	IniRead, val, %SrcFile%, %sec%, %key%, %def%
	if (val = "ERROR" and def = "")
		val := ""
	if (val = "" and def != "")
		val := def
	if (!ProfFieldOk(type, val))
		{
		ConfigWarnings .= key . "`n"
		val := def
		IniWrite, %val%, %SrcFile%, %sec%, %key%
		}
	if (type = "bool")
		val := (val = "true") ? true : false
	%key% := val
	}

TotemSelSanitize()
if (ConfigWarnings != "")
	msgbox, 4144, DeepFish - Config Notice, One or more settings in "%ActiveProfile%.ini" were invalid and have been reset to defaults:`n`n%ConfigWarnings%

gosub, AstraMigrateColours
gosub, RefreshControlModes

return

;====================================================================================================;

ProfFieldOk(type, ByRef val) {
	if (type = "bool")
		return (val = "true" or val = "false")
	if (type = "shakemode")
		{
		if (val = "Click")
			val := "Navigation"
		return (val = "Navigation" or val = "Disabled")
		}
	if (type = "specialrod")
		{
		if (val = "Pinion Aria")
			val := "Pinions Aria"
		return (val = "None" or val = "Pinions Aria" or val = "Requiem" or val = "Darkheart" or val = "Bellona's Waraxe" or val = "Dreambreaker" or val = "Tranquility" or val = "Noiseform" or val = "Verdant Oath" or val = "Lullaby" or val = "Castbound" or val = "Remembrance" or val = "MiguRod" or val = "Halibut Harpoon" or val = "Splitbranch Twig" or val = "Astraenus Serenade" or val = "Tryhard Rod" or val = "Chasm Stalker" or val = "Stellarwave Melody" or val = "Black Fairy" or val = "Recordbreaker")
		}
	if (type = "remembrancemode")
		return (val = "Living" or val = "Departed")
	if (type = "controlmode")
		{
		if (val = "Classic")
			val := "Manual"
		return (val = "Manual" or val = "Precision" or val = "Lines")
		}
	if (type = "castmode")
		return (val = "Normal" or val = "Perfect")
	if (type = "totemsel")
		return (val = "None" or val = "Day" or val = "Night" or val = "Clearcast" or val = "Aurora" or val = "Starfall" or val = "Eclipse" or val = "Tempest" or val = "Windset" or val = "Smokescreen" or val = "Shiny" or val = "Sparkling" or val = "Mutation")
	if (type = "num")
		{
		if val is number
			return true
		return false
		}
	return true
}

MgShareFields() {
	global ProfileFields
	static Cached := ""
	if (IsObject(Cached))
		return Cached
	Cached := []
	for i, f in ProfileFields
		{
		if (f[1] = "Minigame" or f[1] = "Tuning" or f[2] = "FishBarColorTolerance")
			Cached.Push(f)
		}
	return Cached
}

MgShareHash(txt) {
	h := 2166136261
	Loop, Parse, txt
		{
		h := h ^ Asc(A_LoopField)
		h := (h * 16777619) & 0xFFFFFFFF
		}
	return Format("{:04X}", (h ^ (h >> 16)) & 0xFFFF)
}

MgShareSig() {
	sig := ""
	for i, f in MgShareFields()
		sig .= f[2] . ","
	return MgShareHash(sig)
}

BuildDefaultProfile:

for i, f in ProfileFields
	{
	sec := f[1]
	key := f[2]
	val := f[3]
	IniWrite, %val%, %DefaultProfileFile%, %sec%, %key%
	}

return
