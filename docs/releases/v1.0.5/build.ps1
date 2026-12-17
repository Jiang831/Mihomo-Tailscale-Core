$ErrorActionPreference="Stop"
Set-Location "$PSScriptRoot\..\.."
$client=(Resolve-Path worktrees/update-1217-verge/target/x86_64-pc-windows-msvc/release/clash-verge.exe).Path
$d=(New-Item -ItemType Directory -Path ("worktrees\repair105-"+[guid]::NewGuid().ToString("N"))).FullName
Write-Output $d
Push-Location worktrees/update-1217-verge
node "$PSScriptRoot/verify-105-assets.mjs" $client
if($LASTEXITCODE){throw "assets"}
Pop-Location
$hash=(Get-FileHash $client).Hash
Write-Output $hash
(Get-Content "$PSScriptRoot\Repair.cs" -Raw).Replace('__HASH__',$hash)|Set-Content "$d\Repair.cs" -Encoding utf8BOM
$inputFile=[IO.File]::OpenRead($client)
$outputFile=[IO.File]::Create("$d\client.gz")
$zip=[IO.Compression.GZipStream]::new($outputFile,[IO.Compression.CompressionMode]::Compress)
try{$inputFile.CopyTo($zip)}finally{$zip.Dispose();$inputFile.Dispose()}
$csc="$env:windir\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
$opts=@('/nologo','/platform:x64','/optimize+','/r:System.Windows.Forms.dll','/r:Microsoft.CSharp.dll',"/resource:$d\client.gz,client.gz","$d\Repair.cs")
& $csc /target:exe /define:TEST "/out:$d\Test.exe" @opts
if($LASTEXITCODE){throw "test compile"}
& "$d\Test.exe" "$d\fixture"
if($LASTEXITCODE){throw "test failed"}
$name="ClashVerge-T-1.0.5-Repair-x64-setup.exe"
& $csc /target:winexe "/out:$d\$name" @opts
if($LASTEXITCODE){throw "compile"}
$proc=Start-Process "$d\$name" -ArgumentList '--verify' -WindowStyle Hidden -Wait -PassThru
if($proc.ExitCode){throw "payload"}
Write-Output "PASS verify embedded client"
Get-FileHash "$d\$name"|Select-Object -ExpandProperty Hash

