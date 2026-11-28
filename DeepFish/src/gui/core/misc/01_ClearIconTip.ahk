
;====================================================================================================;

ClearIconTip:
MouseGetPos, , , , HoverCtrlHwnd, 2
if (!IconTips.HasKey(HoverCtrlHwnd))
	{
	ToolTip, , , , 3
	SetTimer, ClearIconTip, Off
	}
return

;====================================================================================================;

ColorFieldChanged:
ColFieldName := A_GuiControl
if (InStr(",PerfectGreenColor,PerfectWhiteColor,FishColor,NoteColor,BarLeftColor,BarRightColor,ArrowColor,TryhardBarColors,TryhardFishColors,TryhardTrackColors,CastboundBarColors,CastboundFishColors,CastboundTrackColors,StellarBarColors,StellarFishColors,StellarHeadColors,", "," . ColFieldName . ","))
	{
	GuiControlGet, ColFieldVal, 1:, %ColFieldName%
	if (!ErrorLevel)
		%ColFieldName% := ColFieldVal
	}
gosub, RefreshSwatches
gosub, QueueAutoSave
return

QueueAutoSave:
if (GuiAutoSave)
	settimer, AutoSaveNow, -1200
return

AutoSaveNow:
if (!GuiAutoSave)
	return
gosub, SaveSettings
return

RefreshSwatches:
SwFish := Format("{:06X}", ColMain(FishColor))
if (!ColCount(FishColor))
	SwFish := "202020"
GuiControl, 1:+Background%SwFish%, FishColorSwatch
SwNote := Format("{:06X}", ColMain(NoteColor))
if (!ColCount(NoteColor))
	SwNote := "202020"
GuiControl, 1:+Background%SwNote%, NoteColorSwatch
SwLeft := Format("{:06X}", ColMain(BarLeftColor))
if (!ColCount(BarLeftColor))
	SwLeft := "202020"
GuiControl, 1:+Background%SwLeft%, BarLeftColorSwatch
SwRight := Format("{:06X}", ColMain(BarRightColor))
if (!ColCount(BarRightColor))
	SwRight := "202020"
GuiControl, 1:+Background%SwRight%, BarRightColorSwatch
SwArrow := Format("{:06X}", ColMain(ArrowColor))
if (!ColCount(ArrowColor))
	SwArrow := "202020"
GuiControl, 1:+Background%SwArrow%, ArrowColorSwatch
SwCastG := Format("{:06X}", ColMain(PerfectGreenColor))
if (!ColCount(PerfectGreenColor))
	SwCastG := "202020"
GuiControl, 1:+Background%SwCastG%, CastGreenSwatch
SwCastW := Format("{:06X}", ColMain(PerfectWhiteColor))
if (!ColCount(PerfectWhiteColor))
	SwCastW := "202020"
GuiControl, 1:+Background%SwCastW%, CastWhiteSwatch
for SwI, SwK in ["TryhardBarColors","TryhardFishColors","TryhardTrackColors","CastboundBarColors","CastboundFishColors","CastboundTrackColors","StellarBarColors","StellarFishColors","StellarHeadColors"]
	{
	SwV := Format("{:06X}", ColMain(%SwK%))
	if (!ColCount(%SwK%))
		SwV := "202020"
	GuiControl, 1:+Background%SwV%, %SwK%Swatch
	}
return

;====================================================================================================;


;====================================================================================================;

ClearDumpTip:
tooltip, , , , 3
return

ToggleAlwaysOnTop:
GuiControlGet, GuiAlwaysOnTop,, GuiAlwaysOnTop
if (GuiAlwaysOnTop)
	Gui, +AlwaysOnTop
else
	Gui, -AlwaysOnTop
IniWrite, %GuiAlwaysOnTop%, %SettingsFile%, GUI, AlwaysOnTop
return

ToggleKeepOpen:
GuiControlGet, GuiKeepOpen,, GuiKeepOpen
IniWrite, %GuiKeepOpen%, %SettingsFile%, GUI, KeepOpen
return

ToggleAutoSave:
GuiControlGet, GuiAutoSave, 1:, GuiAutoSave
IniWrite, %GuiAutoSave%, %SettingsFile%, GUI, AutoSave
if (GuiAutoSave)
	gosub, SaveSettings
return

RevertSettings:
if !FileExist(ActiveProfileFile . ".bak")
	{
	GuiControl, 1:, SaveStatusText, ↶ none
	settimer, RestoreSaveButton, -1500
	return
	}
FileCopy, %ActiveProfileFile%.bak, %ActiveProfileFile%, 1
gosub, LoadActiveProfile
gosub, RefreshGuiFields
gosub, RefreshSwatches
GuiControl, 1:, SaveStatusText, ↶ undone
settimer, RestoreSaveButton, -1500
return

ShowGuiFromTray:
gosub, DisarmHotkeys
Gui, Show
return

GuiClose:
gosub, DoExit
return

GuiEscape:
return
