---
name: harness-init
description: >
  Analyzes a project and generates a complete AI coding agent harness
  (CLAUDE.md, handoff.md, plan.md, hooks, rules, slash commands).
  Use for new project setup, adding agent environment to existing projects,
  or when asked to "init harness", "setup claude", "bootstrap project",
  "하네스 설정", "프로젝트 부트스트랩".
  Optimized for React Native, Expo, React, Next.js, TypeScript frontend projects.
---

# /harness-init — AI Agent Harness Template Generator

This skill analyzes a project and generates harness files so that AI coding agents
(Claude Code, Cursor, Copilot, etc.) can work effectively on the project.

The harness consists of 5 layers:

| Layer | Files | Role |
|-------|-------|------|
| Knowledge | `CLAUDE.md` | Project rules, tech stack, conventions |
| Memory | `handoff.md`, `plan.md` | Context persistence across sessions |
| Permission | `.claude/settings.json` | Tool permission management |
| Automation | `.claude/hooks/*.sh` | File protection, auto-format, commit validation |
| Workflow | `.claude/skills/*/SKILL.md` | Custom slash commands |

> Note: Permission/Automation/Workflow layers are Claude Code specific.
> For other agents, the Knowledge and Memory layers still apply universally.

---

## Execution Steps

### Phase 1: Project Analysis

Use the project root from `$ARGUMENTS`, or the current directory if omitted.

1. **Run the detection script**
   ```bash
   bash <this-skill-directory>/scripts/detect-stack.sh <project-root>
   ```
   Where `<this-skill-directory>` is the directory containing this SKILL.md file.
   The script outputs JSON with detected stack info.

2. **Manual supplementary analysis** — check what the script can't detect:
   - Directory structure patterns (`app/`, `src/`, `pages/`, etc.)
   - Existing `.claude/` directory and contents
   - Existing CLAUDE.md and its contents
   - Tooling configs: `.eslintrc`, `.prettierrc`, `jest.config`, etc.
   - `app.json` / `app.config.ts` (Expo settings)

3. **Show analysis results to the user and confirm**:
   ```
   🔍 Project Analysis:
   - Framework: React Native (Expo SDK 52)
   - Routing: Expo Router v4
   - Package Manager: pnpm
   - Testing: Jest + RNTL
   - State Management: Zustand + TanStack Query
   - Existing Harness: none / partial
   ```
   Apply any corrections the user requests.

### Phase 2: File Generation

Based on the analysis, select appropriate content from reference files.
For existing files, see Phase 3 for merge behavior.

#### Files to Generate

**Root files:**
- `CLAUDE.md` — Tech stack, commands, project structure, conventions, workflow protocol, safety rules
- `plan.md` — Work plan template
- `handoff.md` — Session handoff template

**Permission settings (Claude Code):**
- `.claude/settings.json` — allow/deny + hooks config matched to detected package manager and build tools

**Hooks (Claude Code):**
- `.claude/hooks/protect-files.sh` — Block modifications to protected files (exit 2 to block)
- `.claude/hooks/auto-format.sh` — Auto-run Prettier/ESLint after edits
- `.claude/hooks/pre-commit-check.sh` — Run typecheck + test before commits

**Rules** (selectively generated based on detected tech):
- `.claude/rules/testing.md` — Testing conventions
- `.claude/rules/styling.md` — Styling rules (RN: StyleSheet, Web: CSS modules, etc.)
- `.claude/rules/navigation.md` — Routing rules (Expo Router / Next.js App Router / React Router)
- `.claude/rules/state-management.md` — State management patterns

**Slash Commands:**
- `.claude/skills/plan/SKILL.md` — `/plan [task-name]`
- `.claude/skills/handoff/SKILL.md` — `/handoff`
- `.claude/skills/verify/SKILL.md` — `/verify`
- `.claude/skills/new-feature/SKILL.md` — `/new-feature [feature-name]`
- `.claude/skills/fix-bug/SKILL.md` — `/fix-bug [symptom]`

#### Reference Files

Read the appropriate reference file for the detected stack:

- `<this-skill-directory>/references/expo-rn.md` — React Native (Expo) project templates
- `<this-skill-directory>/references/react-web.md` — React / Next.js web project templates
- `<this-skill-directory>/references/hooks-templates.md` — Hook script templates
- `<this-skill-directory>/references/commands-templates.md` — Slash command templates

### Phase 3: Merging with Existing Files

When `.claude/` or `CLAUDE.md` already exists, respecting existing content is critical.
User-written conventions and rules carry project history and context — they take priority over templates.

#### Merge Procedure

1. **Read existing files first** — capture every single line of current content
2. **Keep all existing content intact** — only identify missing sections
3. **Present additions as proposals to the user**:
   ```
   📋 CLAUDE.md Merge Proposal:
   - [KEEP] "# My Project" title
   - [KEEP] Existing Tech Stack section (verbatim)
   - [KEEP] Existing Commands section (verbatim)
   - [KEEP] Existing Conventions section (verbatim, including "Prefer hooks over HOCs" etc.)
   - [ADD] Project Structure section (new)
   - [ADD] Workflow Protocol section (new)
   - [ADD] Automation (Hooks) section (new)
   - [ENHANCE] Add 3 items to Safety Rules
   ```
4. After user approval, **append new sections to end of existing file using Edit** — never overwrite with Write
5. Do not replace existing sections with "better versions" — if enhancement needed, add below existing items

#### Absolute Rules
- **Never overwrite existing files with Write** — always use Edit (old_string → new_string) for partial modifications
- **Never delete or rewrite existing text** — not a single character of user-written content may change
- **When merging settings.json** — keep existing allow/deny items, only add new entries to arrays

### Phase 4: Verification

After all files are generated:

1. Verify hook script permissions: `chmod +x .claude/hooks/*.sh`
2. Output summary of generated files and their roles
3. Verify settings.json JSON validity
4. Guide user on next steps:
   - "You can now start your first task with `/plan [task-name]`"
   - "Use `/handoff` at the end of your session to save handoff notes"
