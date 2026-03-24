Set shell = CreateObject("WScript.Shell")
scriptDir = CreateObject("Scripting.FileSystemObject").GetParentFolderName(WScript.ScriptFullName)

' 64 = information icon
shell.Popup "Starting CoPaw..." & vbCrLf & "First launch may take 10-30 seconds. Your browser will open automatically.", 3, "CoPaw", 64
shell.Run Chr(34) & scriptDir & "\start.bat" & Chr(34), 0, False
