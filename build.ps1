$ErrorActionPreference='Stop'
$ErrorActionPreference = "Stop"
$root=$PWD.Path
$zip=Join-Path $root 'seed.zip'
if(!(Test-Path $zip)){
 $stream=[IO.File]::Create($zip)
 try{
  foreach($n in 0..66){
   $p=Join-Path $root ('seed/{0:d3}.bin' -f $n)
   $s=[IO.File]::OpenRead($p)
   try{$s.CopyTo($stream)}finally{$s.Dispose()}
  }
 }finally{$stream.Dispose()}
}
if((Get-FileHash $zip).Hash -ne 'a490d1ed1482cee4f350434fb0b9d0cb3d89cebe63d571dac63850e654bcd6c4'){throw 'Seed integrity failed'}
$work=Join-Path $root 'build'
[IO.Compression.ZipFile]::ExtractToDirectory($zip,$work)
Set-Location $work
$stable='MOMENT_Update_1.6.0.exe'
$meta=(Get-Content latest.txt -Raw).Split(' ')
if((Get-FileHash $stable).Hash -ne $meta[1]){throw 'Stable hash mismatch'}
$a=[Reflection.Assembly]::LoadFile((Resolve-Path $stable).Path)
foreach($bits in 32,64){
 $s=$a.GetManifestResourceStream("app$bits")
 $out=[IO.File]::Create("$work\frames$bits.zip")
 try{$s.CopyTo($out)}finally{$s.Dispose();$out.Dispose()}
 $z=[IO.Compression.ZipFile]::OpenRead("$work\frames$bits.zip")
 try{
  if(!$z.GetEntry('MOMENT_Studio_Supabase.py') -or $z.GetEntry('moment.dat') -or $z.GetEntry('key.tmp')){throw 'Invalid public package'}
  foreach($e in $z.Entries){if($e.FullName -match '(^/|\\|:|\.\.)'){throw 'Invalid archive entry'}}
 }finally{$z.Dispose()}
}
& .\public.ps1
$day=[DateTime]::UtcNow.AddHours(9).ToString('yyyyMMdd')
$ver="1.6.$day"
$env:BUILD_VERSION=$ver
$ver | Set-Content -Encoding ascii version.txt
New-Item -Type Directory -Path daily |Out-Null
foreach($bits in 32,64){
 $f=[IO.Compression.ZipFile]::Open("$work\frames$bits.zip",'Update')
 try{
  $entry=$f.GetEntry("MOMENT_Studio_Supabase.py")
  $r=[IO.StreamReader]::new($entry.Open());$code=$r.ReadToEnd();$r.Dispose()
  if(!$code.Contains("VERSION='1.6.0'")){throw 'Wrong app version'}
  $entry.Delete()
  $new=$f.CreateEntry("MOMENT_Studio_Supabase.py")
  $w=[IO.StreamWriter]::new($new.Open());$w.Write($code.Replace("VERSION='1.6.0'","VERSION='$ver'"));$w.Dispose()
 }finally{$f.Dispose()}
}
foreach($p in 'public.ps1','fullauto.ps1','fullauto.cs','wizard151.cs'){
 $s=[IO.File]::ReadAllText("$work\$p").Replace('..\outputs\Public\','').Replace('1.6.0',$ver).Replace('1.5.1',$ver)
 [IO.File]::WriteAllText("$work\$p",$s,[Text.UTF8Encoding]::new($true))
}
& .\public.ps1
& .\fullauto.ps1
foreach($n in "MOMENT_Update_$ver.exe","MOMENT_Setup_$ver.exe"){
 $asm=[Reflection.Assembly]::Load([IO.File]::ReadAllBytes("$work\$n"))
 if($asm.GetManifestResourceNames() -contains 'secret'){throw 'Private payload'}
 foreach($bit in 32,64){
  $stream=$asm.GetManifestResourceStream("app$bit")
  $sha=[Security.Cryptography.SHA256]::Create()
  $sum=[BitConverter]::ToString($sha.ComputeHash($stream)).Replace('-','')
  $stream.Dispose();$sha.Dispose()
  if($sum -ne (Get-FileHash "frames$bit.zip").Hash){throw 'Package mismatch'}
 }
 Copy-Item $n daily
}
Get-ChildItem daily/*.exe | ForEach-Object { "$((Get-FileHash $_.FullName).Hash)  $($_.Name)" } | Set-Content daily/SHA256SUMS.txt -Encoding ascii
Set-Location $root
