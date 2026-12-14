# MOMENT Studio

Windows 32비트와 64비트용 네컷 포토부스입니다. 공개 파일에는 사진 업로드 인증키와 개인 배경음악이 없습니다.

## 다운로드

[최신 릴리스](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases/latest) · [전체 빌드](#전체-빌드-목록)

각 버전의 다운로드 항목에서 Setup_빌드번호.exe 또는 Update_빌드번호.exe를 선택하세요. 1.6.0의 Setup_1.6.0.26121412.exe는 PC에서, MOMENT_Setup_1.6.0.exe는 GitHub에서 빌드했습니다. 실행 파일의 해시는 다르지만 앱과 설치 리소스 7개는 동일합니다. 자동 업데이트가 이전 주소를 계속 사용할 수 있도록 두 이름을 함께 제공합니다. 초기 01~07의 Update.exe는 해당 빌드로 되돌리는 복원용입니다. 설치된 최신 기능이 사라질 수 있으니 버전을 확인하세요. 101의 Original_1.0.0.26121401.exe는 당시의 초기 설치본입니다.

## 설치와 업데이트

- 처음 설치할 때는 Setup을 실행하세요. 기존에 설치된 PC에서는 촬영을 끝내고 앱을 닫은 뒤 Update를 실행하세요.
- 업데이트는 기존 인증키와 배경음악을 유지합니다. 인증키는 Windows 사용자 계정에 연결됩니다. 다른 컴퓨터로 옮길 때는 인증키를 다시 설정하세요.
- QR로 사진을 공유하려면 업로드 인증키가 필요합니다. 공개 설치본에는 키가 없으며, 키 없이도 촬영과 PNG 저장이 가능합니다.
- 초기 빌드는 보관용입니다. 기존 설치를 덮어쓰는 용도로 사용하지 마세요. 같은 PC에서 여러 버전을 나란히 설치하는 기능은 없습니다.
- 예전 버전의 Update는 앱 코드만 교체합니다. 1.6.0부터는 앱과 실행 환경을 함께 교체합니다. 업데이트는 새 설치에 사용할 수 없습니다.

## 자동 업데이트

설치된 앱은 첫 화면에서 하루 한 번 확인합니다. 촬영과 편집이 진행되는 동안 기다립니다. 지원되는 USB 실행기는 시작할 때 확인하고 앱 코드만 갱신합니다. 인터넷 연결이 없을 때는 로컬 버전을 사용합니다. GitHub 로그인이나 GitHub CLI는 필요하지 않습니다.

GitHub Actions는 한국 시간 매일 오전 9시 17분에 빌드하도록 예약되어 있습니다. 실행 시각은 대기열에 따라 달라집니다. 일일 빌드는 기능 변경이나 보안 패치가 없어도 만들어집니다. 자동 설치에는 서명된 버전 정보와 SHA-256 검증을 통과한 파일만 사용합니다. 이 검증은 Windows 실행 파일의 게시자 인증과 별개입니다.

## 전체 빌드 목록

전체 빌드 번호는 기능 버전 뒤에 날짜 여섯 자리와 순번 두 자리를 붙입니다. 예를 들어 1.0.0.26121401은 2026년 12월 14일에 정리한 첫 번째 빌드입니다. 이 번호는 파일 구분용이며 앱 안의 표시 버전이나 자동 업데이트에 사용하는 태그와 다를 수 있습니다.

| 빌드 번호 | 순번 | 기능과 변경 사항 | 다운로드 |
|---|---|---|---|
| [1.6.0.26121413](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases/tag/v1.6.20261214) | 13 | 1.6.0 기반 2026년 12월 14일 일일 빌드. 내부 버전은 1.6.20261214. | [설치](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases/download/v1.6.20261214/Setup_1.6.0.26121413.exe) · [업데이트](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases/download/v1.6.20261214/Update_1.6.0.26121413.exe) |
| [1.6.0.26121412](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases/tag/v1.6.0) | 12 | 첫 화면에서 하루 한 번 자동 확인. 서명된 새 버전은 자동 설치 후 재실행. | [설치](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases/download/v1.6.0/Setup_1.6.0.26121412.exe) · [업데이트](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases/download/v1.6.0/Update_1.6.0.26121412.exe) |
| [1.6.0.26121411](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases/tag/preview-160) | 11 | 그룹별 로고와 글자 스타일. 업데이트는 승인 후 실행. | [설치](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases/download/preview-160/Setup_1.6.0.26121411.exe) · [업데이트](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases/download/preview-160/Update_1.6.0.26121411.exe) |
| [1.5.1.26121410](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases/tag/v1.5.1) | 10 | 프레임 배경 투명도와 사진 칸을 비운 PNG 내보내기 추가. | [설치](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases/download/v1.5.1/Setup_1.5.1.26121410.exe) · [업데이트](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases/download/v1.5.1/Update_1.5.1.26121410.exe) |
| [1.5.0.26121409](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases/tag/v1.5) | 09 | 아이돌 99팀의 콘셉트와 테두리로 총 342개. 투샷 제거. | [설치](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases/download/v1.5/Setup_1.5.0.26121409.exe) · [업데이트](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases/download/v1.5/Update_1.5.0.26121409.exe) |
| [1.4.1.26121408](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases/tag/v1.4) | 08 | 프레임 140개. 투샷과 이미지 장식 포함. 내부 버전은 1.4.1. | [설치](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases/download/v1.4/Setup_1.4.1.26121408.exe) · [업데이트](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases/download/v1.4/Update_1.4.1.26121408.exe) |
| [1.3.1.26121407](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases/tag/archive-107) | 07 | 프레임을 120개로 늘리고 카테고리 탭 추가. | [설치](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases/download/archive-107/Setup_1.3.1.26121407.exe) · [업데이트](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases/download/archive-107/Update_1.3.1.26121407.exe) |
| [1.3.0.26121406](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases/tag/archive-106) | 06 | 인쇄 기능을 빼고 사진 저장과 QR 공유에 집중. | [설치](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases/download/archive-106/Setup_1.3.0.26121406.exe) · [업데이트](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases/download/archive-106/Update_1.3.0.26121406.exe) |
| [1.2.0.26121405](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases/tag/archive-105) | 05 | 배경음악 설정과 두 번째 개발자 계정 추가. | [설치](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases/download/archive-105/Setup_1.2.0.26121405.exe) · [업데이트](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases/download/archive-105/Update_1.2.0.26121405.exe) |
| [1.1.0.26121404](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases/tag/archive-104) | 04 | 포스터가 있는 키오스크 첫 화면과 인쇄 매수 선택 추가. | [설치](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases/download/archive-104/Setup_1.1.0.26121404.exe) · [업데이트](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases/download/archive-104/Update_1.1.0.26121404.exe) |
| [1.0.2.26121403](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases/tag/archive-103) | 03 | 개발자 계정에 Made by 표기 추가. | [설치](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases/download/archive-103/Setup_1.0.2.26121403.exe) · [업데이트](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases/download/archive-103/Update_1.0.2.26121403.exe) |
| [1.0.1.26121402](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases/tag/archive-102) | 02 | 화면 하단에 개발자 인스타그램 문의 안내 추가. | [설치](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases/download/archive-102/Setup_1.0.1.26121402.exe) · [업데이트](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases/download/archive-102/Update_1.0.1.26121402.exe) |
| [1.0.0.26121401](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases/tag/archive-101) | 01 | 기본 네컷 촬영, 인쇄, PNG 저장과 QR 공유. 당시 원본 설치 파일도 별도 보관. | [설치](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases/download/archive-101/Setup_1.0.0.26121401.exe) · [업데이트](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases/download/archive-101/Update_1.0.0.26121401.exe) · [당시 원본](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases/download/archive-101/Original_1.0.0.26121401.exe) |

초기 01~07은 앱 코드의 기능 변화를 기준으로 번호를 붙였습니다. 초기판과 일부 구버전의 설치본은 당시 앱 코드에 새 설치 프로그램을 조합한 복원본입니다. 초기판에서는 인쇄 메뉴가 보일 수 있습니다. 현재 버전에는 인쇄 기능이 없습니다.

## 네컷 촬영과 저장

1. 카메라를 연결한 다음 첫 화면에서 촬영 시작을 누르세요. 미리보기가 나오지 않으면 다른 카메라 앱을 닫고 Windows 설정에서 카메라 접근을 허용하세요.
2. 프레임과 레이아웃을 고르세요. 1.6.0 기준 342개 디자인과 6가지 레이아웃이 있습니다. 클래식 세로형은 600×1800, 더블 스트립은 1200×1800 픽셀입니다.
3. 8장을 촬영하고 원하는 사진 4장을 순서대로 선택하세요. 완성 화면에서 문구와 사진 테두리를 바꿀 수 있습니다.
4. 완성 사진을 보관하려면 PNG 저장을 선택하세요. 완성 화면은 조작하지 않으면 약 60초 뒤 처음으로 돌아갑니다.

### 사진 칸과 프레임 배경

- 배경 투명도를 0%로 두면 배경이 유지됩니다. 50%는 반투명, 100%는 바탕이 투명해집니다. 촬영 사진은 그대로 남습니다.
- 사진 칸까지 투명한 템플릿은 배경 투명도 설정에서 **사진 칸 비운 프레임 PNG 저장**을 선택하세요.
- 남돌·여돌 콘셉트와 테두리 탭을 따로 제공합니다. 테두리 탭에서는 그룹명을 표시하지 않습니다.

### QR 공유와 개인정보

PNG 저장은 사진을 PC에 보관합니다. 휴대폰 다운로드를 선택하고 업로드에 동의하면 사진이 외부 서버로 전송됩니다. 앱은 링크의 유효 시간을 5분으로 안내합니다. 그동안 QR을 가진 사람은 누구나 다운로드할 수 있습니다. QR 화면을 공개된 곳에 방치하지 마세요. 링크 만료와 서버에서의 실제 삭제 시점은 다를 수 있습니다.

## 문제가 생겼을 때

| 증상 | 확인할 사항 |
|---|---|
| 설치 폴더가 이미 있다고 나옴 | 기존 사용자라면 Setup 대신 Update를 실행하세요. |
| 업데이트가 실행되지 않음 | 열려 있는 앱을 종료하고 Windows 계정과 설치 위치를 확인하세요. |
| QR 업로드에 키를 요구함 | 공개 설치본에는 인증키가 없습니다. 키를 공개 이슈나 댓글에 올리지 마세요. |
| 서명 확인에 실패함 | 기존 버전을 유지하고 네트워크와 PC 날짜를 확인하세요. 검증을 건너뛰지 마세요. |
| 오프라인에서 사진을 저장하고 싶음 | 로컬 PNG 저장을 사용하세요. QR 업로드와 업데이트 확인에는 인터넷이 필요합니다. |
| 앱을 제거하고 싶음 | Windows 설정의 앱 목록에서 MOMENT Studio를 찾으세요. 제거 전에 필요한 사진을 별도 위치에 보관하세요. |


## 빌드 및 출처

[빌드 기록](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/actions) · [로고 출처](Logo_sources.txt)

build.ps1은 초기 배포 패키지의 무결성을 확인한 뒤 Windows 실행 환경을 추출하고 설치 파일과 업데이트 파일을 만듭니다. release.ps1은 이미 게시한 버전을 보존합니다. 그룹별 테마는 비공식 팬 디자인이며, 일부 그룹은 로고 대신 유사한 글꼴과 색상을 사용합니다.
