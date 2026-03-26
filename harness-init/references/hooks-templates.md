# Hook 스크립트 템플릿

모든 hook은 `.claude/hooks/`에 위치하며, 실행 권한(`chmod +x`)이 필요합니다.
프로젝트의 패키지 매니저(`{pm}`)와 보호 대상 경로를 치환하여 사용하세요.

---

## protect-files.sh — 보호 파일 수정 차단

PreToolUse (Edit|Write) hook. 보호 대상 파일에 대한 수정 시도를 차단합니다.

```bash
#!/bin/bash
INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // .tool_input.filePath // empty')

if [ -z "$FILE_PATH" ]; then
  exit 0
fi

# 보호 대상 패턴 (프로젝트에 맞게 조정)
PROTECTED_PATTERNS=(
  ".env"
  ".env.*"
  "node_modules/"
  ".git/"
)

# React Native 프로젝트 추가 보호
RN_PATTERNS=(
  "ios/Pods/"
  "ios/*.xcworkspace/"
  "android/build/"
  "android/.gradle/"
  "android/app/build/"
)

# Next.js 프로젝트 추가 보호
NEXT_PATTERNS=(
  ".next/"
  "out/"
)

# 프로젝트 타입에 따라 적절한 패턴 배열을 PROTECTED_PATTERNS에 추가
# RN 프로젝트: PROTECTED_PATTERNS+=("${RN_PATTERNS[@]}")
# Next.js 프로젝트: PROTECTED_PATTERNS+=("${NEXT_PATTERNS[@]}")

for pattern in "${PROTECTED_PATTERNS[@]}"; do
  if [[ "$FILE_PATH" == *"$pattern"* ]]; then
    echo "🚫 보호된 파일입니다: $FILE_PATH (패턴: $pattern)" >&2
    exit 2
  fi
done

exit 0
```

---

## auto-format.sh — 편집 후 자동 포맷

PostToolUse (Edit|Write) hook. 수정된 파일에 Prettier를 자동 실행합니다.

```bash
#!/bin/bash
INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // .tool_input.filePath // empty')

if [ -z "$FILE_PATH" ]; then
  exit 0
fi

# 포맷 대상 확장자
case "$FILE_PATH" in
  *.ts|*.tsx|*.js|*.jsx|*.json|*.css|*.scss|*.md)
    # Prettier가 설치되어 있는지 확인
    if command -v npx &> /dev/null && [ -f "node_modules/.bin/prettier" ]; then
      npx prettier --write "$FILE_PATH" 2>/dev/null
    fi
    ;;
esac

exit 0
```

---

## pre-commit-check.sh — 커밋 전 검증

PreToolUse (Bash) hook. `git commit` 명령 감지 시 typecheck + test를 실행합니다.

```bash
#!/bin/bash
INPUT=$(cat)
TOOL_NAME=$(echo "$INPUT" | jq -r '.tool_name // empty')
COMMAND=$(echo "$INPUT" | jq -r '.tool_input.command // empty')

if [[ "$TOOL_NAME" != "Bash" ]]; then
  exit 0
fi

if [[ "$COMMAND" != *"git commit"* ]]; then
  exit 0
fi

echo "🔍 커밋 전 검증 실행 중..." >&2

# TypeScript 타입 체크
if ! {pm} tsc --noEmit 2>/dev/null; then
  echo "❌ TypeScript 타입 에러가 있습니다. 커밋을 중단합니다." >&2
  echo "   → {pm} tsc --noEmit 로 에러를 확인하세요." >&2
  exit 2
fi

# 테스트 실행
if ! {pm} test --passWithNoTests 2>/dev/null; then
  echo "❌ 테스트 실패. 커밋을 중단합니다." >&2
  echo "   → {pm} test 로 실패한 테스트를 확인하세요." >&2
  exit 2
fi

echo "✅ 타입체크 + 테스트 통과. 커밋을 진행합니다." >&2
exit 0
```

---

## settings.json hooks 설정

settings.json의 `hooks` 섹션에 아래 내용을 추가합니다:

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Edit|Write",
        "hooks": [
          {
            "type": "command",
            "command": "./.claude/hooks/protect-files.sh",
            "timeout": 10
          }
        ]
      },
      {
        "matcher": "Bash",
        "hooks": [
          {
            "type": "command",
            "command": "./.claude/hooks/pre-commit-check.sh",
            "timeout": 120
          }
        ]
      }
    ],
    "PostToolUse": [
      {
        "matcher": "Edit|Write",
        "hooks": [
          {
            "type": "command",
            "command": "./.claude/hooks/auto-format.sh",
            "timeout": 30
          }
        ]
      }
    ]
  }
}
```
