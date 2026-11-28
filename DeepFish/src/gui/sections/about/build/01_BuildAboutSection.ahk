
;====================================================================================================;

BuildAboutSection:

hC := AddPanel(CARDX, 120, CARDW, 74)
AboutCtrls.Push(hC)

Gui, Font, s14 Bold c%ColorAccent%, Segoe UI
Gui, Add, Text, x%CX% y132 w%TXW% h28 HwndhAbtHdr, 🐟 DeepFish BETA
AboutCtrls.Push(hAbtHdr)
SpecialBrushes[hAbtHdr] := {brush: hBrushCard, text: ColorAccentBGR}
Gui, Font, s9 Norm cFFFFFF, Segoe UI
Gui, Add, Text, x%CX% y162 w%TXW% h18 HwndhAbtVer, Version 1.2.0  •  Made by Yato
AboutCtrls.Push(hAbtVer)
SpecialBrushes[hAbtVer] := {brush: hBrushCard, text: 0xFFFFFF}

hC := AddPanel(CARDX, 204, CARDW, 106)
AboutCtrls.Push(hC)
Gui, Font, s8 Bold c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CX% y214 w%TXW% h16 HwndhAbtLinkHdr, LINKS
AboutCtrls.Push(hAbtLinkHdr)
Gui, Font, s9 Norm cFFFFFF, Segoe UI
Gui, Add, Text, x%CX% y236 w%TXW% h20 +0x100 gOpenDiscord HwndhAbtDiscord, 💬  Discord  —  discord.gg/9dkmX6pAZd
AboutCtrls.Push(hAbtDiscord)
SpecialBrushes[hAbtDiscord] := {brush: hBrushCard, text: 0xFFFFFF}
Gui, Add, Text, x%CX% y258 w%TXW% h20 +0x100 gOpenYouTube HwndhAbtYouTube, ▶  YouTube  —  youtube.com/@yatoark
AboutCtrls.Push(hAbtYouTube)
SpecialBrushes[hAbtYouTube] := {brush: hBrushCard, text: 0xFFFFFF}
Gui, Add, Text, x%CX% y280 w%TXW% h20 +0x100 gOpenAsphalt HwndhAbtAsphalt, ▶  Original source  —  youtube.com/@AsphaltCake
AboutCtrls.Push(hAbtAsphalt)
SpecialBrushes[hAbtAsphalt] := {brush: hBrushCard, text: 0xFFFFFF}

hC := AddPanel(CARDX, 320, CARDW, 84)
AboutCtrls.Push(hC)
Gui, Font, s8 Bold c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CX% y330 w%TXW% h16 HwndhAbtCredHdr, CREDITS
AboutCtrls.Push(hAbtCredHdr)
Gui, Font, s9 Norm cFFFFFF, Segoe UI
AboutCredits := "• Yato — Creator, design and development.`n"
AboutCredits .= "• AsphaltCake — Precision/Lines mode control method,`n"
AboutCredits .= "   adapted from IRUS IDIOTPROOF/IRUS COMET.`n"
Gui, Add, Text, x%CX% y352 w%TXW% h48 cFFFFFF HwndhAbtCred, %AboutCredits%
AboutCtrls.Push(hAbtCred)
SpecialBrushes[hAbtCred] := {brush: hBrushCard, text: 0xFFFFFF}

hC := AddPanel(CARDX, 414, CARDW, 96)
AboutCtrls.Push(hC)
Gui, Font, s8 Bold c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CX% y424 w%TXW% h16 HwndhAbtDonHdr, DONATIONS
AboutCtrls.Push(hAbtDonHdr)
Gui, Font, s9 Norm cFFFFFF, Segoe UI
AboutDon := "Appreciated but never required. Message me directly`n"
AboutDon .= "on Discord for details please don't send a friend`n"
AboutDon .= "request, I get a lot.`n"
AboutDon .= "Accepting PayPal, Server Boosts and Discord Nitro."
Gui, Add, Text, x%CX% y446 w%TXW% h60 cFFFFFF HwndhAbtDon, %AboutDon%
AboutCtrls.Push(hAbtDon)
SpecialBrushes[hAbtDon] := {brush: hBrushCard, text: 0xFFFFFF}

hC := AddPanel(CARDX, 520, CARDW, 112)
AboutCtrls.Push(hC)
Gui, Font, s8 Bold c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CX% y530 w%TXW% h16 HwndhAbtLicHdr, LICENCE
AboutCtrls.Push(hAbtLicHdr)
Gui, Font, s9 Norm cFFFFFF, Segoe UI
AboutLic := "© 2026 Yato. Personal use only. Do not redistribute,`n"
AboutLic .= "republish a modified build, or sell this macro. Reusing`n"
AboutLic .= "parts of it is fine as long as ""Yato"" is credited visibly`n"
AboutLic .= "in your project's interface. Provided as is, with no`n"
AboutLic .= "warranty — use at your own risk."
Gui, Add, Text, x%CX% y552 w%TXW% h76 cFFFFFF HwndhAbtLic, %AboutLic%
AboutCtrls.Push(hAbtLic)
SpecialBrushes[hAbtLic] := {brush: hBrushCard, text: 0xFFFFFF}

return
