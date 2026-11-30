@echo off
rem One-time setup on a new computer: makes the Daily Briefing helper start when you sign in to Windows,
rem starts it now, and opens the briefing. Run it again if you move this folder.
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$dir = '%~dp0'.TrimEnd('\');" ^
  "$lnk = Join-Path ([Environment]::GetFolderPath('Startup')) 'Daily Briefing Helper.lnk';" ^
  "$s = (New-Object -ComObject WScript.Shell).CreateShortcut($lnk);" ^
  "$s.TargetPath = \"$env:WINDIR\System32\WindowsPowerShell\v1.0\powershell.exe\";" ^
  "$s.Arguments = '-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File \"' + $dir + '\server.ps1\"';" ^
  "$s.WorkingDirectory = $dir; $s.WindowStyle = 7; $s.Description = 'Starts the Daily Briefing helper (http://localhost:8765/)';" ^
  "$s.Save(); Write-Host ('Auto-start set up: ' + $lnk)"
call "%~dp0Open Daily Briefing.bat"
echo.
echo Done. Bookmark http://localhost:8765/ in your browser.
pause
