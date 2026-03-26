# Slash Command 템플릿

이 파일은 하네스에 포함될 커스텀 slash commands의 SKILL.md 템플릿입니다.
각 command는 `.claude/skills/{command-name}/SKILL.md`로 생성됩니다.
`{pm}`은 감지된 패키지 매니저로 치환하세요.

---

## /plan [작업명]

```yaml
---
name: plan
description: 새 작업 계획을 수립하고 plan.md를 갱신합니다
disable-model-invocation: true
argument-hint: [작업명 또는 작업 설명]
allowed-tools: Read, Write, Edit, Bash, Grep, Glob
---
```

### 절차:
1. 기존 `plan.md` 읽기
2. 이전 계획이 미완료라면 `handoff.md`에 중단 사유 기록
3. `$ARGUMENTS` 기반으로 새 계획 작성:
   - 목표, 영향 범위, 플랫폼 고려사항, 완료 기준, 단계별 체크리스트
4. `plan.md`에 기록하고 사용자에게 요약

---

## /handoff

```yaml
---
name: handoff
description: 세션을 종료하고 handoff.md를 갱신합니다. 검증도 함께 실행합니다.
disable-model-invocation: true
allowed-tools: Read, Write, Edit, Bash, Grep, Glob
---
```

### 절차:
1. 검증: `{pm} tsc --noEmit`, `{pm} lint`, `{pm} test --passWithNoTests`
2. `git diff --name-only`로 변경 파일 수집
3. `plan.md` 읽어서 완료/미완료 파악
4. `handoff.md` 갱신: 작업 요약, 변경 파일, 검증 상태 테이블, 막힌 점, 다음 단계
5. `plan.md` 완료 항목 체크

핵심: 다음 세션의 Claude가 `handoff.md`만 읽고도 이어서 작업 가능하게 작성.

---

## /verify

```yaml
---
name: verify
description: TypeScript 타입체크, 린트, 테스트를 한 번에 실행합니다
disable-model-invocation: true
allowed-tools: Bash
---
```

### 절차:
1. `{pm} tsc --noEmit` → 2. `{pm} lint` → 3. `{pm} test --passWithNoTests`
4. 결과 요약 (✅/❌ + 실패 항목 에러 내용 첨부)

---

## /new-feature [기능명]

```yaml
---
name: new-feature
description: 새 기능 구현 워크플로우를 시작합니다
disable-model-invocation: true
argument-hint: [기능명 또는 기능 설명]
allowed-tools: Read, Write, Edit, Bash, Grep, Glob
---
```

### 절차:
Phase 1 준비: 요구사항 분석 → 관련 코드 탐색 → plan.md 작성 → 사용자 확인
Phase 2 구현: 타입 정의 → 서비스/API → 상태 관리 → UI → 라우트 연결
Phase 3 검증: 테스트 작성 → /verify → plan.md 업데이트

---

## /fix-bug [증상]

```yaml
---
name: fix-bug
description: 버그 수정 워크플로우를 시작합니다
disable-model-invocation: true
argument-hint: [버그 설명 또는 증상]
allowed-tools: Read, Write, Edit, Bash, Grep, Glob
---
```

### 절차:
Phase 1 진단: 증상 파악 → 코드 검색 → root cause 분석 → plan.md 기록
Phase 2 수정: 최소 범위 수정 + 회귀 방지 테스트 작성
Phase 3 검증: /verify → 수정 전후 차이 설명 → plan.md 업데이트

주의: 한 번에 한 버그만. 수정과 리팩토링은 분리.
