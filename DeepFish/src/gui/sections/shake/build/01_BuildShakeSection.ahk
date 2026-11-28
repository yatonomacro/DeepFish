
;====================================================================================================;

BuildShakeSection:

hC := AddPanel(CARDX, 120, CARDW, 88)
ShakeCtrls.Push(hC)
hC := AddPanel(CARDX, 218, CARDW, 192)
ShakeCtrls.Push(hC)

Gui, Font, s8 Bold c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CX% y130 w%TXW% h16 HwndhL, MODE
ShakeCtrls.Push(hL)
Gui, Font, s9 Norm c%ColorMuted%, Segoe UI

Y := 152
Gui, Add, Text, x%CX% y%Y% w%LW% h20 HwndhL, Shake mode:
ShakeCtrls.Push(hL)
ShakeModeChoice := (ShakeMode = "Disabled") ? 2 : 1
Gui, Add, DropDownList, x%IX% y%Y% w%IW% h100 vShakeMode Choose%ShakeModeChoice% HwndhC, Navigation|Disabled
ShakeCtrls.Push(hC)
ThemedCtrls.Push(hC)
Y += RH

Gui, Add, Text, x%CX% y%Y% w%LW% h20 HwndhL, In-game navigation key:
ShakeCtrls.Push(hL)
Gui, Add, Edit, x%IX% y%Y% w%IW% h20 vNavigationKey HwndhC, %NavigationKey%
ShakeCtrls.Push(hC)
ThemedCtrls.Push(hC)

Gui, Font, s8 Bold c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CX% y228 w%TXW% h16 HwndhL, SEARCH AREA
ShakeCtrls.Push(hL)
Gui, Font, s9 Norm c%ColorMuted%, Segoe UI

Y := 250
ShakeAreaDefs := [ ["Navigation failsafe (s)","NavigationShakeFailsafe"]
                 , ["Navigation spam delay (ms)","NavigationSpamDelay"]
                 , ["Search area left (%)","ShakeAreaLeftPct"]
                 , ["Search area right (%)","ShakeAreaRightPct"]
                 , ["Search area top (%)","ShakeAreaTopPct"]
                 , ["Search area bottom (%)","ShakeAreaBottomPct"] ]
for i, d in ShakeAreaDefs
	{
	lbl := d[1]
	var := d[2]
	Gui, Add, Text, x%CX% y%Y% w%LW% h20 HwndhL, %lbl%:
	ShakeCtrls.Push(hL)
	Gui, Add, Edit, x%IX% y%Y% w%IW% h20 v%var% gQueueAutoSave HwndhC +Number, % %var%
	ShakeCtrls.Push(hC)
	ThemedCtrls.Push(hC)
	Y += RH
	}

return
