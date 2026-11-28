; License: Unlicensed

#SingleInstance Force
#MaxThreadsPerHotkey 2

DFBetaVersion := "1.2.0"

setkeydelay, -1
setmousedelay, -1
setbatchlines, -1
SetTitleMatchMode 2

CoordMode, Tooltip, Relative
CoordMode, Pixel, Client
CoordMode, Mouse, Client


DllCall("QueryPerformanceFrequency", "Int64*", QpcFreq)
if (!QpcFreq)
	QpcFreq := 10000000
LineHitsFn()


ProfilesDir := A_ScriptDir . "\Profiles"
SettingsFile := A_ScriptDir . "\Settings.ini"
DefaultProfileFile := ProfilesDir . "\Default.ini"

ProfileFields := []
ProfileFields.Push( ["General","AutoLowerGraphics","true","bool"]
                  , ["General","AutoGraphicsDelay","50","num"]
                  , ["General","AutoZoomInCamera","true","bool"]
                  , ["General","AutoZoomDelay","50","num"]
                  , ["General","AutoEnableCameraMode","true","bool"]
                  , ["General","AutoCameraDelay","5","num"]
                  , ["General","AutoLookDownCamera","true","bool"]
                  , ["General","AutoLookDelay","200","num"]
                  , ["General","AutoBlurCamera","false","bool"]
                  , ["General","AutoBlurDelay","50","num"]
                  , ["General","RestartDelay","1000","num"]
                  , ["General","HoldRodCastDuration","1000","num"]
                  , ["General","WaitForBobberDelay","1000","num"]
                  , ["General","NavigationKey","\","str"]
                  , ["General","RodSlotKey","1","str"]
                  , ["General","BagSlotKey","2","str"]
                  , ["General","UnstickAfter","2","num"] )
ProfileFields.Push( ["Cast","CastMode","Normal","castmode"]
                  , ["Cast","PerfectGreenColor","0x60AA4A","str"]
                  , ["Cast","PerfectWhiteColor","0xFFFEF3","str"]
                  , ["Cast","PerfectGreenTolerance","0","num"]
                  , ["Cast","PerfectWhiteTolerance","0","num"]
                  , ["Cast","PerfectFailTimeout","20","num"]
                  , ["Cast","PerfectReleaseTiming","0","num"]
                  , ["Cast","PerfectWaitCycles","1","num"] )
ProfileFields.Push( ["Shake","ShakeMode","Navigation","shakemode"]
                  , ["Shake","FishBarColorTolerance","3","num"]
                  , ["Shake","ShakeAreaLeftPct","21","num"]
                  , ["Shake","ShakeAreaRightPct","79","num"]
                  , ["Shake","ShakeAreaTopPct","25","num"]
                  , ["Shake","ShakeAreaBottomPct","88","num"]
                  , ["Shake","NavigationShakeFailsafe","30","num"]
                  , ["Shake","NavigationSpamDelay","10","num"] )
ProfileFields.Push( ["Minigame","ControlMode","Precision","controlmode"]
                  , ["Minigame","BarCalculationFailsafe","60","num"]
                  , ["Minigame","FishColor","0x434B5B","str"]
                  , ["Minigame","BarLeftColor","0xF1F1F1","str"]
                  , ["Minigame","BarRightColor","0xF1F1F1","str"]
                  , ["Minigame","BarColorTolerance","3","num"]
                  , ["Minigame","ArrowColor","0x848587","str"]
                  , ["Minigame","ArrowColorTolerance","3","num"]
                  , ["Minigame","StabilizerLoop","10","num"]
                  , ["Minigame","SideBarRatio","0.8","num"]
                  , ["Minigame","SideBarWaitMultiplier","4.5","num"]
                  , ["Minigame","SpecialRod","None","specialrod"]
                  , ["Minigame","RemembranceMode","Living","remembrancemode"]
                  , ["Minigame","NoteColor","0xB2CFFF","str"]
                  , ["Minigame","NoteColorTolerance","15","num"]
                  , ["Minigame","NoteBias","100","num"]
                  , ["Minigame","NoteRegionHeight","1000","num"]
                  , ["Minigame","NoteHandoff","50","num"]
                  , ["Minigame","LullRadiusPct","16","num"]
                  , ["Minigame","LullPivotUp","26","num"]
                  , ["Minigame","LullLightLum","90","num"]
                  , ["Minigame","LullArmDelta","45","num"]
                  , ["Minigame","LullTrigPct","10","num"]
                  , ["Minigame","LullClearMs","100","num"]
                  , ["Minigame","LullMinDeg","4","num"]
                  , ["Minigame","ReelMinHold","200","num"]
                  , ["Minigame","ReelMinRelease","200","num"]
                  , ["Minigame","ManiaLead","45","num"] )
ProfileFields.Push( ["Rods","TryhardBarColors","","str"]
				  , ["Rods","TryhardBarTol","20","num"]
				  , ["Rods","TryhardFishColors","","str"]
				  , ["Rods","TryhardFishTol","14","num"]
				  , ["Rods","TryhardTrackColors","","str"]
				  , ["Rods","TryhardTrackTol","20","num"]
				  , ["Rods","CastboundBarColors","","str"]
				  , ["Rods","CastboundBarTol","20","num"]
				  , ["Rods","CastboundFishColors","0x5522A3","str"]
				  , ["Rods","CastboundFishTol","20","num"]
				  , ["Rods","CastboundTrackColors","","str"]
				  , ["Rods","CastboundTrackTol","20","num"]
				  , ["Rods","HalibutPlayMinigame","true","bool"]
				  , ["Rods","SwClickSigns","true","bool"]
				  , ["Rods","SwFastClicks","false","bool"]
				  , ["Rods","SwRetryClicks","false","bool"]
				  , ["Rods","StellarBarColors","0x55446D","str"]
				  , ["Rods","StellarBarTol","26","num"]
				  , ["Rods","StellarFishColors","0xAFDAE8","str"]
				  , ["Rods","StellarFishTol","22","num"]
				  , ["Rods","StellarHeadColors","0xFFFFFF","str"]
				  , ["Rods","StellarHeadTol","30","num"]
				  , ["Rods","FairyKeyMs","0","num"]
				  , ["Rods","RecordKeyMs","0","num"] )
ProfileFields.Push( ["Tuning","StableRightMultiplier","2.1","num"]
                  , ["Tuning","StableRightDivision","1.4","num"]
                  , ["Tuning","StableLeftMultiplier","1.1","num"]
                  , ["Tuning","StableLeftDivision","1.0","num"]
                  , ["Tuning","UnstableRightMultiplier","2.4","num"]
                  , ["Tuning","UnstableRightDivision","1.5","num"]
                  , ["Tuning","UnstableLeftMultiplier","1.3","num"]
                  , ["Tuning","UnstableLeftDivision","1.1","num"]
                  , ["Tuning","RightAnkleBreakMultiplier","1","num"]
                  , ["Tuning","LeftAnkleBreakMultiplier","0.9","num"]
                  , ["Tuning","Kp","0.5","num"]
                  , ["Tuning","Kd","0.3","num"]
                  , ["Tuning","VelocitySmoothing","0.2","num"]
                  , ["Tuning","StoppingDistanceMultiplier","3.0","num"] )
ProfileFields.Push( ["Keeper","KeeperAuto","false","bool"]
                  , ["Keeper","KeeperEveryCatches","20","num"]
                  , ["Keeper","KeeperRecharges","1","num"]
                  , ["Keeper","KeeperRelicKey","","str"]
                  , ["Keeper","KeeperInvKey","g","str"]
                  , ["Keeper","KeeperEnchantX","0","num"]
                  , ["Keeper","KeeperEnchantY","0","num"]
                  , ["Keeper","KeeperConfirmX","0","num"]
                  , ["Keeper","KeeperConfirmY","0","num"]
                  , ["Keeper","KeeperBetweenDelay","2000","num"]
                  , ["Keeper","KeeperStepDelay","100","num"]
                  , ["Keeper","KeeperOpenDelay","100","num"] )
ProfileFields.Push( ["Aquarium","AquariumAuto","false","bool"]
                  , ["Aquarium","AquariumEveryMin","63","num"]
                  , ["Aquarium","AquariumFoodCount","12","num"]
                  , ["Aquarium","AquariumMaxBuys","8","num"]
                  , ["Aquarium","AquariumStepDelay","320","num"]
                  , ["Aquarium","AquariumOpenDelay","1500","num"]
                  , ["Aquarium","AquariumScrollSteps","14","num"] )
ProfileFields.Push( ["Totem","TotemAuto","false","bool"]
                  , ["Totem","TotemPollSec","20","num"]
                  , ["Totem","TotemActDelay","2500","num"]
                  , ["Totem","TotemKeySundial","","str"]
                  , ["Totem","TotemKeyClearcast","","str"]
                  , ["Totem","TotemKeyTempest","","str"]
                  , ["Totem","TotemKeyWindset","","str"]
                  , ["Totem","TotemKeySmokescreen","","str"]
                  , ["Totem","TotemKeyEclipse","","str"]
                  , ["Totem","TotemKeyAurora","","str"]
                  , ["Totem","TotemKeyStarfall","","str"]
                  , ["Totem","TotemKeyShiny","","str"]
                  , ["Totem","TotemKeySparkling","","str"]
                  , ["Totem","TotemKeyMutation","","str"]
                  , ["Totem","TotemSel1","Aurora","totemsel"]
                  , ["Totem","TotemSel2","None","totemsel"]
                  , ["Totem","TotemSel3","None","totemsel"] )
