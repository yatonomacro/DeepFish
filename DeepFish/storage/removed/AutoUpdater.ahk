; REMOVED CODE (archived, NOT included by DeepFish.ahk): auto-updater.
; Original location: between EnsureConfigFiles: and LoadSettingsFile:.
; Also removed: the line  SetTimer, DFCheckForUpdate, -1200  (started it ~1.2s after launch).
; Downloaded from https://raw.githubusercontent.com/yatonomacro/DeepFish/main/ (version.txt, then the new .ahk)
; and overwrote the running script after a Yes/No prompt.

DFCheckForUpdate:
DFLatest := ""
try
	{
	whr := ComObjCreate("WinHttp.WinHttpRequest.5.1")
	whr.SetTimeouts(2000, 2000, 1500, 1500)
	whr.Open("GET", "https://raw.githubusercontent.com/yatonomacro/DeepFish/main/version.txt", false)
	whr.Send()
	if (whr.Status = 200)
		DFLatest := RegExReplace(whr.ResponseText, "[^0-9.]", "")
	}
catch e
	return
if (DFLatest = "" or DFLatest = DFBetaVersion)
	return
if (!DFVersionNewer(DFLatest, DFBetaVersion))
	return
MsgBox, 0x1024, DeepFish Update Available, % "A new version of DeepFish is available.`n`nYou have: " . DFBetaVersion . "`nLatest: " . DFLatest . "`n`nDownload and install it now?"
IfMsgBox, No
	return
gosub, DFInstallUpdate
return

DFInstallUpdate:
DFTmp := A_ScriptDir . "\DeepFishUpdate.tmp"
DFBak := A_ScriptFullPath . ".bak"
FileDelete, %DFTmp%
DFGot := false
try
	{
	whr := ComObjCreate("WinHttp.WinHttpRequest.5.1")
	whr.SetTimeouts(5000, 5000, 15000, 30000)
	whr.Open("GET", "https://raw.githubusercontent.com/yatonomacro/DeepFish/main/DeepFish%20BETA%20v" . DFLatest . ".ahk", false)
	whr.Send()
	if (whr.Status = 200)
		{
		ado := ComObjCreate("ADODB.Stream")
		ado.Type := 1
		ado.Open()
		ado.Write(whr.ResponseBody)
		ado.SaveToFile(DFTmp, 2)
		ado.Close()
		DFGot := true
		}
	}
catch e
	DFGot := false
if (!DFGot or !FileExist(DFTmp))
	{
	FileDelete, %DFTmp%
	gosub, DFUpdateManual
	return
	}
FileGetSize, DFSz, %DFTmp%
FileRead, DFChk, %DFTmp%
DFValid := (DFSz > 200000 and InStr(DFChk, "DFBetaVersion := """ . DFLatest . """"))
DFChk := ""
if (!DFValid)
	{
	FileDelete, %DFTmp%
	gosub, DFUpdateManual
	return
	}
FileDelete, %DFBak%
FileCopy, %A_ScriptFullPath%, %DFBak%, 1
FileCopy, %DFTmp%, %A_ScriptFullPath%, 1
if (ErrorLevel)
	{
	if (FileExist(DFBak))
		FileCopy, %DFBak%, %A_ScriptFullPath%, 1
	FileDelete, %DFTmp%
	FileDelete, %DFBak%
	gosub, DFUpdateManual
	return
	}
FileDelete, %DFTmp%
FileDelete, %DFBak%
MsgBox, 0x1040, DeepFish, % "Updated to " . DFLatest . ".`n`nDeepFish will now restart."
Reload
return

DFUpdateManual:
MsgBox, 0x1034, DeepFish, % "The update could not be installed automatically.`n`nOpen the download page instead?"
IfMsgBox, Yes
	Run, https://github.com/yatonomacro/DeepFish
return

DFVersionNewer(a, b) {
	StringSplit, aP, a, .
	StringSplit, bP, b, .
	Loop, 4
		{
		av := aP%A_Index%
		bv := bP%A_Index%
		if (av = "")
			av := 0
		if (bv = "")
			bv := 0
		if (av + 0 > bv + 0)
			return true
		if (av + 0 < bv + 0)
			return false
		}
	return false
}
