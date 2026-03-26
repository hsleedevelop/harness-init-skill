# Expo + React Native 하네스 레퍼런스

이 파일은 Expo 기반 React Native 프로젝트의 하네스 생성 시 참고 템플릿입니다.
감지된 프로젝트 정보에 따라 아래 내용을 선택적으로 적용하세요.

---

## CLAUDE.md 템플릿 섹션

### 기술 스택
```markdown
- **Runtime**: React Native (Expo SDK {VERSION}+, Expo Router v{VERSION})
- **Language**: TypeScript (strict mode)
- **Package Manager**: {pnpm|yarn|npm|bun}
- **Testing**: {Jest + React Native Testing Library | Vitest}
- **Linting**: ESLint (expo config) + Prettier
```

### 프로젝트 구조 (Expo Router)
```
app/                    # Expo Router - file-based routing
  (tabs)/               # Tab navigator group
  (auth)/               # Auth flow group
  _layout.tsx           # Root layout
  +not-found.tsx        # 404 fallback
src/
  components/           # 재사용 UI 컴포넌트
    ui/                 # 기본 디자인 시스템 컴포넌트
  features/             # 기능별 모듈 (co-located)
    [feature]/
      components/       # feature-scoped 컴포넌트
      hooks/            # feature-scoped hooks
      utils/            # feature-scoped 유틸
      types.ts          # feature-scoped 타입
  hooks/                # 공통 커스텀 hooks
  services/             # API 클라이언트, external service 래퍼
  stores/               # 전역 상태 관리
  constants/            # 앱 상수, config
  types/                # 공통 타입 정의
  utils/                # 공통 유틸리티
assets/                 # 이미지, 폰트 등 정적 자산
```

### 프로젝트 구조 (React Navigation — Expo Router 미사용 시)
```
src/
  navigation/           # React Navigation 설정
    RootNavigator.tsx
    TabNavigator.tsx
    AuthNavigator.tsx
    types.ts            # Navigation param types
  screens/              # 화면 컴포넌트
  components/           # 재사용 UI 컴포넌트
  features/             # 기능별 모듈
  hooks/                # 공통 커스텀 hooks
  services/             # API 클라이언트
  stores/               # 전역 상태 관리
  types/                # 공통 타입 정의
  utils/                # 공통 유틸리티
assets/                 # 정적 자산
```

### 코딩 컨벤션 — TypeScript
```markdown
- `strict: true` 필수, `any` 사용 금지 (불가피한 경우 `// eslint-disable-next-line` + 사유 주석)
- API 응답은 반드시 타입 정의 후 사용 (Zod schema 또는 interface)
- barrel export(`index.ts`) 사용 — 단, circular dependency 주의
- `as` type assertion 보다 type guard 함수 선호
- enum 대신 `as const` 객체 사용
```

### 코딩 컨벤션 — React Native
```markdown
- 함수형 컴포넌트 + hooks only (class component 금지)
- `StyleSheet.create()` 사용 — inline style 지양
- Platform-specific 코드는 `.ios.ts` / `.android.ts` 확장자 분리 또는 `Platform.select()`
- 리스트 렌더링은 `FlashList` 우선 고려, 최소 `FlatList` 사용 (`ScrollView` + map 금지)
- 이미지는 `expo-image` 사용 권장
```

### 코딩 컨벤션 — Expo Router
```markdown
- 파일 기반 라우팅 — `app/` 디렉토리 구조가 곧 네비게이션
- Layout Route(`_layout.tsx`)에서 공통 UI/Provider 처리
- `useLocalSearchParams()` / `useGlobalSearchParams()` 로 params 접근
- deep linking은 Expo Router가 자동 처리 — 수동 linking config 불필요
```

### 명령어 (패키지 매니저에 따라 치환)
```markdown
- install: `{pm} install`
- dev: `{pm} expo start`
- test: `{pm} test`
- test:watch: `{pm} test -- --watch`
- lint: `{pm} lint`
- typecheck: `{pm} tsc --noEmit`
- build:ios: `{pm} expo run:ios`
- build:android: `{pm} expo run:android`
- prebuild: `{pm} expo prebuild --clean`
```

### 안전 규칙
```markdown
- `.env*` 파일 절대 수정 금지
- `app.config.ts` 수정 시 반드시 사전 확인
- 테스트 통과 확인 후 커밋 (`{pm} test && {pm} tsc --noEmit`)
- 파일 삭제 전 반드시 확인
- native 모듈 추가 시 `prebuild` 필요 여부 확인
- `node_modules/`, `ios/`, `android/` 디렉토리 직접 수정 금지
```

---

## settings.json 템플릿

패키지 매니저(`{pm}`)와 프로젝트 scripts에 맞게 치환:

```json
{
  "permissions": {
    "allow": [
      "Read", "Edit", "Write", "Glob", "Grep",
      "Bash({pm} test)", "Bash({pm} test -- *)",
      "Bash({pm} lint)", "Bash({pm} tsc --noEmit)",
      "Bash({pm} expo start)", "Bash({pm} expo prebuild *)",
      "Bash({pm} install)", "Bash({pm} add *)",
      "Bash(npx expo install *)"
    ],
    "deny": [
      "Read(./.env)", "Read(./.env.*)",
      "Edit(./.env)", "Edit(./.env.*)",
      "Bash(rm -rf *)", "Bash(git push --force*)",
      "Edit(./ios/**)", "Edit(./android/**)"
    ]
  }
}
```

---

## rules 템플릿

### testing.md
```yaml
---
paths:
  - "**/*.test.ts"
  - "**/*.test.tsx"
  - "**/__tests__/**"
---
```
핵심 규칙:
- React Native Testing Library 사용, enzyme/shallow rendering 금지
- `render()` → `screen` 패턴 사용
- `getByRole`, `getByText` 등 접근성 쿼리 우선, testID는 최후 수단
- 비동기 동작은 `waitFor` / `findBy*` 사용
- mocking: MSW로 API, jest.mock()으로 네이티브 모듈
- 파일 네이밍: `ComponentName.test.tsx`
- `act()` 경고 무시하지 말고 원인 해결

### styling.md
```yaml
---
paths:
  - "src/components/**/*.tsx"
  - "src/features/**/components/**/*.tsx"
  - "src/constants/theme*"
---
```
핵심 규칙:
- `StyleSheet.create()` 사용, inline style 최소화
- 디자인 토큰은 `src/constants/theme.ts`에서 중앙 관리
- Safe Area: `useSafeAreaInsets()` 사용 (SafeAreaView보다 유연)
- 반응형: `useWindowDimensions()` 또는 `Dimensions.get('window')`
- 애니메이션: `react-native-reanimated` 권장, Animated API는 간단한 경우만
- 다크 모드: `useColorScheme()` + 테마 컨텍스트

### navigation.md (Expo Router)
```yaml
---
paths:
  - "app/**/*.tsx"
  - "app/**/_layout.tsx"
---
```
핵심 규칙:
- 파일 = 라우트 (네이밍이 곧 URL 경로)
- Layout groups: `(groupName)/`으로 네비게이터 구분
- 동적 라우트: `[param].tsx`, catch-all: `[...slug].tsx`
- `_layout.tsx`에서 `<Stack>`, `<Tabs>` 등 네비게이터 설정
- 인증 분기: `(auth)/` vs `(tabs)/` 그룹으로 분리, redirect는 루트 layout에서 처리

### state-management.md
```yaml
---
paths:
  - "src/stores/**/*.ts"
  - "src/hooks/**/*.ts"
  - "src/features/**/hooks/**/*.ts"
  - "src/services/**/*.ts"
---
```
감지된 상태 관리 라이브러리에 따라 내용 조정.
