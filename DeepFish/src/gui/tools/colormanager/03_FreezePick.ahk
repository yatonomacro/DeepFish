
;----------------------------------------------------------------------------------------------------
;----------------------------------------------------------------------------------------------------

FreezePick:
if (FreezeActive)
	return
FreezeActive := true
FreezePicked := ""

SysGet, FrzVX, 76
SysGet, FrzVY, 77
SysGet, FrzVW, 78
SysGet, FrzVH, 79
if (FrzVW < 1)
	{
	FrzVX := 0
	FrzVY := 0
	FrzVW := A_ScreenWidth
	FrzVH := A_ScreenHeight
	}

Gui, 1:Hide

if (hFullBM)
	{
	DllCall("DeleteObject", "Ptr", hFullBM)
	hFullBM := 0
	}
if (hFullMemDC)
	{
	DllCall("DeleteDC", "Ptr", hFullMemDC)
	hFullMemDC := 0
	}
hFrzScreenDC := DllCall("GetDC", "Ptr", 0, "Ptr")
hFullMemDC := DllCall("CreateCompatibleDC", "Ptr", hFrzScreenDC, "Ptr")
VarSetCapacity(FrzBMI, 40, 0)
NumPut(40, FrzBMI, 0, "UInt")
NumPut(FrzVW, FrzBMI, 4, "Int")
NumPut(-FrzVH, FrzBMI, 8, "Int")
NumPut(1, FrzBMI, 12, "UShort")
NumPut(32, FrzBMI, 14, "UShort")
NumPut(0, FrzBMI, 16, "UInt")
hFullBM := DllCall("CreateDIBSection", "Ptr", hFrzScreenDC, "Ptr", &FrzBMI, "UInt", 0, "Ptr*", pFullBits, "Ptr", 0, "UInt", 0, "Ptr")
DllCall("SelectObject", "Ptr", hFullMemDC, "Ptr", hFullBM)
DllCall("BitBlt", "Ptr", hFullMemDC, "Int", 0, "Int", 0, "Int", FrzVW, "Int", FrzVH
	, "Ptr", hFrzScreenDC, "Int", FrzVX, "Int", FrzVY, "UInt", 0x00CC0020)
DllCall("ReleaseDC", "Ptr", 0, "Ptr", hFrzScreenDC)
Gui, 1:Show, NoActivate

FrzWhat := CMTargetLabel.HasKey(FreezeTarget) ? CMTargetLabel[FreezeTarget] : FreezeTarget
gosub, FrzBuildMenu
if (!RobloxHwnd)
	gosub, ResolveRoblox
FrzMonL := 0
FrzMonT := 0
FrzMonW := A_ScreenWidth
FrzMonH := A_ScreenHeight
if (RobloxHwnd)
	{
	RobloxClientRect(RobloxHwnd, FrzRx, FrzRy, FrzRw, FrzRh)
	FrzRcx := FrzRx + (FrzRw // 2)
	FrzRcy := FrzRy + (FrzRh // 2)
	SysGet, FrzMonN, MonitorCount
	Loop, %FrzMonN%
		{
		SysGet, FrzM, Monitor, %A_Index%
		if (FrzRcx >= FrzMLeft and FrzRcx < FrzMRight and FrzRcy >= FrzMTop and FrzRcy < FrzMBottom)
			{
			FrzMonL := FrzMLeft
			FrzMonT := FrzMTop
			FrzMonW := FrzMRight - FrzMLeft
			FrzMonH := FrzMBottom - FrzMTop
			break
			}
		}
	}
FrzBW := FrzMonW - 220
if (FrzBW > 1060)
	FrzBW := 1060
if (FrzBW < 420)
	FrzBW := 420
FrzBX := FrzMonL + ((FrzMonW - FrzBW) // 2) - FrzVX
FrzBY := FrzMonT + 54 - FrzVY
FrzTX := FrzBX + 28
FrzTW := FrzBW - 56
Gui, Frz:New, +AlwaysOnTop -Caption +ToolWindow +HwndhFrzGui
Gui, Frz:Color, 000000
Gui, Frz:Margin, 0, 0
Gui, Frz:Add, Picture, x0 y0 w%FrzVW% h%FrzVH%, HBITMAP:%hFullBM%
FrzR1 := FrzBY + 22
FrzR2 := FrzBY + 62
FrzR3 := FrzBY + 92
FrzR4 := FrzBY + 122
Gui, Frz:Add, Progress, x%FrzBX% y%FrzBY% w%FrzBW% h158 Background0A0E16, 0
FrzExitW := 268
FrzHintW := FrzTW - FrzExitW
FrzExitX := FrzTX + FrzHintW
Gui, Frz:Font, s9 Bold cFF6B6B, Segoe UI
Gui, Frz:Add, Text, x%FrzTX% y%FrzR1% w%FrzTW% h20 BackgroundTrans, ❄   SCREEN FROZEN
Gui, Frz:Font, s20 Bold cFF4D4D, Segoe UI
Gui, Frz:Add, Text, x%FrzTX% y%FrzR2% w%FrzTW% h34 BackgroundTrans vFrzTitle, %FrzWhat%
Gui, Frz:Font, s10 Bold cFFD479, Segoe UI
Gui, Frz:Add, Text, x%FrzTX% y%FrzR3% w%FrzTW% h22 BackgroundTrans vFrzMenuTx, %FrzMenu%
Gui, Frz:Font, s10 Norm c9FB4D0, Segoe UI
Gui, Frz:Add, Text, x%FrzTX% y%FrzR4% w%FrzHintW% h24 BackgroundTrans vFrzCount, Click the color in game  ·  number keys switch
Gui, Frz:Font, s10 Bold cFF4D4D, Segoe UI
Gui, Frz:Add, Text, x%FrzExitX% y%FrzR4% w%FrzExitW% h24 BackgroundTrans, Right-click or Esc to finish
Gui, Frz:Show, x%FrzVX% y%FrzVY% w%FrzVW% h%FrzVH%, DeepFishFreeze

LoupeSrc := 25
LoupeZoom := 7
LoupeImgW := LoupeSrc * LoupeZoom
LoupeW := LoupeImgW + 12
LoupeH := LoupeImgW + 12 + 28
Gui, Loupe:New, +AlwaysOnTop -Caption +ToolWindow +E0x8000020 +HwndhLoupeGui
Gui, Loupe:Color, 0B0E14
Gui, Loupe:Margin, 0, 0
Gui, Loupe:Show, x0 y0 w%LoupeW% h%LoupeH% NoActivate, DeepFishLoupe
hLoupeRgn := DllCall("CreateRoundRectRgn", "Int", 0, "Int", 0, "Int", LoupeW+1, "Int", LoupeH+1, "Int", 12, "Int", 12, "Ptr")
DllCall("SetWindowRgn", "Ptr", hLoupeGui, "Ptr", hLoupeRgn, "Int", true)

hLoupeDC := DllCall("GetDC", "Ptr", hLoupeGui, "Ptr")
hLoupeMem := DllCall("CreateCompatibleDC", "Ptr", hLoupeDC, "Ptr")
hLoupeBM := DllCall("CreateCompatibleBitmap", "Ptr", hLoupeDC, "Int", LoupeW, "Int", LoupeH, "Ptr")
hLoupeOldBM := DllCall("SelectObject", "Ptr", hLoupeMem, "Ptr", hLoupeBM, "Ptr")
DllCall("ReleaseDC", "Ptr", hLoupeGui, "Ptr", hLoupeDC)
hLoupeFont := DllCall("CreateFont", "Int", -14, "Int", 0, "Int", 0, "Int", 0, "Int", 700
	, "UInt", 0, "UInt", 0, "UInt", 0, "UInt", 1, "UInt", 0, "UInt", 0, "UInt", 0, "UInt", 0, "Str", "Consolas", "Ptr")

CoordMode, Mouse, Screen
FrzCancelled := false
FrzAdded := 0
FrzForceZ := true
Loop
	{
	if (GetKeyState("Escape", "P") or GetKeyState("RButton", "P"))
		{
		FrzCancelled := (FrzAdded = 0)
		while GetKeyState("RButton", "P")
			sleep 5
		break
		}
	FrzSwitch := 0
	Loop, % CMTargetKeys.MaxIndex()
		{
		if (A_Index <= 9 and GetKeyState(A_Index, "P"))
			{
			FrzSwitch := A_Index
			break
			}
		}
	if (FrzSwitch)
		{
		while GetKeyState(FrzSwitch, "P")
			sleep 5
		FreezeTarget := CMTargetKeys[FrzSwitch]
		CMSel := FreezeTarget
		FrzWhat := CMTargetLabel[FreezeTarget]
		FrzAdded := 0
		gosub, FrzBuildMenu
		GuiControl, Frz:, FrzTitle, %FrzWhat%
		GuiControl, Frz:, FrzMenuTx, %FrzMenu%
		GuiControl, Frz:, FrzCount, % FrzWhat . " already has " . ColCount(%FreezeTarget%) . "  ·  click to add more"
		FrzForceZ := true
		}
	MouseGetPos, FrzMx, FrzMy
	FreezePaintLoupe(FrzMx, FrzMy, FrzForceZ)
	FrzForceZ := false
	if GetKeyState("LButton", "P")
		{
		while GetKeyState("LButton", "P")
			sleep 5
		FrzForceZ := true
		FrzHex := FreezePixelAt(FrzMx, FrzMy)
		if (FrzHex != "" and FreezeTarget != "")
			{
			FrzBefore := ColCount(%FreezeTarget%)
			if (FreezeMode = "add")
				CMStore(FreezeTarget, ColListAdd(%FreezeTarget%, FrzHex))
			else
				CMStore(FreezeTarget, FrzHex)
			FrzAfter := ColCount(%FreezeTarget%)
			FreezePicked := FrzHex
			if (FrzAfter > FrzBefore)
				{
				FrzAdded := FrzAdded + 1
				GuiControl, Frz:, FrzCount, % "added " . FrzAdded . "   (" . FrzAfter . " on this color)   last " . FrzHex
				}
			else
				GuiControl, Frz:, FrzCount, % "added " . FrzAdded . "   " . FrzHex . " was already in the list"
			}
		}
	sleep 12
	}
CoordMode, Mouse, Client
