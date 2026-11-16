# Builds the single-file Windows exe into windows\build
Set-Location $PSScriptRoot
dotnet publish ..\src\UnbloatMyPhone -c Release -r win-x64 -o build
Write-Host "Built windows\build\UnbloatMyPhone.exe"
