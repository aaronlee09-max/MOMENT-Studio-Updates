$ErrorActionPreference='Stop'
if ([string]::IsNullOrWhiteSpace($env:SIGNING_KEY)) { throw 'MOMENT_SIGNING_KEY is required. Refusing to publish an unsigned update release.' }
Set-Location build
function Publish-MomentVersion([string]$tag,[string]$title,[string]$body,[string[]]$files,[string]$latest,[bool]$failIfExists=$false){
 gh release view $tag --json tagName 2>$null | Out-Null
 if($LASTEXITCODE -eq 0){
  if($failIfExists){throw "Release $tag already exists. Bump version.txt before publishing; refusing to report a no-op as success."}
  Write-Host "Already published legacy release $tag"
  return
 }
 gh release create $tag @files --target $env:GITHUB_SHA --title $title --notes $body --latest=$latest
 if($LASTEXITCODE){throw "Publishing failed for $tag"}
}
foreach($old in '1.4','1.5','1.5.1'){
 Publish-MomentVersion "v$old" "MOMENT Studio $old" '이전 버전 업데이트입니다. 기존 설치가 필요합니다.' @("MOMENT_Update_$old.exe") 'false'
}
Publish-MomentVersion 'v1.6.0' 'MOMENT Studio 1.6.0' 'Windows 32/64비트. 신규 설치는 Setup, 기존 앱은 Update를 사용하세요. 업로드 인증키는 포함되지 않습니다.' @('MOMENT_Setup_1.6.0.exe','MOMENT_Update_1.6.0.exe','latest.txt','Logo_sources.txt') 'false'
$v=(Get-Content version.txt -Raw).Trim()
if($v -notmatch '^\d+\.\d+\.\d+$'){throw "Invalid version.txt value: $v"}
$tag="v$v"
gh release view $tag --json tagName 2>$null | Out-Null
if($LASTEXITCODE -eq 0){throw "Release $tag already exists. Bump version.txt before publishing; refusing to overwrite or silently skip it."}
$required=@("daily/MOMENT_Setup_$v.exe","daily/MOMENT_Update_$v.exe",'daily/SHA256SUMS.txt','Logo_sources.txt')
foreach($file in $required){if(!(Test-Path $file)){throw "Required release asset is missing: $file"}}
$buildId="$v.$([DateTime]::UtcNow.AddHours(9).ToString("yyMMdd"))01"
Copy-Item -LiteralPath "daily/MOMENT_Setup_$v.exe" -Destination "daily/Setup_$buildId.exe"
Copy-Item -LiteralPath "daily/MOMENT_Update_$v.exe" -Destination "daily/Update_$buildId.exe"
$files=@("daily/MOMENT_Setup_$v.exe","daily/MOMENT_Update_$v.exe",'daily/SHA256SUMS.txt','Logo_sources.txt',"daily/Setup_$buildId.exe","daily/Update_$buildId.exe")
Get-ChildItem daily/*.exe | ForEach-Object { "$((Get-FileHash $_.FullName).Hash)  $($_.Name)" } | Set-Content daily/SHA256SUMS.txt -Encoding ascii
$latest='false'
$note="MOMENT Studio $v 정식 배포. Windows 32/64비트 Setup 및 Update 패키지, SHA-256 체크섬과 RSA 서명 업데이트 메타데이터를 생성하고 검증했습니다."
if($v -in '2.0.0','2.0.1','2.0.2','2.0.4','2.2.0','2.2.1'){
 if($v -eq '2.0.1'){$note+="`n`n2.0.1 fixes the out-of-range idol palette index that prevented the app from starting with the expanded group list."}
 if($v -eq '2.0.2'){$note+="`n`n2.0.2 adds an Aston Martin F1-inspired theme using racing green, mint pinstripes, and original abstract wing accents."}
 if($v -eq '2.0.4'){$note+="`n`n2.0.4 places Aston Martin first in the frame selector, refines its racing-green F1 frame inspired by the supplied reference, and adds a text-free Instagram-gradient app icon with transparent corners."}
 if($v -eq '2.2.1'){$note+="`n`n2.2.1 fixes stale cached update metadata, waits for the app to close, and logs updater failures."}
 if($v -eq '2.2.0'){$note+="`n`nCompact edition: exactly 100 frames, including 25 idol groups, 3 solo artists, 14 classic colors and 58 sparkling gradients. Full edition retains the complete library."}
 if($v -eq '2.0.0'){$note+="`n`n2.0.0 adds 154 idol groups (81 boy groups and 73 girl groups), with the December 2026 Korean Business Research Institute brand-reputation top 30 ranked first within each category. It retains 41 image wordmarks and renders the remaining names as styled text marks."
}
}
if($v -eq '2.2.4'){$note+="`n`n아이돌 프레임의 로고 배경에 밝은 배지를 적용하고 이름을 확대해 배경과 구분하기 쉽게 개선했습니다."}
if($v -eq '2.2.5'){$note+="`n`n아이돌 로고에 배경과 어울리는 얇은 윤곽과 그림자를 적용하고 선택 카드와 미리보기에서 확대해 보여줍니다."}
if($v -eq '2.2.6'){$note+="`n`n아이돌 프레임 기본 배경에 테마를 적용하고 로고와 이름을 확대했습니다."}
if($v -eq '2.2.7'){$note+="`n`n아이돌 로고 뒤에 부드러운 국소 대비를 적용해 사각 배지 없이 배경과 자연스럽게 어울리도록 했습니다."}
$rsa=[Security.Cryptography.RSA]::Create()
try{
 $rsa.ImportFromPem($env:SIGNING_KEY)
 $expectedModulus='rLvuOoo7zeoGzPLDR2USmipz9DcSqAmLWuuS1hypy7ShA9g2gTRlS0/f9N7Mk1vIJdHthMp4bKD81EdBNjOINC50WQO5dJ7sITRl8D7VJqYmQh0oGT8EWVv/oKqLDPWkYYYq5ofcoXouINWKLpbPvpP3DH1lvBKrDxqX5SEeKHavHj6Xw8llF3xblhx8epw/VTBw5fHrjLsTWHDYn9pUFheidKN9p4zKiMpvMCBVO1Vx+rEyCqdaLDVBulwv6BgmMYB5ksXhhUS7S2TuNOi0/L25nU72sPSDQHRylpsx5PlWmsD5SURE2GMtQ0YsZjHuA77mv51hnoU/2WUFd0LykG504U+VyxjFHZ1nmJG0Ccjw6Bgd83lvWBbm9R5vgI9fEWw2zTi7xp26OWdsTvb00OoZDiUYFNPf5ucJpp6oodUjxl+7kVFUYR3nHIgN1eU/143cemyPZalFR/9y3XnOQSMcAy23QVC5/ZKuCODna6F9PiFQwJ19ZI/lfWy0vWCh'
 if([Convert]::ToBase64String($rsa.ExportParameters($false).Modulus) -cne $expectedModulus){throw 'MOMENT_SIGNING_KEY does not match the public key embedded in this app build'}
 $mode=[Security.Cryptography.RSASignaturePadding]::Pkcs1
 $alg=[Security.Cryptography.HashAlgorithmName]::SHA256
 $msg=$v+' '+(Get-FileHash "daily/MOMENT_Update_$v.exe").Hash.ToLowerInvariant()
 $messageBytes=[Text.Encoding]::ASCII.GetBytes($msg)
 $sig=$rsa.SignData($messageBytes,$alg,$mode)
 if(!$rsa.VerifyData($messageBytes,$sig,$alg,$mode)){throw 'Generated latest.txt signature failed its RSA/SHA-256 self-check'}
 $metadata=$msg+' '+[Convert]::ToBase64String($sig)
 [IO.File]::WriteAllText("$PWD\daily\latest.txt",$metadata)
 $parts=$metadata.Split(' ')
 if($parts.Length -ne 3 -or !$rsa.VerifyData([Text.Encoding]::ASCII.GetBytes($parts[0]+' '+$parts[1]),[Convert]::FromBase64String($parts[2]),$alg,$mode)){throw 'Published update metadata failed its RSA/SHA-256 verification'}
}finally{$rsa.Dispose()}
$files+='daily/latest.txt'
$latest=if($v -in '1.8.4','1.8.5'){'false'}else{'true'}
Publish-MomentVersion $tag "MOMENT Studio · $buildId" $note $files $latest $true
