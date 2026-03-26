# harness-init

AI coding agent harness generator for frontend projects.

Analyzes your project's tech stack and generates a complete set of configuration files so AI coding agents (Claude Code, Cursor, Copilot, etc.) can work effectively on your codebase.

## Install

```bash
npx skills add fadeguy/harness-init
```

## What it does

When you run `/harness-init` (or ask your agent to set up a harness), it:

1. **Detects** your project's tech stack automatically (framework, package manager, testing, state management, styling)
2. **Generates** a customized harness with 16+ files across 5 layers
3. **Merges** safely if you already have existing configuration — never overwrites your content

## Generated Harness Structure

```
CLAUDE.md                          # Project rules, conventions, commands
handoff.md                         # Session handoff template
plan.md                            # Work plan template
.claude/
  settings.json                    # Permissions + hooks config
  hooks/
    protect-files.sh               # Block edits to .env, ios/, android/
    auto-format.sh                 # Auto-run Prettier after edits
    pre-commit-check.sh            # Typecheck + test before commits
  rules/
    testing.md                     # Test conventions (Jest/Vitest + RTL/RNTL)
    styling.md                     # Styling rules (StyleSheet/Tailwind/etc.)
    navigation.md                  # Routing rules (Expo Router/App Router/etc.)
    state-management.md            # State management patterns
  skills/
    plan/SKILL.md                  # /plan [task-name]
    handoff/SKILL.md               # /handoff
    verify/SKILL.md                # /verify
    new-feature/SKILL.md           # /new-feature [name]
    fix-bug/SKILL.md               # /fix-bug [symptom]
```

## Supported Tech Stacks

| Category | Detected |
|----------|----------|
| Framework | React Native (Expo / bare), React, Next.js |
| Routing | Expo Router, React Navigation, Next.js App Router, React Router |
| Package Manager | pnpm, yarn, npm, bun |
| Language | TypeScript (strict mode detection) |
| Testing | Jest, Vitest, RNTL, RTL, Playwright, Cypress |
| State | Zustand, TanStack Query, Redux Toolkit, Jotai, Recoil, MobX |
| Styling | NativeWind/Tailwind, styled-components, Emotion, Tamagui |

## Agent Compatibility

| Layer | Claude Code | Cursor | Other Agents |
|-------|------------|--------|--------------|
| Knowledge (CLAUDE.md) | ✅ | ✅ | ✅ |
| Memory (handoff/plan) | ✅ | ✅ | ✅ |
| Permissions (settings.json) | ✅ | ❌ | ❌ |
| Hooks (auto-format, etc.) | ✅ | ❌ | Cline only |
| Slash Commands | ✅ | ❌ | ❌ |

## License

MIT
