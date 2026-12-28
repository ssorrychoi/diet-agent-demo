# 식단 분석 에이전트 데모

스프린트에서 매니저가 손으로 하던 식단 분석을 에이전트가 먼저 처리하고, 사람은 남은 일만 확인하는 포트폴리오 웹사이트입니다.
저장한 결과로 움직이며 서버나 AI를 부르지 않습니다.

웹에서 보기: https://ssorrychoi.github.io/diet-agent-demo/

## 실행

```sh
flutter pub get
flutter run -d chrome
```

## 확인

```sh
flutter analyze
flutter test
```

## 배포용 파일 만들기

```sh
flutter build web --release --no-web-resources-cdn --base-href /diet-agent-demo/
```

`build/web` 폴더를 `gh-pages` 브랜치에 올리면 GitHub Pages가 보여줍니다.

## 구조

- `lib/demo_state.dart`: 식단 10건과 누를 때마다 바뀌는 상태
- `lib/meal.dart`: 식단 모델, 열량 계산과 검산 규칙
- `lib/tutorial_text.dart`: 튜토리얼 단계마다 보이는 설명
- `lib/intro_view.dart`, `lib/tutorial_view.dart`, `lib/inbox_view.dart`: 시작 화면, 따라 하기, 업무함
- `lib/config.dart`: 끝 화면의 기획서와 코드 주소, 만든 사람의 이름과 연락처
- `lib/widgets/`: 화면 조각
- `web/diet-agent-plan.pptx`: 끝 화면에서 내려받는 기획서

## 출처

- 음식 열량: 식약처 전국통합식품영양성분정보
- 영양정보 사진: Open Food Facts 기여자, CC BY-SA 3.0, 표 부분만 잘라 사용
- 글꼴: IBM Plex Sans KR, SIL Open Font License (`assets/fonts/OFL.txt`)

## 실제 실행 기록과 예시

`lib/demo_state.dart`에서 `AgentStep.recorded`로 만든 단계는 2026년 12월 28일에 서버의 웹검색을 실제로 실행한 기록(`web-results.json`)에서 옮긴 것입니다. 맛군밤은 `name-01`, 육개장은 `value-01`, 포테토칩은 `name-06`입니다. 화면에는 "실제 실행 기록" 상자로 나옵니다. 나머지 단계와 음식 사진 식단은 흐름을 보여주는 예시입니다.
