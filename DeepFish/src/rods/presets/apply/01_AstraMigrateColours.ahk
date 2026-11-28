
;====================================================================================================;

AstraMigrateColours:
if (SpecialRod = "Astraenus Serenade")
	{
	SpecialRod := "None"
	ControlMode := "Precision"
	if ((FishColor = "0x434B5B" and BarLeftColor = "0xF1F1F1" and BarRightColor = "0xF1F1F1")
		or (FishColor = "0x8C7A7E" and BarLeftColor = "0xCCC19A" and BarRightColor = "0x845AC0"))
		{
		FishColor := "0x98816E"
		FishBarColorTolerance := 20
		BarLeftColor := "0xD8C55B"
		BarRightColor := "0x9E59FF"
		BarColorTolerance := 10
		}
	}
if (SpecialRod = "Chasm Stalker")
	SpecialRod := "None"
if (SpecialRod = "Recordbreaker" and ((FishColor = "0x434B5B" and BarLeftColor = "0xD55E6B,0xBD4D5A,0xA53C49,0x8E2B38,0x761A27,0x5E0916" and BarRightColor = "0xD55E6B,0xBD4D5A,0xA53C49,0x8E2B38,0x761A27,0x5E0916")
	or (FishColor = "0x434B5B,0x555E75,0x4B5365,0x787882,0x70536B,0x5F5B73,0x454757" and BarLeftColor = "0xD55E6B,0xBD4D5A,0xA53C49,0x8E2B38,0x761A27,0x5E0916,0xCE4052,0x80465A,0xAE6278,0xBA5E6E,0xDE7C7E,0xBE6C84" and BarRightColor = "0xD55E6B,0xBD4D5A,0xA53C49,0x8E2B38,0x761A27,0x5E0916,0xCE4052,0x80465A,0xAE6278,0xBA5E6E,0xDE7C7E,0xBE6C84")))
	{
	FishColor := "0x434B5B"
	BarLeftColor := "0x9E3030,0xDF6E6E,0xDC4A4A,0x661212,0x571A1A,0x7A3C3C,0x792929,0x380A0A"
	BarRightColor := "0x9E3030,0xDF6E6E,0xDC4A4A,0x661212,0x571A1A,0x7A3C3C,0x792929,0x380A0A"
	if (FishBarColorTolerance = 4)
		FishBarColorTolerance := 6
	}
return

ApplyVerdantOathPreset:
FishColor := "0x434B5B"
BarLeftColor := "0x67512C"
BarRightColor := "0x65502D"
ArrowColor := "0x848587"
BarColorTolerance := 3
FishBarColorTolerance := 12
ArrowColorTolerance := 0
GuiControl, 1:, FishColor, %FishColor%
GuiControl, 1:, BarLeftColor, %BarLeftColor%
GuiControl, 1:, BarRightColor, %BarRightColor%
GuiControl, 1:, ArrowColor, %ArrowColor%
GuiControl, 1:, BarColorTolerance, %BarColorTolerance%
GuiControl, 1:, FishBarColorTolerance, %FishBarColorTolerance%
GuiControl, 1:, ArrowColorTolerance, %ArrowColorTolerance%
gosub, RefreshSwatches
return

ApplyNoRodPreset:
NoRodSets := [ ["0x0C4125","0x33A95F"]                                                  ; Noiseform
	, ["0x0D0B0B","0x5D52A8"]                                                           ; Halibut Harpoon
	, ["0x434B5B","0x67512C"]                                                           ; Verdant Oath
	, ["0xFFFFFF","0x474747"], ["0xFFFFFF","0xB5B5B5"]                                  ; Remembrance
	, ["0xF9D9D4,0xFAD6CE,0xF9D4C7,0xF9D2C4,0xF8D0B7","0xE9B681,0xE0A66F,0xD1935B"]   ; MiguRod
	, ["0x434B5B","0xD55E6B,0xBD4D5A,0xA53C49,0x8E2B38,0x761A27,0x5E0916"]
	, ["0x434B5B,0x555E75,0x4B5365,0x787882,0x70536B,0x5F5B73,0x454757","0xD55E6B,0xBD4D5A,0xA53C49,0x8E2B38,0x761A27,0x5E0916,0xCE4052,0x80465A,0xAE6278,0xBA5E6E,0xDE7C7E,0xBE6C84"], ["0x434B5B","0x9E3030,0xDF6E6E,0xDC4A4A,0x661212,0x571A1A,0x7A3C3C,0x792929,0x380A0A"] ]
NoRodHit := false
for i, s in NoRodSets
	{
	if (FishColor = s[1] and BarLeftColor = s[2] and (s.Length() < 3 or BarColorTolerance = s[3]))
		NoRodHit := true
	}
if (!NoRodHit)
	return
for i, f in ProfileFields
	{
	if (f[2] != "FishColor" and f[2] != "BarLeftColor" and f[2] != "BarRightColor" and f[2] != "ArrowColor"
		and f[2] != "BarColorTolerance" and f[2] != "FishBarColorTolerance" and f[2] != "ArrowColorTolerance")
		continue
	NoRodKey := f[2]
	%NoRodKey% := f[3]
	if (!NoRodQuiet)
		GuiControl, 1:, %NoRodKey%, % f[3]
	}
if (!NoRodQuiet)
	gosub, RefreshSwatches
return

ApplyHalibutPreset:
FishColor := "0x0D0B0B"
BarLeftColor := "0x5D52A8"
BarRightColor := "0x5D52A8"
ArrowColor := "0x413A76"
BarColorTolerance := 3
FishBarColorTolerance := 3
ArrowColorTolerance := 3
GuiControl, 1:, FishColor, %FishColor%
GuiControl, 1:, BarLeftColor, %BarLeftColor%
GuiControl, 1:, BarRightColor, %BarRightColor%
GuiControl, 1:, ArrowColor, %ArrowColor%
GuiControl, 1:, BarColorTolerance, %BarColorTolerance%
GuiControl, 1:, FishBarColorTolerance, %FishBarColorTolerance%
GuiControl, 1:, ArrowColorTolerance, %ArrowColorTolerance%
gosub, RefreshSwatches
return

ApplyRemembrancePreset:
if (RemembranceMode = "Departed")
	{
	BarLeftColor := "0x474747"
	BarRightColor := "0x474747"
	BarColorTolerance := 8
	}
else
	{
	BarLeftColor := "0xB5B5B5"
	BarRightColor := "0xB5B5B5"
	BarColorTolerance := 10
	}
FishColor := "0xFFFFFF"
FishBarColorTolerance := 10
GuiControl, 1:, BarLeftColor, %BarLeftColor%
GuiControl, 1:, BarRightColor, %BarRightColor%
GuiControl, 1:, BarColorTolerance, %BarColorTolerance%
GuiControl, 1:, FishColor, %FishColor%
GuiControl, 1:, FishBarColorTolerance, %FishBarColorTolerance%
gosub, RefreshSwatches
return

ApplyMiguRodPreset:
BarLeftColor := "0xE9B681,0xE0A66F,0xD1935B"
BarRightColor := "0xE9B681,0xE0A66F,0xD1935B"
BarColorTolerance := 14
FishColor := "0xF9D9D4,0xFAD6CE,0xF9D4C7,0xF9D2C4,0xF8D0B7"
FishBarColorTolerance := 10
GuiControl, 1:, BarLeftColor, %BarLeftColor%
GuiControl, 1:, BarRightColor, %BarRightColor%
GuiControl, 1:, BarColorTolerance, %BarColorTolerance%
GuiControl, 1:, FishColor, %FishColor%
GuiControl, 1:, FishBarColorTolerance, %FishBarColorTolerance%
gosub, RefreshSwatches
return

ApplyRecordbreakerPreset:
BarLeftColor := "0x9E3030,0xDF6E6E,0xDC4A4A,0x661212,0x571A1A,0x7A3C3C,0x792929,0x380A0A"
BarRightColor := "0x9E3030,0xDF6E6E,0xDC4A4A,0x661212,0x571A1A,0x7A3C3C,0x792929,0x380A0A"
BarColorTolerance := 14
FishColor := "0x434B5B"
FishBarColorTolerance := 6
ArrowColor := "0xFF00FF"
ArrowColorTolerance := 0
GuiControl, 1:, BarLeftColor, %BarLeftColor%
GuiControl, 1:, BarRightColor, %BarRightColor%
GuiControl, 1:, BarColorTolerance, %BarColorTolerance%
GuiControl, 1:, FishColor, %FishColor%
GuiControl, 1:, FishBarColorTolerance, %FishBarColorTolerance%
GuiControl, 1:, ArrowColor, %ArrowColor%
GuiControl, 1:, ArrowColorTolerance, %ArrowColorTolerance%
gosub, RefreshSwatches
return

RemembranceModeChanged:
GuiControlGet, RemembranceMode, 1:, RemembranceMode
gosub, ApplyRemembrancePreset
gosub, QueueAutoSave
return

ApplyNoiseformPreset:
FishColor := "0x0C4125"
BarLeftColor := "0x33A95F"
BarRightColor := "0x2C894D"
ArrowColor := "0x000000"
BarColorTolerance := 3
FishBarColorTolerance := 5
ArrowColorTolerance := 0
Kp := 0.3
Kd := 0.3
VelocitySmoothing := 0.5
StoppingDistanceMultiplier := 5.0
GuiControl, 1:, FishColor, %FishColor%
GuiControl, 1:, BarLeftColor, %BarLeftColor%
GuiControl, 1:, BarRightColor, %BarRightColor%
GuiControl, 1:, ArrowColor, %ArrowColor%
GuiControl, 1:, BarColorTolerance, %BarColorTolerance%
GuiControl, 1:, FishBarColorTolerance, %FishBarColorTolerance%
GuiControl, 1:, ArrowColorTolerance, %ArrowColorTolerance%
GuiControl, 1:, Kp, %Kp%
GuiControl, 1:, Kd, %Kd%
GuiControl, 1:, VelocitySmoothing, %VelocitySmoothing%
GuiControl, 1:, StoppingDistanceMultiplier, %StoppingDistanceMultiplier%
gosub, RefreshSwatches
return

HalibutPlayChanged:
GuiControlGet, HaliChkV, 1:, HalibutPlayMinigame
if (!ErrorLevel)
	HalibutPlayMinigame := HaliChkV ? true : false
gosub, QueueAutoSave
return

SwClickChanged:
GuiControlGet, SwChkV, 1:, SwClickSigns
if (!ErrorLevel)
	SwClickSigns := SwChkV ? true : false
gosub, QueueAutoSave
return
