
;====================================================================================================;

BuildGeneralSection:

hC := AddPanel(CARDX, 120, CARDW, 152)
GeneralCtrls.Push(hC)
hC := AddPanel(CARDX, 282, CARDW, 168)
GeneralCtrls.Push(hC)
hC := AddPanel(CARDX, 460, CARDW, 152)
GeneralCtrls.Push(hC)

Gui, Font, s8 Bold c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CX% y130 w%TXW% h16 HwndhL, HOTKEYS & WINDOW
GeneralCtrls.Push(hL)
Gui, Font, s9 Norm c%ColorMuted%, Segoe UI

Y := 152

GeneralHotDefs := [ ["Start/Stop key","StartStopKeyCtrl",StartStopKey]
	, ["Reload key","ReloadKeyCtrl",ReloadKey]
	, ["Exit key","ExitKeyCtrl",ExitKey] ]
for i, d in GeneralHotDefs
	{
	lbl := d[1]
	var := d[2]
	val := d[3]
	Gui, Add, Text, x%CX% y%Y% w%LW% h20 HwndhL, %lbl%:
	GeneralCtrls.Push(hL)
	Gui, Add, Hotkey, x%IX% y%Y% w%IW% h20 v%var% HwndhC, %val%
	GeneralCtrls.Push(hC)
	ThemedCtrls.Push(hC)
	Y += RH
	}

Gui, Font, s9 c%ColorText%, Segoe UI
aotChk := GuiAlwaysOnTop ? "Checked" : ""
Gui, Add, CheckBox, x%CX% y%Y% w300 h20 c%ColorText% vGuiAlwaysOnTop %aotChk% gToggleAlwaysOnTop HwndhC, Window always on top
GeneralCtrls.Push(hC)
Y += 22

keepChk := GuiKeepOpen ? "Checked" : ""
Gui, Add, CheckBox, x%CX% y%Y% w300 h20 c%ColorText% vGuiKeepOpen %keepChk% gToggleKeepOpen HwndhC, Always open after pressing Start
GeneralCtrls.Push(hC)

Gui, Font, s8 Bold c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CX% y292 w%TXW% h16 HwndhL, AUTOMATIC GAME SETUP
GeneralCtrls.Push(hL)
Gui, Font, s8 Norm c%ColorMuted%, Segoe UI
Gui, Add, Text, x%DX% y292 w%DW% h16 Center HwndhL, delay ms
GeneralCtrls.Push(hL)

Y := 314
GeneralBoolDefs := [ ["Auto-lower graphics","AutoLowerGraphics","AutoGraphicsDelay"]
                   , ["Auto-zoom camera","AutoZoomInCamera","AutoZoomDelay"]
                   , ["Auto-enable camera mode","AutoEnableCameraMode","AutoCameraDelay"]
                   , ["Auto-look down","AutoLookDownCamera","AutoLookDelay"]
                   , ["Auto-blur camera","AutoBlurCamera","AutoBlurDelay"] ]

Gui, Font, s9 c%ColorText%, Segoe UI
for i, d in GeneralBoolDefs
	{
	lbl := d[1]
	var := d[2]
	dvar := d[3]
	val := %var%
	chk := val ? "Checked" : ""
	Gui, Add, CheckBox, x%CX% y%Y% w300 h20 c%ColorText% v%var% %chk% gQueueAutoSave HwndhC, %lbl%
	GeneralCtrls.Push(hC)
	Gui, Add, Edit, x%DX% y%Y% w%DW% h20 v%dvar% gQueueAutoSave HwndhD +Number, % %dvar%
	GeneralCtrls.Push(hD)
	ThemedCtrls.Push(hD)
	Y += RH
	}

Gui, Font, s8 Bold c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CX% y470 w%TXW% h16 HwndhL, RECOVERY
GeneralCtrls.Push(hL)
Gui, Font, s9 Norm c%ColorMuted%, Segoe UI

Y := 492
GeneralNumDefs := [ ["Restart delay (ms)","RestartDelay"], ["Re-equip after N failed casts","UnstickAfter"] ]
for i, d in GeneralNumDefs
	{
	lbl := d[1]
	var := d[2]
	Gui, Add, Text, x%CX% y%Y% w%LW% h20 HwndhL, %lbl%:
	GeneralCtrls.Push(hL)
	Gui, Add, Edit, x%IX% y%Y% w%IW% h20 v%var% gQueueAutoSave HwndhC +Number, % %var%
	GeneralCtrls.Push(hC)
	ThemedCtrls.Push(hC)
	Y += RH
	}

GeneralKeyDefs := [ ["Rod hotbar slot key","RodSlotKey"
	, "The hotbar key your fishing rod sits on.`n`nUsed to un-equip and re-equip the rod when a`ncast gets stuck on the ground."]
	, ["Equipment bag key","BagSlotKey"
	, "The hotbar key for your equipment bag.`n`nIf set, the macro switches to this and back to`nthe rod to un-stick a cast. Leave blank to just`npress the rod key twice instead."] ]

for i, d in GeneralKeyDefs
	{
	lbl := d[1]
	var := d[2]
	hint := d[3]
	Gui, Font, s9 Norm c%ColorMuted%, Segoe UI
	Gui, Add, Text, x%CX% y%Y% w%LW% h20 HwndhL, %lbl%:
	GeneralCtrls.Push(hL)
	Gui, Add, Edit, x%IX% y%Y% w%IW% h20 v%var% gQueueAutoSave HwndhC, % %var%
	GeneralCtrls.Push(hC)
	ThemedCtrls.Push(hC)
	Gui, Font, s9 Bold c%ColorAccent%, Segoe UI
	Gui, Add, Text, x%QX% y%Y% w16 h20 Center +0x100 +0x200 HwndhQ, ?
	Gui, Font, s9 Norm c%ColorMuted%, Segoe UI
	GeneralCtrls.Push(hQ)
	IconTips[hQ] := hint
	Y += RH
	}

return
