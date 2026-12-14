# MOMENT Studio

Windows 32비트와 64비트용 네컷 포토부스입니다. 배포 파일에는 사진 업로드 인증키와 개인 배경음악이 포함되지 않습니다.

## 다운로드

[안정 버전 설치](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases/download/v1.6.0/MOMENT_Setup_1.6.0.exe) · [기존 PC 업데이트](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases/download/v1.6.0/MOMENT_Update_1.6.0.exe) · [이전 버전 및 일일 빌드](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases)

처음에는 Setup을 실행하세요. QR 공유를 사용하려면 별도 인증키가 필요합니다. 기존 설치는 Update로 앱과 실행 환경을 교체합니다. 기존 음악과 Windows 계정에 저장된 인증키는 유지됩니다.

## 자동 업데이트

설치 앱은 첫 화면에서 하루 한 번 새 버전을 확인합니다. USB 실행기는 시작할 때 하루 한 번 확인합니다. 앱은 서명된 버전 정보와 파일의 SHA-256 값이 일치할 때만 새 버전을 자동 적용합니다. 촬영이나 편집 중인 세션은 중단하지 않습니다.

매일 한국 시간 오전 9시 17분에 GitHub Actions가 설치 파일과 업데이트 파일을 빌드합니다. GitHub 대기열에 따라 시작 시간이 달라질 수 있습니다. 일일 빌드의 날짜는 새 기능이나 보안 수정 여부를 표시하지 않습니다. 자동 배포용 서명 키가 설정되지 않으면 일일 빌드는 수동 다운로드용으로만 제공됩니다.

## 빌드

`build.ps1`은 검증된 초기 배포 패키지에서 Windows 런타임을 추출해 공개용 실행 파일을 만듭니다. `release.ps1`은 기존 버전을 유지하고 새 버전만 릴리스에 등록합니다. 최초 릴리스에는 이전 업데이트 파일도 포함됩니다. [로고 출처](Logo_sources.txt)
