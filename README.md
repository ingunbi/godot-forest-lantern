# 숲의 등불 · ForestLantern

Godot 4 수업용 2D 탑다운 액션 RPG 초안. 마을 장로의 부탁을 받고 숲의 조각을 모은 뒤 유적 수호자를 진정시키고 돌아옵니다.

## 열기

Godot **4.7.2 표준판**에서 빌드한 프로젝트입니다. 같은 버전을 권합니다.
Godot 프로젝트 매니저에서 Import → 이 폴더의 `project.godot` → F5.
실행 파일은 [다운로드 페이지](https://github.com/ingunbi/godot-forest-lantern/releases/latest)에서 받으세요.

- [Windows ZIP](https://github.com/ingunbi/godot-forest-lantern/releases/download/v0.1.0/ForestLantern_Windows.zip)
- [Mac ZIP](https://github.com/ingunbi/godot-forest-lantern/releases/download/v0.1.0/ForestLantern_Mac.zip)
- [Godot 프로젝트 ZIP](https://github.com/ingunbi/godot-forest-lantern/archive/refs/heads/main.zip)

## 실제 실행 화면

![게임 실행 화면](docs/screenshot.png)

## 조작

- WASD / 방향키: 이동
- J 또는 마우스 왼쪽 클릭: 공격 (클릭은 커서 방향)
- Space: 짧은 회피, Q: 회복약
- E: 대화·조각 수집·장면 이동
- H: 목표 힌트, Esc: 메뉴, 메뉴에서 R: 새 게임 확인

## 진행 흐름 · 막히면 보기

1. 마을 중앙 장로에게 E로 말을 걸어 임무를 받습니다.
2. 북쪽 안개 숲 입구에서 E를 누릅니다.
3. 숲의 북서·북동·남서 쪽 빛 조각을 E로 모읍니다.
4. 북쪽 유적 입구를 열고 수호자를 진정시킵니다. 붉은 원이 나오면 밖으로 회피하세요.
5. 남쪽 출구를 따라 마을로 돌아가 장로에게 보고합니다.
체력·약은 마을 모닥불에서 채울 수 있습니다. 쓰러져도 퀘스트·조각은 유지됩니다.

## 엔진에서 살펴볼 것

- `scenes/main.tscn`: 게임과 HUD, 플레이어. 실행 시 마을 씬을 불러옵니다.
- `scenes/village.tscn`, `forest.tscn`, `ruins.tscn`: 각각 독립된 편집 가능 지도
- `scenes/*_tiles.tscn`: TileMapLayer와 TileSet. 에디터에서 타일 지도를 확인할 수 있습니다.
- `scenes/hero.tscn`: AnimatedSprite2D, Camera2D, PointLight2D
- `scenes/wisp.tscn`, `guardian.tscn`: 재사용 적 씬
- `scripts/world.gd`: 퀘스트, 장면 전환, AStarGrid2D 길찾기와 저장
- `data/*.json`: 길찾기용 막힌 칸. 벽 충돌을 바꿀 때 이 정보도 맞춰야 합니다.
- `assets/*.svg`: 직접 작성한 벡터 그림. 이미지 생성 AI로 만든 래스터 그림은 아닙니다.

## 안내

- 코드·그림·합성 효과음은 이 수업 샘플을 위해 AI와 함께 작성했습니다. 외부 게임 에셋과 음악은 사용하지 않았습니다.
- 한국어 표시는 Windows 맑은 고딕 / macOS Apple SD Gothic Neo / Linux Noto Sans CJK KR 등 설치된 시스템 글꼴을 사용합니다. 글꼴 파일은 동봉하지 않았습니다.
- Compatibility 렌더러를 사용합니다.
- Mac 실행 파일은 개발용 미서명 빌드입니다. 차단되면 Godot에서 프로젝트를 여는 방법을 사용하세요.
- Windows·Mac 빌드와 초기 실행 화면을 확인했습니다. 전체 진행과 난이도는 아직 플레이 검증하지 않았습니다.
- 씬과 스크립트를 수정한 뒤 백업 ZIP과 섞어 덮어쓰지 마세요.
