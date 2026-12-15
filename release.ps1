$ErrorActionPreference='Stop'
if ([string]::IsNullOrWhiteSpace($env:SIGNING_KEY)) { throw 'MOMENT_SIGNING_KEY is required. Refusing to publish an unsigned update release.' }
Set-Location build
function Publish-MomentVersion([string]$tag,[string]$title,[string]$body,[string[]]$files,[string]$latest){
 gh release view $tag --json tagName 2>$null | Out-Null
 if($LASTEXITCODE -eq 0){Write-Host "Already published $tag";return}
 gh release create $tag @files --target $env:GITHUB_SHA --title $title --notes $body --latest=$latest
 if($LASTEXITCODE){throw "Publishing failed for $tag"}
}
foreach($old in '1.4','1.5','1.5.1'){
 Publish-MomentVersion "v$old" "MOMENT Studio $old" '이전 버전 업데이트입니다. 기존 설치가 필요합니다.' @("MOMENT_Update_$old.exe") 'false'
}
Publish-MomentVersion 'v1.6.0' 'MOMENT Studio 1.6.0' 'Windows 32/64비트. 신규 설치는 Setup, 기존 앱은 Update를 사용하세요. 업로드 인증키는 포함되지 않습니다.' @('MOMENT_Setup_1.6.0.exe','MOMENT_Update_1.6.0.exe','latest.txt','Logo_sources.txt') 'true'
$v=(Get-Content version.txt -Raw).Trim()
$files=@("daily/MOMENT_Setup_$v.exe","daily/MOMENT_Update_$v.exe",'daily/SHA256SUMS.txt','Logo_sources.txt')
$buildId="1.7.3." + [DateTime]::UtcNow.AddHours(9).ToString("yyMMdd") + "01" + "01"
Copy-Item -LiteralPath "daily/MOMENT_Setup_$v.exe" -Destination daily/Setup_$buildId.exe
Copy-Item -LiteralPath "daily/MOMENT_Update_$v.exe" -Destination daily/Update_$buildId.exe
$files+=@("daily/Setup_$buildId.exe","daily/Update_$buildId.exe")
Get-ChildItem daily/*.exe | ForEach-Object { "$((Get-FileHash $_.FullName).Hash)  $($_.Name)" } | Set-Content daily/SHA256SUMS.txt -Encoding ascii
$latest='false' 
$note='정기 빌드 · 패키지 무결성 검사 완료. 앱 기능 변경이나 새 보안 패치를 의미하지 않습니다.'
if($env:SIGNING_KEY){
 $rsa=[Security.Cryptography.RSA]::Create()
 $rsa.ImportFromPem($env:SIGNING_KEY)
 $check=(Get-Content latest.txt -Raw).Split(' ')
 $mode=[Security.Cryptography.RSASignaturePadding]::Pkcs1
 $alg=[Security.Cryptography.HashAlgorithmName]::SHA256
 if(!$rsa.VerifyData([Text.Encoding]::ASCII.GetBytes(($check[0]+' '+$check[1])),[Convert]::FromBase64String($check[2]),$alg,$mode)){throw 'Unexpected release key'}
 $msg=$v+' '+(Get-FileHash "daily/MOMENT_Update_$v.exe").Hash.ToLowerInvariant()
 $sig=$rsa.SignData([Text.Encoding]::ASCII.GetBytes($msg),$alg,$mode)
 [IO.File]::WriteAllText("$PWD\daily\latest.txt",$msg+' '+[Convert]::ToBase64String($sig))
 $files+='daily/latest.txt'
 $latest='true'
 $rsa.Dispose()
}else{$note+=' 자동 업데이트는 서명된 안정 버전만 사용합니다.'}

Publish-MomentVersion "v$v" "MOMENT Studio · $buildId" $note $files $latest
