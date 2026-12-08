; REMOVED CODE (archived, NOT included by DeepFish.ahk): forced YouTube auto-subscribe on first run.
; Original location: after DFVersionNewer(); was called by  gosub, FirstRunGate  right after
; gosub, LoadActiveProfile  (src\app\startup\state). It opened the subscribe-confirm page, then
; clicked the middle of the active window and sent Tab, Tab, Enter, Enter to confirm.

FirstRunGate:

IniRead, FirstRunDone, %SettingsFile%, Meta, FirstRunDone, 0
if (FirstRunDone = 1)
	return

GateMsg := "IMPORTANT DISCLAIMER`n`n"
GateMsg .= "This will Auto-Subscribe you to the channel.`n`n"
GateMsg .= "OK  =  I understand, continue`n"
GateMsg .= "Cancel  =  Exit"

MsgBox, 0x2021, DeepFish BETA — First Time Setup, %GateMsg%
IfMsgBox, Cancel
	ExitApp

Run, https://www.youtube.com/@yatoark?sub_confirmation=1

Sleep, 3000

WinGetPos,,, W, H, A

CenterX := W // 2
CenterY := H // 2

Click, %CenterX%, %CenterY%

Sleep, 100
Send, {Tab}
Sleep, 100
Send, {Tab}
Sleep, 300
Send, {Enter}
Sleep, 500
Send, {Enter}

IniWrite, 1, %SettingsFile%, Meta, FirstRunDone
FirstRunDone := 1
return
