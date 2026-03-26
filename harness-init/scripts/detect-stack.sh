#!/bin/bash
# detect-stack.sh — 프로젝트 기술 스택 자동 감지
# 사용법: bash detect-stack.sh [프로젝트 루트 경로]
# 출력: JSON 형식의 감지 결과

PROJECT_ROOT="${1:-.}"

# JSON 출력 빌더
result='{}'

add_field() {
  result=$(echo "$result" | jq --arg k "$1" --arg v "$2" '. + {($k): $v}')
}
add_bool() {
  result=$(echo "$result" | jq --arg k "$1" --argjson v "$2" '. + {($k): $v}')
}
add_array() {
  result=$(echo "$result" | jq --arg k "$1" --argjson v "$2" '. + {($k): $v}')
}

# --- 패키지 매니저 감지 ---
if [ -f "$PROJECT_ROOT/pnpm-lock.yaml" ]; then
  add_field "packageManager" "pnpm"
elif [ -f "$PROJECT_ROOT/yarn.lock" ]; then
  add_field "packageManager" "yarn"
elif [ -f "$PROJECT_ROOT/bun.lockb" ] || [ -f "$PROJECT_ROOT/bun.lock" ]; then
  add_field "packageManager" "bun"
elif [ -f "$PROJECT_ROOT/package-lock.json" ]; then
  add_field "packageManager" "npm"
else
  add_field "packageManager" "unknown"
fi

# --- package.json 분석 ---
PKG="$PROJECT_ROOT/package.json"
if [ -f "$PKG" ]; then
  add_bool "hasPackageJson" true

  # 프레임워크 감지
  DEPS=$(jq -r '(.dependencies // {}) + (.devDependencies // {}) | keys[]' "$PKG" 2>/dev/null)

  # React Native
  if echo "$DEPS" | grep -q "^react-native$"; then
    add_bool "reactNative" true

    # Expo 감지
    if echo "$DEPS" | grep -q "^expo$"; then
      add_bool "expo" true
      EXPO_VER=$(jq -r '.dependencies.expo // .devDependencies.expo // "unknown"' "$PKG")
      add_field "expoVersion" "$EXPO_VER"

      # Expo Router
      if echo "$DEPS" | grep -q "^expo-router$"; then
        add_bool "expoRouter" true
      else
        add_bool "expoRouter" false
      fi
    else
      add_bool "expo" false
      add_bool "expoRouter" false
    fi

    # React Navigation (bare RN)
    if echo "$DEPS" | grep -q "^@react-navigation/"; then
      add_bool "reactNavigation" true
    else
      add_bool "reactNavigation" false
    fi
  else
    add_bool "reactNative" false
    add_bool "expo" false
    add_bool "expoRouter" false
    add_bool "reactNavigation" false
  fi

  # React (웹)
  if echo "$DEPS" | grep -q "^react-dom$"; then
    add_bool "reactWeb" true
  else
    add_bool "reactWeb" false
  fi

  # Next.js
  if echo "$DEPS" | grep -q "^next$"; then
    add_bool "nextjs" true
    NEXT_VER=$(jq -r '.dependencies.next // .devDependencies.next // "unknown"' "$PKG")
    add_field "nextVersion" "$NEXT_VER"
  else
    add_bool "nextjs" false
  fi

  # TypeScript
  if echo "$DEPS" | grep -q "^typescript$"; then
    add_bool "typescript" true
  else
    add_bool "typescript" false
  fi

  # 상태 관리
  STATE_LIBS='[]'
  echo "$DEPS" | grep -q "^zustand$" && STATE_LIBS=$(echo "$STATE_LIBS" | jq '. + ["zustand"]')
  echo "$DEPS" | grep -q "^@tanstack/react-query$" && STATE_LIBS=$(echo "$STATE_LIBS" | jq '. + ["tanstack-query"]')
  echo "$DEPS" | grep -q "^@reduxjs/toolkit$" && STATE_LIBS=$(echo "$STATE_LIBS" | jq '. + ["redux-toolkit"]')
  echo "$DEPS" | grep -q "^jotai$" && STATE_LIBS=$(echo "$STATE_LIBS" | jq '. + ["jotai"]')
  echo "$DEPS" | grep -q "^recoil$" && STATE_LIBS=$(echo "$STATE_LIBS" | jq '. + ["recoil"]')
  echo "$DEPS" | grep -q "^mobx$" && STATE_LIBS=$(echo "$STATE_LIBS" | jq '. + ["mobx"]')
  add_array "stateManagement" "$STATE_LIBS"

  # 테스트
  TEST_LIBS='[]'
  echo "$DEPS" | grep -q "^jest$" && TEST_LIBS=$(echo "$TEST_LIBS" | jq '. + ["jest"]')
  echo "$DEPS" | grep -q "^vitest$" && TEST_LIBS=$(echo "$TEST_LIBS" | jq '. + ["vitest"]')
  echo "$DEPS" | grep -q "^@testing-library/react-native$" && TEST_LIBS=$(echo "$TEST_LIBS" | jq '. + ["rntl"]')
  echo "$DEPS" | grep -q "^@testing-library/react$" && TEST_LIBS=$(echo "$TEST_LIBS" | jq '. + ["rtl"]')
  echo "$DEPS" | grep -q "^playwright$\|^@playwright/test$" && TEST_LIBS=$(echo "$TEST_LIBS" | jq '. + ["playwright"]')
  echo "$DEPS" | grep -q "^cypress$" && TEST_LIBS=$(echo "$TEST_LIBS" | jq '. + ["cypress"]')
  add_array "testing" "$TEST_LIBS"

  # 스타일링
  STYLE_LIBS='[]'
  echo "$DEPS" | grep -q "^tailwindcss$\|^nativewind$" && STYLE_LIBS=$(echo "$STYLE_LIBS" | jq '. + ["tailwind/nativewind"]')
  echo "$DEPS" | grep -q "^styled-components$" && STYLE_LIBS=$(echo "$STYLE_LIBS" | jq '. + ["styled-components"]')
  echo "$DEPS" | grep -q "^@emotion/" && STYLE_LIBS=$(echo "$STYLE_LIBS" | jq '. + ["emotion"]')
  echo "$DEPS" | grep -q "^tamagui$\|^@tamagui/" && STYLE_LIBS=$(echo "$STYLE_LIBS" | jq '. + ["tamagui"]')
  echo "$DEPS" | grep -q "^gluestack-ui$\|^@gluestack/" && STYLE_LIBS=$(echo "$STYLE_LIBS" | jq '. + ["gluestack"]')
  add_array "styling" "$STYLE_LIBS"

  # 스크립트
  SCRIPTS=$(jq -r '.scripts // {} | keys[]' "$PKG" 2>/dev/null | tr '\n' ',' | sed 's/,$//')
  add_field "scripts" "$SCRIPTS"

else
  add_bool "hasPackageJson" false
fi

# --- tsconfig 확인 ---
if [ -f "$PROJECT_ROOT/tsconfig.json" ]; then
  add_bool "hasTsconfig" true
  STRICT=$(jq -r '.compilerOptions.strict // false' "$PROJECT_ROOT/tsconfig.json" 2>/dev/null)
  add_field "tsStrict" "$STRICT"
else
  add_bool "hasTsconfig" false
fi

# --- 디렉토리 구조 ---
DIRS='[]'
for dir in app src pages components lib utils hooks services stores features assets public; do
  [ -d "$PROJECT_ROOT/$dir" ] && DIRS=$(echo "$DIRS" | jq --arg d "$dir" '. + [$d]')
done
add_array "directories" "$DIRS"

# --- 기존 하네스 감지 ---
add_bool "hasClaudeDir" "$([ -d "$PROJECT_ROOT/.claude" ] && echo true || echo false)"
add_bool "hasClaudeMd" "$([ -f "$PROJECT_ROOT/CLAUDE.md" ] && echo true || echo false)"
add_bool "hasHandoff" "$([ -f "$PROJECT_ROOT/handoff.md" ] && echo true || echo false)"
add_bool "hasPlan" "$([ -f "$PROJECT_ROOT/plan.md" ] && echo true || echo false)"

# --- 결과 출력 ---
echo "$result" | jq .
