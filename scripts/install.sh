#!/usr/bin/env bash

set -euo pipefail

repoRoot=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
managedSkillsRoot="$repoRoot/.agents/skills"
lockFile="$repoRoot/skills-lock.json"
targetRoots=(
  "$HOME/.agents/skills"
  "$HOME/.claude/skills"
)

shopt -s nullglob
skillFiles=("$repoRoot"/*/SKILL.md)

# Capture the exit status before touching policy files or global links.
if ! verifiedNames=$(node "$repoRoot/scripts/verify-skills.mjs"); then
  echo "Inspect $lockFile and the downloaded skills. To restore reviewed versions, run:" >&2
  echo "npx --yes skills@1.10.1 experimental_install --frozen-lockfile" >&2
  exit 1
fi
while IFS= read -r skillName; do
  [[ -n $skillName ]] && skillFiles+=("$managedSkillsRoot/$skillName/SKILL.md")
done <<< "$verifiedNames"

if ((${#skillFiles[@]} == 0)); then
  echo "No skills found in $repoRoot" >&2
  exit 1
fi

skillDirs=()
skillNames=()

for skillFile in "${skillFiles[@]}"; do
  skillDir=${skillFile%/SKILL.md}
  skillName=${skillDir##*/}

  for existingSkillName in "${skillNames[@]}"; do
    if [[ $existingSkillName == "$skillName" ]]; then
      echo "Duplicate skill name: $skillName" >&2
      exit 1
    fi
  done

  skillNames+=("$skillName")
  skillDirs+=("$skillDir")
done

# Reapply local invocation settings after Skills CLI restores or updates downloads.
node "$repoRoot/scripts/apply-skill-policy.mjs"

isCurrentSkill() {
  local candidateName=$1

  for skillName in "${skillNames[@]}"; do
    if [[ $skillName == "$candidateName" ]]; then
      return 0
    fi
  done

  return 1
}

conflicts=0

for targetRoot in "${targetRoots[@]}"; do
  mkdir -p "$targetRoot"

  existingTargets=("$targetRoot"/*)
  for existingTarget in "${existingTargets[@]}"; do
    if [[ ! -L $existingTarget ]]; then
      continue
    fi

    existingSource=$(readlink "$existingTarget")
    existingName=${existingTarget##*/}

    if [[ $existingSource == "$repoRoot/"* ]] && ! isCurrentSkill "$existingName"; then
      rm "$existingTarget"
    fi
  done

  for index in "${!skillNames[@]}"; do
    skillName=${skillNames[$index]}
    skillDir=${skillDirs[$index]}
    target="$targetRoot/$skillName"

    if [[ -L $target ]]; then
      ln -sfn "$skillDir" "$target"
    elif [[ -e $target ]]; then
      echo "Refusing to replace non-symlink: $target" >&2
      conflicts=1
    else
      ln -s "$skillDir" "$target"
    fi
  done
done

if ((conflicts)); then
  exit 1
fi

echo "Linked ${#skillNames[@]} skills for shared agents (including Codex) and Claude Code."
