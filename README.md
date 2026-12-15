# MOMENT Studio

**MOMENT Studio**는 Windows PC와 웹캠으로 쓰는 셀프 네컷 사진관입니다. 프레임을 고른 뒤 사진 8장을 찍고, 마음에 드는 4장을 골라 한 장의 이미지로 저장합니다.

## 최신 빌드: 1.7.3 (Windows CI 테스트 빌드)

> **테스트 빌드 안내:** 1.7.3 Setup/Update EXE는 GitHub Actions에서 빌드 및 산출물 검증을 통과했습니다. 아직 Windows 실기기 설치 테스트와 정식 릴리스 서명 검증은 완료되지 않았으므로, 정식 공개판이 아닌 테스트용입니다.

- [GitHub Actions 빌드 결과 및 다운로드(로그인 필요)](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/actions/runs/49430844859)
- 산출물 이름: `MOMENT-Studio-1.7.3-Windows`
- 산출물 만료 예정: **2026-12-22**
- 처음 설치: `MOMENT_Setup_1.7.3.exe`
- 기존 앱 업데이트: `MOMENT_Update_1.7.3.exe`
- 권장: 기존 설치 사용자는 앱을 완전히 종료한 뒤 Update를 실행하세요. 처음 설치하는 PC는 Setup을 사용하세요.
- SHA-256:
  - Setup: `6261a3375c1f807771760d75e3e29986074f4f453c6aa2756db22575c3dc3871`
  - Update: `16ee3a16d9c9dfb11e7a68970f9f17668ce4340914fbaeb135c159012294d375`

GitHub Actions의 Artifacts 영역에서 `MOMENT-Studio-1.7.3-Windows` ZIP을 내려받고 압축을 푼 다음 위 EXE 중 하나를 실행하세요. Artifact 다운로드는 GitHub 로그인 권한이 필요할 수 있으며 만료일 이후에는 받을 수 없습니다.

## 1.7.3 변경 사항

- Windows 빌드 검증 워크플로를 추가해 Setup/Update EXE가 생성되고 정상적인 크기의 산출물인지 확인합니다.
- 버전을 1.7.3으로 고정해 빌드 날짜에 따라 앱 버전이 예기치 않게 바뀌지 않도록 했습니다.
- 릴리스 서명 키가 비어 있으면 배포 단계가 실패하도록 변경했습니다. 서명되지 않은 업데이트가 정식 릴리스로 게시되는 것을 방지합니다.
- 이 CI 테스트 워크플로는 EXE를 빌드하고 Artifact로 보관하지만, GitHub Release를 자동 게시하지 않습니다.

## 기존 안정판

- [최신 정식 릴리스](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases/latest)
- [1.7.2 안정판 릴리스](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases/tag/v1.7.2)

## 처음 사용하는 분께

MOMENT Studio는 Windows PC와 웹캠으로 네컷 사진을 촬영하고 저장하는 앱입니다. 카메라를 연결하고 프레임을 고른 뒤 8장을 촬영하고 원하는 4장을 선택해 PNG로 저장하세요. QR 공유 기능은 별도의 업로드 인증키와 인터넷 연결이 필요합니다. 공개 설치 파일에는 개인 업로드 인증키가 포함되지 않습니다.

## 설치와 업데이트

- 처음 설치할 때는 Setup을 실행하세요.
- 기존 설치 PC에서는 앱을 종료한 뒤 Update를 실행하세요.
- QR 공유를 사용하지 않아도 촬영 및 로컬 PNG 저장은 가능합니다.
- 설치 파일을 실행하기 전에 Windows 보안 경고와 파일 출처를 확인하세요. 테스트 빌드는 정식 코드 서명된 공개 릴리스가 아닙니다.

## 프로젝트

- [GitHub 저장소](https://github.com/aaronlee09-max/MOMENT-Studio-Updates)
- [빌드 기록](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/actions)
- [정식 릴리스](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases)

## 이전 버전 안내

1.7.2 및 그 이전 버전의 기능 설명과 빌드별 다운로드 이력은 [이전 README 이력](https://github.com/aaronlee09-max/MOMENT-Studio-Updates/blob/main/README.md)을 참고하세요.
