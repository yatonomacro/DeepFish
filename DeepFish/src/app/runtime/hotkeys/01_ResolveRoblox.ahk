
;====================================================================================================;

ResolveRoblox:
RobloxHwnd := 0
WinGet, RobloxHwnd, ID, ahk_exe RobloxPlayerBeta.exe
if (!RobloxHwnd)
	{
	SetTitleMatchMode, 3
	WinGet, RobloxHwnd, ID, Roblox
	SetTitleMatchMode, 2
	}
return

;====================================================================================================;

Calculations:
if (!RobloxHwnd)
	gosub, ResolveRoblox
RobloxClientRect(RobloxHwnd, WindowLeft, WindowTop, WindowWidth, WindowHeight)

AqNavX := (WindowWidth // 2) + 101
AqNavY := 29

CameraCheckLeft := WindowWidth/2.8444
CameraCheckRight := WindowWidth/1.5421
CameraCheckTop := WindowHeight/1.28
CameraCheckBottom := WindowHeight

ClickShakeLeft := WindowWidth * ClampPct(ShakeAreaLeftPct, 0, 99) / 100
ClickShakeRight := WindowWidth * ClampPct(ShakeAreaRightPct, 1, 100) / 100
ClickShakeTop := WindowHeight * ClampPct(ShakeAreaTopPct, 0, 99) / 100
ClickShakeBottom := WindowHeight * ClampPct(ShakeAreaBottomPct, 1, 100) / 100
if (ClickShakeRight <= ClickShakeLeft)
	ClickShakeRight := ClickShakeLeft + 1
if (ClickShakeBottom <= ClickShakeTop)
	ClickShakeBottom := ClickShakeTop + 1

if (SpecialRod = "Bellona's Waraxe")
	{
	FishBarLeft := WindowWidth * 0.05
	FishBarRight := WindowWidth * 0.95
	}
else
	{
	FishBarLeft := WindowWidth/3.3160
	FishBarRight := WindowWidth/1.4317
	}
FishBarTop := WindowHeight/1.1871
FishBarBottom := WindowHeight/1.1512

if (SpecialRod = "Remembrance")
	{
	FishBarTop := WindowHeight/1.2318
	FishBarBottom := WindowHeight/1.1862
	}
if (SpecialRod = "Stellarwave Melody")
	{
	FishBarLeft := WindowWidth * 0.22
	FishBarRight := WindowWidth * 0.78
	FishBarTop := WindowHeight * 0.795
	FishBarBottom := WindowHeight * 0.945
	}
TrackLeft := FishBarLeft
TrackRight := FishBarRight
if (SpecialRod = "Stellarwave Melody")
	{
	TrackLeft := WindowWidth * 0.245
	TrackRight := WindowWidth * 0.755
	}

FishBarTooltipHeight := WindowHeight/1.0626

gosub, SetupCapture

ResolutionScaling := 2560/WindowWidth

LookDownX := WindowWidth/2
LookDownY := WindowHeight/4

runtimeS := 0
runtimeM := 0
runtimeH := 0

TooltipX := WindowWidth/20
Tooltip1 := (WindowHeight/2)-(20*9)
Tooltip2 := (WindowHeight/2)-(20*8)
Tooltip3 := (WindowHeight/2)-(20*7)
Tooltip4 := (WindowHeight/2)-(20*6)
Tooltip5 := (WindowHeight/2)-(20*5)
Tooltip6 := (WindowHeight/2)-(20*4)
Tooltip7 := (WindowHeight/2)-(20*3)
Tooltip8 := (WindowHeight/2)-(20*2)
Tooltip9 := (WindowHeight/2)-(20*1)
Tooltip10 := (WindowHeight/2)
Tooltip11 := (WindowHeight/2)+(20*1)
Tooltip12 := (WindowHeight/2)+(20*2)
Tooltip13 := (WindowHeight/2)+(20*3)
Tooltip14 := (WindowHeight/2)+(20*4)
Tooltip15 := (WindowHeight/2)+(20*5)
Tooltip16 := (WindowHeight/2)+(20*6)
Tooltip17 := (WindowHeight/2)+(20*7)
Tooltip18 := (WindowHeight/2)+(20*8)
Tooltip19 := (WindowHeight/2)+(20*9)
Tooltip20 := (WindowHeight/2)+(20*10)

if (DetTesting)
	goto CalcTipsDone

tooltip, Made By Yato, %TooltipX%, %Tooltip1%, 1
tooltip, Runtime: 0h 0m 0s, %TooltipX%, %Tooltip2%, 2


if (DetTesting)
	goto CalcTipsDone
gosub, RefreshHints

if (AutoLowerGraphics == true)
	{
	tooltip, AutoLowerGraphics: true, %TooltipX%, %Tooltip8%, 8
	}
else
	{
	tooltip, AutoLowerGraphics: false, %TooltipX%, %Tooltip8%, 8
	}
	
if (AutoEnableCameraMode == true)
	{
	tooltip, AutoEnableCameraMode: true, %TooltipX%, %Tooltip9%, 9
	}
else
	{
	tooltip, AutoEnableCameraMode: false, %TooltipX%, %Tooltip9%, 9
	}
	
if (AutoZoomInCamera == true)
	{
	tooltip, AutoZoomInCamera: true, %TooltipX%, %Tooltip10%, 10
	}
else
	{
	tooltip, AutoZoomInCamera: false, %TooltipX%, %Tooltip10%, 10
	}
	
if (AutoLookDownCamera == true)
	{
	tooltip, AutoLookDownCamera: true, %TooltipX%, %Tooltip11%, 11
	}
else
	{
	tooltip, AutoLookDownCamera: false, %TooltipX%, %Tooltip11%, 11
	}
	
if (AutoBlurCamera == true)
	{
	tooltip, AutoBlurCamera: true, %TooltipX%, %Tooltip12%, 12
	}
else
	{
	tooltip, AutoBlurCamera: false, %TooltipX%, %Tooltip12%, 12
	}

tooltip, Navigation Key: "%NavigationKey%", %TooltipX%, %Tooltip14%, 14

if (ShakeMode == "Disabled")
	{
	tooltip, Shake Mode: "Disabled", %TooltipX%, %Tooltip16%, 16
	}
else
	{
	tooltip, Shake Mode: "Navigation", %TooltipX%, %Tooltip16%, 16
	}
CalcTipsDone:
return
