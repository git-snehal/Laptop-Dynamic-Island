' Launches the Dynamic Island with NO console window, detached from this process.
' Double-click this instead of run.bat for everyday use.
' (Run run.bat once first so the dependencies are installed.)
' For starting with Windows use autostart-on.bat: it does not go through this script,
' so Windows never shows a security prompt at login.

Set fso = CreateObject("Scripting.FileSystemObject")
d = fso.GetParentFolderName(WScript.ScriptFullName)
Set sh = CreateObject("WScript.Shell")
sh.CurrentDirectory = d
q = Chr(34)
venv = d & "\.venv\Scripts\pythonw.exe"
If fso.FileExists(venv) Then
    sh.Run q & venv & q & " " & q & d & "\island.py" & q, 0, False
Else
    ' No private environment yet: try pythonw (windowless) first, then the launcher's pyw.
    sh.Run "cmd /c pythonw island.py 2>nul || pyw island.py", 0, False
End If
