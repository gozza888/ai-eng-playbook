#!/usr/bin/env bash
# sync-agent-rules.sh
# Copies the canonical AGENTS.md to all agent-specific config locations.
# Run from the project root after updating AGENTS.md.
#
# Usage: ./scripts/sync-agent-rules.sh
#        OR: bash eng-playbook/scripts/sync-agent-rules.sh (from parent dir)

set -euo pipefail

# Find AGENTS.md — the single source of truth
SOURCE=""
if [ -f "AGENTS.md" ]; then
  SOURCE="AGENTS.md"
elif [ -f "../eng-playbook/AGENTS.md" ]; then
  SOURCE="../eng-playbook/AGENTS.md"
else
  echo "Error: Cannot find AGENTS.md in current directory or ../eng-playbook/"
  echo "Run this script from the project root, with AGENTS.md present."
  exit 1
fi

echo "Source: $SOURCE"

# 1. .claude/CLAUDE.md — append agent rules after the project-specific section
#    (Skip if CLAUDE.md has custom content — don't overwrite)
if [ ! -f ".claude/CLAUDE.md" ]; then
  mkdir -p .claude
  cp "$SOURCE" .claude/CLAUDE.md
  echo "  Created .claude/CLAUDE.md"
else
  echo "  Skipped .claude/CLAUDE.md (already exists — update manually)"
fi

# 2. .cursorrules
cp "$SOURCE" .cursorrules
echo "  Updated .cursorrules"

# 3. .github/copilot-instructions.md
mkdir -p .github
cp "$SOURCE" .github/copilot-instructions.md
echo "  Updated .github/copilot-instructions.md"

# 4. AGENTS.md at project root (for generic agents)
if [ "$SOURCE" != "AGENTS.md" ]; then
  cp "$SOURCE" AGENTS.md
  echo "  Updated AGENTS.md"
else
  echo "  Skipped AGENTS.md (already the source)"
fi

echo ""
echo "Done. Agent rules synced from: $SOURCE"
echo ""
echo "Note: .claude/CLAUDE.md is NOT overwritten if it already exists."
echo "      It should contain project-specific rules that reference AGENTS.md."
echo "      Update it manually if the base rules have changed."
