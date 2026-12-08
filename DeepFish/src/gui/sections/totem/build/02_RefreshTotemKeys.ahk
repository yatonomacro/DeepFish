
;====================================================================================================;

RefreshTotemKeys:
if (!TotemLblH)
	return
TotemNeed := {}
TotemNeedList := []
for i, sel in [TotemSel1, TotemSel2, TotemSel3]
	{
	if (sel = "" or sel = "None")
		continue
	if (sel = "Day" or sel = "Night")
		{
		TotemNeed["Sundial"] := 1
		continue
		}
	if (!TotemNeed.HasKey(sel))
		{
		TotemNeed[sel] := 1
		TotemNeedList.Push(sel)
		}
	if (sel = "Aurora" or sel = "Starfall" or sel = "Eclipse")
		TotemNeed["Sundial"] := 1
	}
TotemOrder := []
if (TotemNeed.HasKey("Sundial"))
	TotemOrder.Push("Sundial")
if (TotemNeed.HasKey("Clearcast"))
	TotemOrder.Push("Clearcast")
for i, nm in TotemNeedList
	{
	if (nm = "Sundial" or nm = "Clearcast")
		continue
	TotemOrder.Push(nm)
	}
RowY := TotemKeyTop
for i, nm in TotemRowNames
	{
	GuiControl, 1:Hide, % TotemLblH[nm]
	GuiControl, 1:Hide, % TotemEdtH[nm]
	}
for i, nm in TotemOrder
	{
	hL := TotemLblH[nm]
	hE := TotemEdtH[nm]
	SetBase(hL, CX, RowY)
	SetBase(hE, IX, RowY)
	if (TargetSection = "Totem" and TotemAuto)
		{
		GuiControl, 1:Show, %hL%
		GuiControl, 1:Show, %hE%
		}
	RowY += 24
	}
return

;====================================================================================================;

TotemSelChanged:
GuiControlGet, TotemSel1, 1:, TotemSel1
GuiControlGet, TotemSel2, 1:, TotemSel2
GuiControlGet, TotemSel3, 1:, TotemSel3
TotemSelSanitize()
TotemListsRefresh()
gosub, ShowSection
gosub, QueueAutoSave
return

;====================================================================================================;

TotemGlobalChanged:
GuiControlGet, TotemGlobal, 1:, TotemGlobal
TGval := TotemGlobal ? 1 : 0
IniWrite, %TGval%, %SettingsFile%, Totem, Global
gosub, QueueAutoSave
return

;====================================================================================================;

TotemAutoChanged:
GuiControlGet, TotemAuto, 1:, TotemAuto
GuiControl, 1:, UtilTotemOn, % (TotemAuto ? 1 : 0)
gosub, RefreshCameraLock
gosub, ShowSection
gosub, QueueAutoSave
return

;====================================================================================================;

RefreshCameraLock:
if (TotemAuto or AquariumAuto or KeeperAuto)
	{
	GuiControl, 1:Disable, AutoEnableCameraMode
	GuiControl, 1:Disable, AutoCameraDelay
	}
else
	{
	GuiControl, 1:Enable, AutoEnableCameraMode
	GuiControl, 1:Enable, AutoCameraDelay
	}
return
