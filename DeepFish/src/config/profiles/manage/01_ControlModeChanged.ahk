
;====================================================================================================;

ControlModeChanged:
GuiControlGet, ControlMode, , ControlMode
TargetSection := "Minigame"
gosub, ShowSection
gosub, QueueAutoSave
return

;====================================================================================================;

RefreshProfileList:

ProfileNames := "|"
Loop, Files, %ProfilesDir%\*.ini
	{
	SplitPath, A_LoopFileName, , , , NameNoExt
	ProfileNames .= NameNoExt . "|"
	}
GuiControl, 1:, ProfileSelect, %ProfileNames%
GuiControl, 1:ChooseString, ProfileSelect, %ActiveProfile%

return

;====================================================================================================;


;====================================================================================================;
;====================================================================================================;

MgCopyCode:

Gui, 1:Submit, NoHide
MgShareBad := ""
MgShareOut := "DF1;" . MgShareSig()
for MgShareI, MgShareF in MgShareFields()
	{
	MgShareK := MgShareF[2]
	MgShareV := %MgShareK%
	if (InStr(MgShareV, ";"))
		MgShareBad .= MgShareK . "`n"
	MgShareOut .= ";" . MgShareV
	}
if (MgShareBad != "")
	{
	msgbox, 4144, DeepFish, A settings code cannot hold a semicolon, and these fields contain one:`n`n%MgShareBad%`nTake the semicolons out, then copy again.
	return
	}
MgShareOut .= ";" . MgShareHash(MgShareOut)
clipboard := MgShareOut
MgCodeCue("✅ Code copied to clipboard")
settimer, MgShareStatusClear, -4000
return

;====================================================================================================;

MgCodeBoxChanged:
GuiControlGet, MgShareIn, 1:, MgCodeBox
MgCodeBoxLen := StrLen(MgShareIn)
MgCodeBoxJump := MgCodeBoxLen - MgCodeBoxPrevLen
MgCodeBoxPrevLen := MgCodeBoxLen
if (MgCodeBoxLen = 0 or MgCodeBoxJump < 10)
	return
gosub, MgApplyCode
MgCodeBoxPrevLen := 0
GuiControl, 1:, MgCodeBox,
return

;====================================================================================================;

MgApplyCode:

MgShareIn := StrReplace(MgShareIn, "`r", "")
MgShareIn := StrReplace(MgShareIn, "`n", "")
MgShareIn := StrReplace(MgShareIn, "`t", "")
MgShareIn := Trim(MgShareIn)
MgShareFlds := MgShareFields()
MgShareParts := StrSplit(MgShareIn, ";")
MgShareErr := ""
if (MgShareIn = "")
	MgShareErr := "That box is empty. Copy a settings code first, then paste it into the box."
else if (MgShareParts.MaxIndex() < 3 or MgShareParts[1] != "DF1")
	MgShareErr := "That is not a DeepFish settings code. A code starts with DF1 and is one long line of text."
else if (MgShareParts.MaxIndex() != MgShareFlds.MaxIndex() + 3 or MgShareParts[2] != MgShareSig())
	MgShareErr := "That code was made by a different version of DeepFish, so it cannot be read safely. Ask for a code from someone on this version."
else
	{
	MgShareChk := MgShareParts[MgShareParts.MaxIndex()]
	MgShareBody := SubStr(MgShareIn, 1, StrLen(MgShareIn) - StrLen(MgShareChk) - 1)
	if (MgShareChk != MgShareHash(MgShareBody))
		MgShareErr := "That code is damaged or was cut short. Copy the whole thing again and make sure nothing is missing."
	}

if (MgShareErr = "")
	{
	MgShareBad := ""
	for MgShareI, MgShareF in MgShareFlds
		{
		MgShareV := MgShareParts[MgShareI + 2]
		if (!ProfFieldOk(MgShareF[4], MgShareV))
			MgShareBad .= MgShareF[2] . "`n"
		MgShareNew%MgShareI% := MgShareV
		}
	if (MgShareBad != "")
		MgShareErr := "That code holds values this version does not accept, so nothing was changed:`n`n" . MgShareBad
	}

if (MgShareErr != "")
	{
	msgbox, 4144, DeepFish, %MgShareErr%
	return
	}

for MgShareI, MgShareF in MgShareFlds
	{
	MgShareK := MgShareF[2]
	%MgShareK% := MgShareNew%MgShareI%
	}

gosub, AstraMigrateColours
gosub, RefreshGuiFields
gosub, RefreshControlModes
gosub, CMRefresh
gosub, ShowSection
gosub, SaveSettings
MgCodeCue("✅ Code applied and saved")
settimer, MgShareStatusClear, -5000
return

;====================================================================================================;

MgShareStatusClear:
MgCodeCue("Paste minigame code here")
return

;====================================================================================================;

MgRestoreDefaults:
MgDefAlso := {FishBarColorTolerance: 1, PerfectGreenColor: 1, PerfectWhiteColor: 1}
for i, f in ProfileFields
	{
	if (f[1] != "Minigame" and f[1] != "Rods" and !MgDefAlso.HasKey(f[2]))
		continue
	key := f[2]
	%key% := (f[4] = "bool") ? (f[3] = "true") : f[3]
	}
gosub, RefreshGuiFields
gosub, RefreshControlModes
gosub, CMRefresh
gosub, ShowSection
gosub, SaveSettings
return

;====================================================================================================;

RefreshGuiFields:

for i, f in ProfileFields
	{
	key := f[2]
	type := f[4]
	val := %key%
	if (type = "bool")
		{
		chkval := val ? 1 : 0
		GuiControl, 1:, %key%, %chkval%
		}
	else if (type = "shakemode" or type = "controlmode" or type = "castmode" or type = "specialrod"
		or type = "remembrancemode" or type = "totemsel")
		{
		GuiControl, 1:ChooseString, %key%, %val%
		}
	else
		GuiControl, 1:, %key%, %val%
	}

TotemSelSanitize()
TotemListsRefresh()
gosub, RefreshSwatches
gosub, RefreshCameraLock

if (TargetSection != "")
	{
	gosub, ApplyCastModeLocks
	gosub, ShowSection
	}

return
