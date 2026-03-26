# React / Next.js 웹 프로젝트 하네스 레퍼런스

이 파일은 React 또는 Next.js 기반 웹 프로젝트의 하네스 생성 시 참고 템플릿입니다.

---

## CLAUDE.md 템플릿 섹션

### 기술 스택 — Next.js (App Router)
```markdown
- **Framework**: Next.js {VERSION} (App Router)
- **Language**: TypeScript (strict mode)
- **Package Manager**: {pnpm|yarn|npm|bun}
- **Testing**: {Vitest|Jest} + React Testing Library + {Playwright|Cypress}
- **Styling**: {Tailwind CSS|CSS Modules|styled-components|emotion}
- **Linting**: ESLint (next config) + Prettier
```

### 기술 스택 — React (Vite/CRA)
```markdown
- **Framework**: React {VERSION} + {Vite|CRA}
- **Language**: TypeScript (strict mode)
- **Package Manager**: {pnpm|yarn|npm|bun}
- **Routing**: {React Router v6|TanStack Router}
- **Testing**: {Vitest|Jest} + React Testing Library
- **Styling**: {Tailwind CSS|CSS Modules|styled-components|emotion}
```

### 프로젝트 구조 — Next.js App Router
```
app/                    # App Router — file-based routing
  (marketing)/          # Route group
  (dashboard)/          # Route group
  layout.tsx            # Root layout
  page.tsx              # Home page
  error.tsx             # Error boundary
  loading.tsx           # Loading UI
  not-found.tsx         # 404
src/
  components/           # 재사용 UI 컴포넌트
    ui/                 # 디자인 시스템 primitives
  features/             # 기능별 모듈 (co-located)
  hooks/                # 공통 커스텀 hooks
  lib/                  # 유틸리티, 헬퍼
  services/             # API 클라이언트, external 서비스
  stores/               # 클라이언트 상태 관리
  types/                # 공통 타입 정의
public/                 # 정적 자산
```

### 프로젝트 구조 — React + Vite
```
src/
  pages/                # 페이지 컴포넌트 (또는 routes/)
  components/           # 재사용 UI 컴포넌트
    ui/                 # 디자인 시스템 primitives
  features/             # 기능별 모듈
  hooks/                # 공통 커스텀 hooks
  services/             # API 클라이언트
  stores/               # 상태 관리
  types/                # 공통 타입 정의
  utils/                # 유틸리티
public/                 # 정적 자산
```

### 코딩 컨벤션 — Next.js 특화
```markdown
- Server Components가 기본 — 'use client'는 필요한 컴포넌트에만 명시
- Data fetching은 Server Component에서 직접 수행 (useEffect 지양)
- Route Handlers (`app/api/`)로 API 엔드포인트 처리
- Image는 `next/image`, Link는 `next/link` 사용 필수
- Metadata API로 SEO 처리 (`generateMetadata` / `metadata` export)
- 환경 변수: 클라이언트용은 `NEXT_PUBLIC_` 접두사 필수
```

### 코딩 컨벤션 — React 공통
```markdown
- 함수형 컴포넌트 + hooks only
- 컴포넌트 파일은 PascalCase: `Button.tsx`, `UserProfile.tsx`
- 커스텀 hook은 `use` 접두사: `useAuth.ts`, `useDebounce.ts`
- Props 타입은 컴포넌트와 같은 파일에 정의 (별도 types.ts 아님, 공유되는 경우는 예외)
- children props는 `React.PropsWithChildren<T>` 또는 `ReactNode` 명시
```

### 명령어 — Next.js
```markdown
- install: `{pm} install`
- dev: `{pm} dev`
- build: `{pm} build`
- start: `{pm} start`
- test: `{pm} test`
- lint: `{pm} lint`
- typecheck: `{pm} tsc --noEmit`
```

### 명령어 — React + Vite
```markdown
- install: `{pm} install`
- dev: `{pm} dev`
- build: `{pm} build`
- preview: `{pm} preview`
- test: `{pm} test`
- lint: `{pm} lint`
- typecheck: `{pm} tsc --noEmit`
```

---

## settings.json 템플릿 — Next.js

```json
{
  "permissions": {
    "allow": [
      "Read", "Edit", "Write", "Glob", "Grep",
      "Bash({pm} test)", "Bash({pm} test -- *)",
      "Bash({pm} lint)", "Bash({pm} tsc --noEmit)",
      "Bash({pm} dev)", "Bash({pm} build)",
      "Bash({pm} install)", "Bash({pm} add *)"
    ],
    "deny": [
      "Read(./.env)", "Read(./.env.*)",
      "Edit(./.env)", "Edit(./.env.*)",
      "Bash(rm -rf *)", "Bash(git push --force*)",
      "Edit(./.next/**)"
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
  - "e2e/**"
---
```
핵심 규칙:
- React Testing Library 사용, enzyme/shallow rendering 금지
- `render()` → `screen` 패턴
- 접근성 쿼리 우선 (`getByRole` > `getByText` > `getByTestId`)
- 비동기: `waitFor`, `findBy*` 사용
- E2E는 Playwright 또는 Cypress (프로젝트에 따라)

### styling.md (Tailwind 사용 시)
```yaml
---
paths:
  - "src/components/**/*.tsx"
  - "src/features/**/components/**/*.tsx"
  - "tailwind.config.*"
---
```
핵심 규칙:
- 유틸리티 클래스 우선, 커스텀 CSS 최소화
- 반복 패턴은 `@apply`보다 컴포넌트 추출 선호
- 디자인 토큰은 `tailwind.config`의 `theme.extend`에서 관리
- cn() 또는 clsx()로 조건부 클래스 결합

### navigation.md (Next.js App Router)
```yaml
---
paths:
  - "app/**/*.tsx"
  - "app/**/layout.tsx"
  - "app/**/page.tsx"
---
```
핵심 규칙:
- `page.tsx` = 라우트, `layout.tsx` = 공유 레이아웃
- Route Groups `(name)/`로 레이아웃 공유 없이 URL 구조 정리
- `loading.tsx`, `error.tsx`로 라우트별 UI 상태 처리
- Parallel Routes `@slot/`, Intercepting Routes `(.)path` 활용
- `middleware.ts`로 인증/리다이렉트 처리

### state-management.md
서버 상태는 Server Components + fetch로 자연스럽게 처리.
클라이언트 상태만 Zustand/Jotai 등으로 관리.
TanStack Query는 클라이언트 컴포넌트에서 서버 데이터 캐싱이 필요할 때.
