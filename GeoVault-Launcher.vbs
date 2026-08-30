Option Explicit

Dim shell, fileSystem, projectRoot, command
Set shell = CreateObject("WScript.Shell")
Set fileSystem = CreateObject("Scripting.FileSystemObject")

projectRoot = fileSystem.GetParentFolderName(WScript.ScriptFullName)
command = "cmd.exe /c cd /d """ & projectRoot & """ && npm.cmd run dev"

' Start GeoVault without showing a PowerShell or Command Prompt window.
shell.Run command, 0, False

Set fileSystem = Nothing
Set shell = Nothing

