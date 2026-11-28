
;====================================================================================================;

VersionsClick:
TargetSection := "Versions"
gosub, ShowSection
return

;====================================================================================================;

OpenDiscord:
Run, https://discord.gg/9dkmX6pAZd
return

OpenYouTube:
Run, https://www.youtube.com/@yatoark
return

OpenAsphalt:
Run, https://www.youtube.com/@AsphaltCake
return

;====================================================================================================;

SidebarClick:
TargetSection := SubStr(A_GuiControl, 4)
gosub, ShowSection
return

;====================================================================================================;

ReadThisAccept:
GuiControlGet, ReadThisChk, 1:, ReadThisChk
ReadThisAccepted := ReadThisChk ? 1 : 0
IniWrite, %ReadThisAccepted%, %SettingsFile%, GUI, ReadThisAccepted
gosub, ApplyReadThisLock
if (hReadThisLockMsg)
	{
	if (ReadThisAccepted)
		rtMsg := "✔  Unlocked - you can use every tab and Start."
	else
		rtMsg := "🔒  Locked - tick the box below to unlock the other tabs and Start."
	SpecialBrushes[hReadThisLockMsg] := {brush: hBrushBG, text: ReadThisAccepted ? ColorMutedBGR : ColorRedBGR}
	GuiControl, 1:, %hReadThisLockMsg%, %rtMsg%
	}
if (ReadThisAccepted)
	{
	TargetSection := "General"
	gosub, ShowSection
	}
return

ReadThisLockedNotice:
if (!WinExist("DeepFish BETA"))
	Gui, 1:Show
TargetSection := "ReadThis"
gosub, ShowSection
msgbox, 4144, DeepFish, Read the READ THIS page first`, then tick the box under its title to unlock Start and the other tabs.
return

ApplyReadThisLock:
for rtI, rtD in NavDefs
	{
	rtK := rtD[1]
	if (rtK = "ReadThis" or !NavHwnd.HasKey(rtK))
		continue
	GuiControl, % (ReadThisAccepted ? "1:Show" : "1:Hide"), % NavHwnd[rtK]
	GuiControl, % (ReadThisAccepted ? "1:Show" : "1:Hide"), % NavHwnd["bar" . rtK]
	}
if (hVersionsBtn)
	GuiControl, % (ReadThisAccepted ? "1:Show" : "1:Hide"), %hVersionsBtn%
return

;====================================================================================================;

MiniTabClick:
MiniTab := (A_GuiControl = "MiniTabColors") ? "Colors" : "Setup"
TargetSection := "Minigame"
gosub, ShowSection
return
