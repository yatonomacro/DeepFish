
;====================================================================================================;

SaveSettings:

Gui, Submit, NoHide

BadFields := ""
for i, f in ProfileFields
	{
	var := f[2]
	type := f[4]
	if (type = "num")
		{
		val := %var%
		if val is not number
			BadFields .= var . "`n"
		}
	}
if (BadFields != "")
	{
	msgbox, 4144, DeepFish, One or more fields contain an invalid number and were not saved:`n`n%BadFields%
	return
	}

FileCopy, %ActiveProfileFile%, %ActiveProfileFile%.bak, 1

for i, f in ProfileFields
	{
	sec := f[1]
	key := f[2]
	type := f[4]
	val := %key%
	if (type = "bool")
		val := val ? "true" : "false"
	DstFile := (sec = "Aquarium" or sec = "Keeper" or (TotemGlobal and sec = "Totem")) ? SettingsFile : ActiveProfileFile
	IniWrite, %val%, %DstFile%, %sec%, %key%
	}

HotkeyState := HotkeysArmed ? "On" : "Off"
if (StartStopKeyCtrl != StartStopKey)
	{
	Hotkey, % "$" . StartStopKey, , Off
	StartStopKey := StartStopKeyCtrl
	Hotkey, % "$" . StartStopKey, HotkeyToggle, %HotkeyState%
	}
if (ReloadKeyCtrl != ReloadKey)
	{
	Hotkey, % "$" . ReloadKey, , Off
	ReloadKey := ReloadKeyCtrl
	Hotkey, % "$" . ReloadKey, HotkeyReload, %HotkeyState%
	}
if (ExitKeyCtrl != ExitKey)
	{
	Hotkey, % "$" . ExitKey, , Off
	ExitKey := ExitKeyCtrl
	Hotkey, % "$" . ExitKey, HotkeyExit, %HotkeyState%
	}
IniWrite, %WebhookURL%, %SettingsFile%, Webhook, URL
WhVal := WebhookOn ? 1 : 0
IniWrite, %WhVal%, %SettingsFile%, Webhook, Enabled
WhVal := WebhookShot ? 1 : 0
IniWrite, %WhVal%, %SettingsFile%, Webhook, Screenshot
IniWrite, %WebhookSummaryMin%, %SettingsFile%, Webhook, SummaryMinutes
IniWrite, %WebhookStallMin%, %SettingsFile%, Webhook, StallMinutes
WhVal := WebhookOnCatch ? 1 : 0
IniWrite, %WhVal%, %SettingsFile%, Webhook, OnCatch
WhVal := WebhookOnAlert ? 1 : 0
IniWrite, %WhVal%, %SettingsFile%, Webhook, OnAlert
IniWrite, %StartStopKey%, %SettingsFile%, Hotkeys, StartStop
IniWrite, %ReloadKey%, %SettingsFile%, Hotkeys, Reload
IniWrite, %ExitKey%, %SettingsFile%, Hotkeys, Exit

GuiControl, 1:, SaveStatusText, ✅ Saved
settimer, RestoreSaveButton, -1500
return

RestoreSaveButton:
GuiControl, 1:, SaveStatusText, 💾 Save

return

;====================================================================================================;

ProfileSelect:

GuiControlGet, NewProfileChoice, 1:, ProfileSelect
if (NewProfileChoice = "" or NewProfileChoice = ActiveProfile)
	return
ActiveProfile := NewProfileChoice
ActiveProfileFile := ProfilesDir . "\" . ActiveProfile . ".ini"
IniWrite, %ActiveProfile%, %SettingsFile%, Profiles, ActiveProfile
gosub, LoadActiveProfile
gosub, RefreshGuiFields
return

;====================================================================================================;

ProfileNew:

Gui, 1:-AlwaysOnTop
InputBox, NewProfileName, New Profile, Enter a name for the new profile:, , 300, 130
if (GuiAlwaysOnTop)
	Gui, 1:+AlwaysOnTop
if ErrorLevel
	return
NewProfileName := Trim(NewProfileName)
if (NewProfileName = "")
	return
if RegExMatch(NewProfileName, "[\\/:*?""<>|]")
	{
	msgbox, 4144, DeepFish, Profile names can't contain \ / : * ? " < > |
	return
	}
NewProfileFile := ProfilesDir . "\" . NewProfileName . ".ini"
if FileExist(NewProfileFile)
	{
	msgbox, 4144, DeepFish, A profile named "%NewProfileName%" already exists.
	return
	}
for i, f in ProfileFields
	{
	sec := f[1]
	key := f[2]
	def := f[3]
	IniWrite, %def%, %NewProfileFile%, %sec%, %key%
	}
ActiveProfile := NewProfileName
ActiveProfileFile := NewProfileFile
IniWrite, %ActiveProfile%, %SettingsFile%, Profiles, ActiveProfile
gosub, LoadActiveProfile
gosub, RefreshProfileList
gosub, RefreshGuiFields

return

;====================================================================================================;

ProfileDuplicate:

Gui, 1:-AlwaysOnTop
InputBox, NewProfileName, Duplicate Profile, Enter a name for the copy of "%ActiveProfile%":, , 320, 130
if (GuiAlwaysOnTop)
	Gui, 1:+AlwaysOnTop
if ErrorLevel
	return
NewProfileName := Trim(NewProfileName)
if (NewProfileName = "")
	return
if RegExMatch(NewProfileName, "[\\/:*?""<>|]")
	{
	msgbox, 4144, DeepFish, Profile names can't contain \ / : * ? " < > |
	return
	}
NewProfileFile := ProfilesDir . "\" . NewProfileName . ".ini"
if FileExist(NewProfileFile)
	{
	msgbox, 4144, DeepFish, A profile named "%NewProfileName%" already exists.
	return
	}
FileCopy, %ActiveProfileFile%, %NewProfileFile%
ActiveProfile := NewProfileName
ActiveProfileFile := NewProfileFile
IniWrite, %ActiveProfile%, %SettingsFile%, Profiles, ActiveProfile
gosub, LoadActiveProfile
gosub, RefreshProfileList
gosub, RefreshGuiFields

return

;====================================================================================================;

ProfileDelete:

ProfileCount := 0
Loop, Files, %ProfilesDir%\*.ini
	ProfileCount++
if (ActiveProfile = "Default")
	{
	msgbox, 4144, DeepFish, The Default profile can't be deleted.
	return
	}
if (ProfileCount <= 1)
	{
	msgbox, 4144, DeepFish, You can't delete the only remaining profile.
	return
	}
MsgBox, 4100, DeepFish, Delete profile "%ActiveProfile%"? This can't be undone.
IfMsgBox, No
	return
FileDelete, %ActiveProfileFile%
ActiveProfile := "Default"
ActiveProfileFile := DefaultProfileFile
IniWrite, %ActiveProfile%, %SettingsFile%, Profiles, ActiveProfile
gosub, LoadActiveProfile
gosub, RefreshProfileList
gosub, RefreshGuiFields

return
