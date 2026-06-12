$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$toolsDir = Join-Path $root "tools"
$arduinoDir = Join-Path $root ".arduino"
$cliPath = Join-Path $toolsDir "arduino-cli.exe"
$cliZip = Join-Path $toolsDir "arduino-cli.zip"
$cliVersion = "1.5.1"
$megaTinyCoreVersion = "2.6.11"
$additionalUrl = "https://drazzy.com/package_drazzy.com_index.json"

New-Item -ItemType Directory -Force -Path $toolsDir | Out-Null
New-Item -ItemType Directory -Force -Path $arduinoDir | Out-Null

if (!(Test-Path $cliPath)) {
  $cliUrl = "https://downloads.arduino.cc/arduino-cli/arduino-cli_${cliVersion}_Windows_64bit.zip"
  Invoke-WebRequest -Uri $cliUrl -OutFile $cliZip
  Expand-Archive -Force -Path $cliZip -DestinationPath $toolsDir
}

$env:ARDUINO_DIRECTORIES_DATA = Join-Path $arduinoDir "data"
$env:ARDUINO_DIRECTORIES_DOWNLOADS = Join-Path $arduinoDir "downloads"
$env:ARDUINO_DIRECTORIES_USER = Join-Path $arduinoDir "user"

& $cliPath version
& $cliPath core update-index --additional-urls $additionalUrl
& $cliPath core install "megaTinyCore:megaavr@$megaTinyCoreVersion" --additional-urls $additionalUrl

$sketchDir = Join-Path $root ".build-sketch\firmware"
$buildDir = Join-Path $root ".build"
$compiledDir = Join-Path $root "compiled"

New-Item -ItemType Directory -Force -Path $sketchDir | Out-Null
New-Item -ItemType Directory -Force -Path $compiledDir | Out-Null
Copy-Item -Force (Join-Path $root "firmware.ino") (Join-Path $sketchDir "firmware.ino")

& $cliPath compile `
  --fqbn "megaTinyCore:megaavr:atxy4:chip=814" `
  --build-path $buildDir `
  --output-dir $compiledDir `
  $sketchDir

Copy-Item -Force (Join-Path $compiledDir "firmware.ino.bin") (Join-Path $compiledDir "firmware.bin")
Copy-Item -Force (Join-Path $compiledDir "firmware.ino.hex") (Join-Path $compiledDir "firmware.hex")

Get-Item (Join-Path $compiledDir "firmware.bin"), (Join-Path $compiledDir "firmware.hex") |
  Select-Object Name, Length, LastWriteTime
