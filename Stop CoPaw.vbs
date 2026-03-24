Set shell = CreateObject("WScript.Shell")
scriptDir = CreateObject("Scripting.FileSystemObject").GetParentFolderName(WScript.ScriptFullName)

' 64 = information icon, 16 = critical icon
shell.Popup "Stopping CoPaw...", 2, "CoPaw", 64
exitCode = shell.Run(Chr(34) & scriptDir & "\stop.bat" & Chr(34), 0, True)

If exitCode = 0 Then
  shell.Popup "CoPaw has stopped.", 3, "CoPaw", 64
Else
  shell.Popup "Failed to stop CoPaw. Check stop.bat or the logs.", 5, "CoPaw", 16
End If
