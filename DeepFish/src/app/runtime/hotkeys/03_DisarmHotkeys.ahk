
DisarmHotkeys:
if (HotkeysArmed)
	{
	Hotkey, % "$" . StartStopKey, Off
	HotkeysArmed := false
	}
gosub, SyncRunKeys
return

DoReload:
MacroRunning := false
send {lbutton up}
send {rbutton up}
send {shift up}
RodKeyEnd()
reload

DoExit:
MacroRunning := false
send {lbutton up}
send {rbutton up}
send {shift up}
RodKeyEnd()
exitapp
