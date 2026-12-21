param(
  [ValidateSet('Build','Register','Unregister')][string]$Action = 'Build',
  [string]$Runtime = "$env:ProgramFiles\7-Zip"
)
$ErrorActionPreference = 'Stop'
$ui = (Resolve-Path "$PSScriptRoot\..\..").Path
$stage = "$PSScriptRoot\LocalBuild"
$name = 'SevenZip.Local.Explorer'
if ($Action -eq 'Unregister') {
  Get-AppxPackage -Name $name | Remove-AppxPackage
  return
}
if ($Action -eq 'Register') {
  foreach ($file in 'AppxManifest.xml','7zFM.exe','7zG.exe','7-zip.dll','7z.dll','Assets\Store.png') {
    if (!(Test-Path -LiteralPath "$stage\$file")) { throw 'Run Build first.' }
  }
  Add-AppxPackage -Register "$stage\AppxManifest.xml"
  Get-AppxPackage -Name $name | Select-Object Name,Status,InstallLocation
  return
}
if ($env:VSCMD_ARG_TGT_ARCH -ne 'x64') { throw 'Use x64 Native Tools Command Prompt for Visual Studio.' }
if ((Get-Item -LiteralPath "$Runtime\7z.dll").VersionInfo.FileVersion -notlike '26.06*') { throw 'Supply the x64 7-Zip 26.06 runtime.' }
foreach ($project in 'Explorer','GUI','FileManager') {
  Push-Location "$ui\$project"
  try {
    & nmake.exe /nologo /A PLATFORM=x64
    if ($LASTEXITCODE) { throw "Build failed in $project" }
  } finally { Pop-Location }
}
New-Item -ItemType Directory -Path "$stage\Assets" -Force | Out-Null
foreach ($file in 'Explorer\x64\7-zip.dll','GUI\x64\7zG.exe','FileManager\x64\7zFM.exe') {
  Copy-Item -LiteralPath "$ui\$file" -Destination $stage -Force
}
foreach ($file in 'Lang','7z.dll','7z.exe','7z.sfx','7zCon.sfx','7-zip.chm','License.txt') {
  Copy-Item -LiteralPath "$Runtime\$file" -Destination $stage -Recurse -Force
}
Add-Type -AssemblyName System.Drawing
foreach ($asset in @{Store=50;Large=150;Small=44}.GetEnumerator()) {
  $icon = [Drawing.Icon]::new("$ui\FileManager\FM.ico", $asset.Value, $asset.Value)
  $source = $icon.ToBitmap()
  $bmp = [Drawing.Bitmap]::new($source, $asset.Value, $asset.Value)
  try { $bmp.Save("$stage\Assets\$($asset.Key).png", [Drawing.Imaging.ImageFormat]::Png) }
  finally { $bmp.Dispose(); $source.Dispose(); $icon.Dispose() }
}
Copy-Item -LiteralPath "$PSScriptRoot\AppxManifest.xml" -Destination $stage -Force
Write-Output "Built in $stage"
