
;====================================================================================================;

DetTestToggle:
if (DetTesting)
	{
	DetTesting := false
	SetTimer, DetTestTick, Off
	GuiControl, 1:, DetTestBtn, ▶  Test detection
	GuiControl, 1:, DetTestOut, Test stopped.
	Loop, 20
		tooltip, , , , %A_Index%
	return
	}
if (MacroRunning)
	{
	GuiControl, 1:, DetTestOut, Stop the macro first - the test needs the capture to itself.
	return
	}
DetTesting := true
Loop, 20
	tooltip, , , , %A_Index%
GuiControl, 1:, DetTestBtn, ⏹  Stop test
SetTimer, DetTestTick, 250
return

DetTestTick:
if (!DetTesting or TargetSection != "Minigame" or MacroRunning)
	{
	DetTesting := false
	SetTimer, DetTestTick, Off
	GuiControl, 1:, DetTestBtn, ▶  Test detection
	Loop, 20
		tooltip, , , , %A_Index%
	return
	}
gosub, ResolveRoblox
if (!RobloxHwnd)
	{
	GuiControl, 1:, DetTestOut, Roblox is not open.
	return
	}
gosub, Calculations
gosub, CaptureFishBar
if (SpecialRod = "Stellarwave Melody")
	{
	if (!SwReady)
		SwSetup()
	SwApplyColours()
	}
DetC := MgDetect()
DetTxt := "Bar " . (MgSawBar ? "✔" : "✘")
DetTxt .= "    Fish line " . (MgSawFish ? "✔" : "✘")
DetTxt .= "    Arrow " . ((MgSawArrow or FindArrowX() >= 0) ? "✔" : "✘")
DetTxt .= "    →  " . DetC . "%"
if (DetC >= 90)
	DetTxt .= "  solid"
else if (DetC >= 55)
	DetTxt .= "  usable"
else if (DetC > 0)
	DetTxt .= "  weak - re-pick colors"
else
	DetTxt .= "  nothing seen"
GuiControl, 1:, DetTestOut, %DetTxt%
return

;====================================================================================================;

RefreshControlModes:
if (SpecialRod = "Noiseform")
	CmList := "Precision"
else
if (SpecialRod = "Darkheart" or SpecialRod = "Pinions Aria" or SpecialRod = "Lullaby"
	or SpecialRod = "Castbound" or SpecialRod = "Black Fairy")
	CmList := "Lines"
else if (SpecialRod = "Remembrance")
	CmList := "Lines|Precision"
else if (SpecialRod = "MiguRod" or SpecialRod = "Halibut Harpoon" or SpecialRod = "Tryhard Rod" or SpecialRod = "Stellarwave Melody" or SpecialRod = "Recordbreaker")
	CmList := "Precision"
else if (SpecialRod = "Requiem" or SpecialRod = "Bellona's Waraxe" or SpecialRod = "Dreambreaker"
	or SpecialRod = "Verdant Oath")
	CmList := "Lines|Precision"
else
	CmList := "Manual|Precision|Lines"
if (!InStr("|" . CmList . "|", "|" . ControlMode . "|"))
	{
	sp := InStr(CmList, "|")
	ControlMode := sp ? SubStr(CmList, 1, sp - 1) : CmList
	}
if (ControlModeDdl)
	{
	GuiControl, 1:, ControlMode, % "|" . CmList
	GuiControl, 1:ChooseString, ControlMode, %ControlMode%
	}
gosub, CMApplyTargets
return
