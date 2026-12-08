
;====================================================================================================;


SetupCapture:

if (hCaptureMemDC)
	{
	DllCall("SelectObject", "Ptr", hCaptureMemDC, "Ptr", hCaptureOldBitmap)
	DllCall("DeleteObject", "Ptr", hCaptureBitmap)
	DllCall("DeleteDC", "Ptr", hCaptureMemDC)
	DllCall("ReleaseDC", "Ptr", 0, "Ptr", hCaptureScreenDC)
	}

CaptureW := Round(FishBarRight - FishBarLeft)
if (CaptureW < 1)
	CaptureW := 1
CaptureH := Round(FishBarBottom - FishBarTop) + 1
CapExtra := (SpecialRod = "Pinions Aria") ? Round(WindowHeight * 0.035) : 0
PnProgRow := Round(WindowHeight * 0.9111) - Round(FishBarTop)
if (!CapExtra or PnProgRow < 4 or PnProgRow + 4 >= CaptureH + 20 + CapExtra)
	PnProgRow := -1
PcSetPrm(PnPrmW, "0xDEE4FA", 28, 2, 0)
PcSetPrm(PnPrmWI, "0xDEE4FA", 28, 2, 1)
PcSetPrm(PnPrmP, "0x998FE4", 30, 0, 0)
PcSetPrm(PnPrmPI, "0x998FE4", 30, 0, 1)
if (CaptureH < 1)
	CaptureH := 1

hCaptureScreenDC := DllCall("GetDC", "Ptr", 0, "Ptr")
hCaptureMemDC := DllCall("CreateCompatibleDC", "Ptr", hCaptureScreenDC, "Ptr")

VarSetCapacity(CaptureBMI, 40, 0)
NumPut(40, CaptureBMI, 0, "UInt")
NumPut(CaptureW, CaptureBMI, 4, "Int")
NumPut(-(CaptureH + 38 + CapExtra), CaptureBMI, 8, "Int")
NumPut(1, CaptureBMI, 12, "UShort")
NumPut(32, CaptureBMI, 14, "UShort")
NumPut(0, CaptureBMI, 16, "UInt")

hCaptureBitmap := DllCall("CreateDIBSection", "Ptr", hCaptureScreenDC, "Ptr", &CaptureBMI, "UInt", 0, "Ptr*", pCaptureBits, "Ptr", 0, "UInt", 0, "Ptr")
hCaptureOldBitmap := DllCall("SelectObject", "Ptr", hCaptureMemDC, "Ptr", hCaptureBitmap, "Ptr")
pUiEdgeOwn := pCaptureBits
pCaptureOwn := pCaptureBits + (18 * CaptureW * 4)
pCaptureBits := pCaptureOwn

UiTopRows := 29
UiBotRows := 33
UiBotOff := CaptureH + 5
UiEdgeH := CaptureH + 38
UiEdgeOn := true
UiTopStart := 18 - Round(WindowHeight * 0.0095)
if (UiTopStart < 2)
	UiTopStart := 2
UiGateN := 0
UiLatchMs := (SpecialRod = "Pinions Aria" or SpecialRod = "Darkheart") ? 500 : 130
UiResumeF := (SpecialRod = "Pinions Aria" or SpecialRod = "Darkheart") ? 0 : 0.75
if (hUiGrnDC)
	{
	DllCall("SelectObject", "Ptr", hUiGrnDC, "Ptr", hUiGrnOld)
	DllCall("DeleteObject", "Ptr", hUiGrnBM)
	DllCall("DeleteDC", "Ptr", hUiGrnDC)
	}
UiGrnW := Round(WindowWidth * 0.045)
UiGrnH := Round(WindowHeight * 0.10)
if (UiGrnW < 8)
	UiGrnW := 8
if (UiGrnH < 8)
	UiGrnH := 8
hUiGrnDC := DllCall("CreateCompatibleDC", "Ptr", hCaptureScreenDC, "Ptr")
VarSetCapacity(UiGrnBMI, 40, 0)
NumPut(40, UiGrnBMI, 0, "UInt")
NumPut(UiGrnW, UiGrnBMI, 4, "Int")
NumPut(-UiGrnH, UiGrnBMI, 8, "Int")
NumPut(1, UiGrnBMI, 12, "UShort")
NumPut(32, UiGrnBMI, 14, "UShort")
hUiGrnBM := DllCall("CreateDIBSection", "Ptr", hCaptureScreenDC, "Ptr", &UiGrnBMI, "UInt", 0, "Ptr*", pUiGrnBits, "Ptr", 0, "UInt", 0, "Ptr")
hUiGrnOld := DllCall("SelectObject", "Ptr", hUiGrnDC, "Ptr", hUiGrnBM, "Ptr")
UiState := 0
UiEdgesKnownGood := false

if (hNoteMemDC)
	{
	DllCall("SelectObject", "Ptr", hNoteMemDC, "Ptr", hNoteOldBitmap)
	DllCall("DeleteObject", "Ptr", hNoteBitmap)
	DllCall("DeleteDC", "Ptr", hNoteMemDC)
	DllCall("ReleaseDC", "Ptr", 0, "Ptr", hNoteScreenDC)
	}

NoteW := CaptureW
NoteH := Round(NoteRegionHeight)
if (SpecialRod = "Tranquility" and NoteH < Round(WindowHeight * 0.55))
	NoteH := Round(WindowHeight * 0.55)
if (SpecialRod = "Noiseform" and NoteH < Round(WindowHeight * 0.50))
	NoteH := Round(WindowHeight * 0.50)
if (SpecialRod = "Halibut Harpoon")
	NoteH := Round(WindowHeight * 0.075)
if (SpecialRod = "Black Fairy")
	NoteH := Ceil(FishBarTop - FairyTopY()) + 4
if (SpecialRod = "Recordbreaker")
	NoteH := Ceil(FishBarTop - RbTopY()) + 4
if (NoteH < 20)
	NoteH := 20
if (NoteH > 1400)
	NoteH := 1400
NoteTop := Round(FishBarTop) - NoteH
if (NoteTop < 0)
	{
	NoteTop := 0
	NoteH := Round(FishBarTop)
	if (NoteH < 20)
		NoteH := 20
	}
if (SpecialRod = "Noiseform")
	{
	nfTop := Round(WindowHeight * 0.5194) - Round(WindowHeight * 0.135) - 2
	if (nfTop > NoteTop and nfTop < Round(FishBarTop) - 80)
		{
		NoteTop := nfTop
		NoteH := Round(FishBarTop) - NoteTop
		}
	}

NoteIndep := false
NoteNeeded := (SpecialRod = "Pinions Aria" or SpecialRod = "Noiseform"
	or SpecialRod = "Tranquility" or SpecialRod = "Lullaby" or SpecialRod = "Halibut Harpoon"
	or SpecialRod = "Stellarwave Melody" or SpecialRod = "Black Fairy" or SpecialRod = "Recordbreaker")
NoteOriginX := Round(FishBarLeft)
NoteOriginY := NoteTop
if (SpecialRod = "Pinions Aria")
	{
	nrx := Round(ClickShakeLeft)
	nrw := Round(ClickShakeRight - ClickShakeLeft)
	nry := Round(ClickShakeTop)
	nrh := Round(ClickShakeBottom - ClickShakeTop)
	if (nry + nrh > Round(FishBarTop))
		nrh := Round(FishBarTop) - nry
	if (nrw >= 20 and nrh >= 40)
		{
		NoteIndep := true
		NoteOriginX := nrx
		NoteOriginY := nry
		NoteW := nrw
		NoteH := nrh
		}
	}
if (SpecialRod = "Stellarwave Melody")
	{
	NoteIndep := true
	NoteOriginX := Round(WindowWidth * 0.20)
	NoteOriginY := Round(WindowHeight * 0.69)
	NoteW := Round(WindowWidth * 0.60)
	NoteH := Round(WindowHeight * 0.10)
	if (NoteH < 20)
		NoteH := 20
	}

hNoteScreenDC := DllCall("GetDC", "Ptr", 0, "Ptr")
hNoteMemDC := DllCall("CreateCompatibleDC", "Ptr", hNoteScreenDC, "Ptr")

VarSetCapacity(NoteBMI, 40, 0)
NumPut(40, NoteBMI, 0, "UInt")
NoteFullH := NoteIndep ? NoteH : (NoteH + CaptureH + 20)
if (!NoteIndep)
	NoteFullH := NoteFullH + CapExtra
if (SpecialRod = "Stellarwave Melody" and NoteIndep and Round(FishBarTop) - 18 >= NoteOriginY and Round(FishBarLeft) >= NoteOriginX and Round(FishBarLeft) - NoteOriginX + CaptureW <= NoteW)
	NoteFullH := Max(NoteH, Round(FishBarTop) - 18 + CaptureH + 38 + CapExtra - NoteOriginY)
NumPut(NoteW, NoteBMI, 4, "Int")
NumPut(-NoteFullH, NoteBMI, 8, "Int")
NumPut(1, NoteBMI, 12, "UShort")
NumPut(32, NoteBMI, 14, "UShort")
NumPut(0, NoteBMI, 16, "UInt")

hNoteBitmap := DllCall("CreateDIBSection", "Ptr", hNoteScreenDC, "Ptr", &NoteBMI, "UInt", 0, "Ptr*", pNoteBits, "Ptr", 0, "UInt", 0, "Ptr")
hNoteOldBitmap := DllCall("SelectObject", "Ptr", hNoteMemDC, "Ptr", hNoteBitmap, "Ptr")

return

;====================================================================================================;

CaptureFishBar:
CaptureStrip()
CaptureEdgeStrips()
RbReelScanned := false
LineScanned := false
NoiseScanned := false
CastScanned := false
RemScanned := false
RemBarScanned := false
MiguScanned := false
MiguBarScanned := false
HaliBarScanned := false
TryScanned := false
SwScanned := false
return
