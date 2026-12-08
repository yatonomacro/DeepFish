
KeeperPickPos:
Gui, Hide
Sleep 250
CoordMode, Mouse, Screen
CoordMode, ToolTip, Screen
KbPickCancel := false
KbPx := 0
KbPy := 0
Loop
	{
	if GetKeyState("Escape", "P")
		{
		KbPickCancel := true
		break
		}
	if GetKeyState("u", "P")
		{
		MouseGetPos, KbPx, KbPy
		while GetKeyState("u", "P")
			Sleep 20
		break
		}
	MouseGetPos, KbMx, KbMy
	ToolTip, %KbPickMsg%, % KbMx + 26, % KbMy + 30, 20
	Sleep 25
	}
ToolTip, , , , 20
CoordMode, Mouse, Client
CoordMode, ToolTip, Relative
if (!KbPickCancel)
	{
	if (!RobloxHwnd or !WinExist("ahk_id " . RobloxHwnd))
		{
		WinGet, RobloxHwnd, ID, ahk_exe RobloxPlayerBeta.exe
		if (!RobloxHwnd)
			WinGet, RobloxHwnd, ID, Roblox
		}
	if (!RobloxHwnd)
		{
		msgbox, 4144, DeepFish, Could not find the Roblox window, so that position cannot be saved.`n`nStart Roblox first, then set the positions again.
		Gui, Show
		TargetSection := "Keeper"
		gosub, ShowSection
		gosub, KeeperRefreshSpots
		return
		}
	VarSetCapacity(KbPt, 8, 0)
	NumPut(KbPx, KbPt, 0, "Int")
	NumPut(KbPy, KbPt, 4, "Int")
	DllCall("ScreenToClient", "Ptr", RobloxHwnd, "Ptr", &KbPt)
	KbCliX := NumGet(KbPt, 0, "Int")
	KbCliY := NumGet(KbPt, 4, "Int")
	VarSetCapacity(KbRc, 16, 0)
	DllCall("GetClientRect", "Ptr", RobloxHwnd, "Ptr", &KbRc)
	KbCw := NumGet(KbRc, 8, "Int")
	KbCh := NumGet(KbRc, 12, "Int")
	if (KbCliX < 0 or KbCliY < 0 or KbCliX >= KbCw or KbCliY >= KbCh)
		{
		msgbox, 4144, DeepFish, That spot is outside the Roblox window, so it was not saved.`n`nThe game window is %KbCw% x %KbCh%, and you picked %KbCliX%`, %KbCliY% inside it.`n`nPut Roblox on the screen you macro on, open your inventory there, and pick the button on that same screen.
		Gui, Show
		TargetSection := "Keeper"
		gosub, ShowSection
		gosub, KeeperRefreshSpots
		return
		}
	if (KbPickWhat = "enchant")
		{
		KeeperEnchantX := KbCliX
		KeeperEnchantY := KbCliY
		}
	else
		{
		KeeperConfirmX := KbCliX
		KeeperConfirmY := KbCliY
		}
	gosub, QueueAutoSave
	}
Gui, Show
TargetSection := "Keeper"
gosub, ShowSection
gosub, KeeperRefreshSpots
return

KeeperStatusTick:
if (KbBusy)
	KbLine := "Running now - " . KbStatus . "..."
else if (!KeeperAuto)
	KbLine := "Off."
else if (KeeperRelicKey = "")
	KbLine := "Set a relic hotbar key to enable."
else if (!MacroRunning)
	KbLine := "Waiting for the macro to start."
else
	{
	KbLeft := Round(KeeperEveryCatches) - KbCatches
	if (KbLeft < 0)
		KbLeft := 0
	KbLine := KbLeft . " more catches until the next recharge."
	}
if (KbLastResult != "")
	KbLine .= "   Last: " . KbLastResult . "."
GuiControl, 1:, KbStatLine, %KbLine%
return
