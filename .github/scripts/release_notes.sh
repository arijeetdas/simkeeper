#!/usr/bin/env bash
# Creates or updates the GitHub release for the version in pubspec.yaml.
# Called by .github/workflows/release.yml; needs GH_TOKEN, GITHUB_REPOSITORY,
# DRAFT and PRERELEASE in the environment (SUPPORT_URL is optional).
#
# The notes are built from fixed sections (header, downloads, install,
# requirements, verify, developer note), the version's CHANGELOG.md section,
# and a "Changes" section with the commits. On a rerun for the same version
# everything is rebuilt fresh except "Changes", where only the commits added
# since the last run are appended.
set -euo pipefail
git fetch --tags --force

FULL_VERSION=$(grep -E '^version:' pubspec.yaml | sed -E 's/version:[[:space:]]*//')
VERSION=${FULL_VERSION%%+*}
BUILD=${FULL_VERSION#*+}
[ "$BUILD" = "$FULL_VERSION" ] && BUILD="1"
TAG="v$VERSION"
TITLE="SIMKeeper v$VERSION"
REPO="$GITHUB_REPOSITORY"
URL="https://github.com/$REPO"
HEAD=$(git rev-parse HEAD)
TODAY=$(date -u +%Y-%m-%d)
SUPPORT_URL="${SUPPORT_URL:-}"
echo "Version $VERSION (build $BUILD) → tag $TAG at ${HEAD:0:7}"

# ------------------------------------------------------------------ pieces

# The "## [VERSION]" section of CHANGELOG.md, without its heading.
changelog() {
  [ -f CHANGELOG.md ] || return 0
  awk -v v="$VERSION" '
    index($0, "## [" v "]") == 1 { on = 1; next }
    on && index($0, "## [") == 1 { exit }
    on { print }
  ' CHANGELOG.md | sed -e '/./,$!d'
}

# Drops leading and trailing blank lines.
trim_blank() {
  awk 'NF { for (; blanks > 0; blanks--) print ""; print; seen = 1; next }
       seen { blanks++ }'
}

# Commits as a bullet list (no merge commits), newest first.
commits() {
  git log --no-merges --pretty='- %s ([`%h`]('"$URL"'/commit/%H))' "$1" | head -200
}

# GitHub's own release notes for TAG at HEAD, optionally since $1.
# (NOTES_TAG lets an update ask for "since TAG" using a tag name that
# doesn't exist yet, aimed at the latest commit.)
generated() {
  local args=(-f "tag_name=${NOTES_TAG:-$TAG}" -f "target_commitish=$HEAD")
  if [ -n "${1:-}" ]; then args+=(-f "previous_tag_name=$1"); fi
  gh api "repos/$REPO/releases/generate-notes" "${args[@]}" -q .body || true
}

header() {
  cat <<EOF
<div align="center">

<img src="https://raw.githubusercontent.com/$REPO/main/docs/images/app_icon_rounded.png" width="96" height="96" alt="SIMKeeper icon" />

## 🎉 SIMKeeper v$VERSION

**Every SIM, broadband line and recharge for your whole family, in one private app.**
No account · No internet · No tracking 🔒

🏷️ Version **$VERSION** · 🔢 Build **$BUILD** · 📅 $TODAY

</div>

---

EOF
}

whats_new() {
  local section
  section=$(changelog)
  echo "## ✨ What's new in $VERSION"
  echo
  if [ -n "$section" ]; then
    # The changelog's own headings sit one level below this section.
    echo "$section" | sed -E 's/^### /#### /'
  else
    echo "_No CHANGELOG.md entry for $VERSION yet._"
  fi
  echo
}

downloads() {
  cat <<EOF
## 📥 Downloads

| File | What it's for |
|---|---|
| \`SIMKeeper-v$VERSION-arm64-v8a.apk\` | ✅ **Most Android phones.** 64-bit, smallest download |
| \`SIMKeeper-v$VERSION-Universal.apk\` | 🤷 Any Android phone: pick this if you're not sure |
| \`SIMKeeper-v$VERSION-armeabi-v7a.apk\` | 🕰️ Older 32-bit Android phones |
| \`SIMKeeper-v$VERSION-x86_64.apk\` | 🧪 Emulators and x86 devices |
| \`SIMKeeper-v$VERSION-PlayStore.aab\` | 🏪 App bundle for the Google Play Console (not for installing directly) |
| \`SIMKeeper-v$VERSION-iOS.ipa\` | 🍎 iPhone and iPad. **Unsigned**: sign it before installing |
| \`SHA256SUMS-android.txt\` · \`SHA256SUMS-ios.txt\` | 🔐 Checksums to verify your download |

> 💡 Files appear under **Assets** below once they're uploaded.

## 📲 How to install

**🤖 Android**
1. Download the APK for your phone (usually \`arm64-v8a\`).
2. Open it and allow installing from your browser or file manager when Android asks.
3. Tap **Install**. Updating over an earlier version keeps all your data. 💾

**🍎 iOS**
The IPA isn't signed. Sign and install it with your own Apple ID using a sideloading tool (such as AltStore or Sideloadly), or build it yourself from the source in Xcode.

## 📋 Requirements

| | |
|---|---|
| 🤖 Android | 7.0 (API 24) or newer |
| 🍎 iOS | 15.0 or newer |
| 🌐 Internet | Not needed, ever. Everything stays on your phone |

<details>
<summary>🔐 <b>Verify your download</b></summary>

Compare the file's SHA-256 with the checksum file:

\`\`\`bash
sha256sum -c SHA256SUMS-android.txt --ignore-missing      # Linux / macOS (shasum -a 256 -c)
\`\`\`
\`\`\`powershell
Get-FileHash .\\SIMKeeper-v$VERSION-arm64-v8a.apk -Algorithm SHA256   # Windows
\`\`\`

</details>

EOF
}

footer() {
  cat <<EOF
---

## 💙 A note from the developer

Hi, I'm **Arijeet Das**, the developer of SIMKeeper. I built it because keeping track of every SIM, recharge and bill for a whole family shouldn't need a spreadsheet, and it definitely shouldn't need your data to leave your phone.

If SIMKeeper makes your life a little easier, here's how you can help it grow:

- ⭐ **Star the repository** on [GitHub]($URL) so more people can find it
- 🐛 **Report bugs or suggest ideas** in [Issues]($URL/issues)
- 📣 **Share it** with friends and family who juggle too many SIMs
EOF
  if [ -n "$SUPPORT_URL" ]; then
    echo "- ☕ **Support development** at $SUPPORT_URL"
  fi
  cat <<EOF

Thank you for trying SIMKeeper! 🙏

— **Arijeet Das**
EOF
}

# The Changes section sits between markers so later runs can append to it.
CHANGES_START="<!-- simkeeper:changes:start -->"
CHANGES_END="<!-- simkeeper:changes:end -->"

assemble() { # $1 = file with the inner Changes content
  header
  whats_new
  downloads
  echo "$CHANGES_START"
  echo "## 🛠️ Changes"
  echo
  trim_blank < "$1"
  echo
  echo "$CHANGES_END"
  echo
  footer
}

# ------------------------------------------------------------------ release

if gh release view "$TAG" --repo "$REPO" >/dev/null 2>&1; then
  # ---- update the existing release
  OLD=$(git rev-list -n 1 "$TAG")
  gh release view "$TAG" --repo "$REPO" --json body -q .body > old.md
  # Keep everything already inside the Changes section.
  awk -v s="$CHANGES_START" -v e="$CHANGES_END" '
    index($0, e) == 1 { on = 0 }
    on && !/^## 🛠️ Changes$/ { print }
    index($0, s) == 1 { on = 1 }
  ' old.md | trim_blank > changes.md
  if ! grep -qF "$CHANGES_START" old.md; then
    # Notes from the earlier layout: keep what followed the changelog
    # (or the whole old body) so no history is lost.
    if grep -qF "<!-- changelog:end -->" old.md; then
      sed '1,/<!-- changelog:end -->/d' old.md | trim_blank > changes.md
    else
      trim_blank < old.md > changes.md
    fi
  fi

  if [ "$OLD" = "$HEAD" ]; then
    echo "::notice::$TAG already points at the latest commit; the notes are refreshed with no new changes."
  else
    COUNT=$(git rev-list --no-merges --count "$OLD..$HEAD")
    {
      echo
      echo "### 🔄 Update · $TODAY"
      echo
      echo "<details>"
      echo "<summary>📜 $COUNT new commit$([ "$COUNT" = 1 ] || echo s)</summary>"
      echo
      commits "$OLD..$HEAD"
      echo
      echo "</details>"
      PRS=$(NOTES_TAG="$TAG-next-${GITHUB_RUN_ID:-0}" generated "$TAG" | grep -E '^\* ' || true)
      if [ -n "$PRS" ]; then
        echo
        echo "**Pull requests**"
        echo
        echo "$PRS"
      fi
      echo
      echo "🔍 **Compare:** $URL/compare/${OLD:0:12}...${HEAD:0:12}"
    } >> changes.md
  fi
  assemble changes.md > notes.md

  if [ "$OLD" != "$HEAD" ]; then
    git tag -f "$TAG" "$HEAD"
    git push -f origin "refs/tags/$TAG"
  fi
  FLAGS=(--title "$TITLE" --notes-file notes.md)
  if [ "${PRERELEASE:-false}" = "true" ]; then FLAGS+=(--prerelease); fi
  gh release edit "$TAG" --repo "$REPO" "${FLAGS[@]}"
  echo "Updated $TITLE"
else
  # ---- create a new release
  PREV=$(git tag --list 'v*' --sort=-v:refname --merged "$HEAD" | grep -vx "$TAG" | head -1 || true)
  if [ -n "$PREV" ]; then RANGE="$PREV..$HEAD"; else RANGE="$HEAD"; fi
  COUNT=$(git rev-list --no-merges --count $RANGE)
  {
    echo "<details>"
    if [ -n "$PREV" ]; then
      echo "<summary>📜 $COUNT commit$([ "$COUNT" = 1 ] || echo s) since $PREV</summary>"
    else
      echo "<summary>📜 $COUNT commit$([ "$COUNT" = 1 ] || echo s)</summary>"
    fi
    echo
    commits "$RANGE"
    echo
    echo "</details>"
    echo
    # GitHub's notes: merged pull requests, new contributors, full changelog.
    generated "$PREV" | sed -E 's/^## /### /'
    echo
  } > changes.md
  assemble changes.md > notes.md

  # Point the tag at the latest commit (also if it was made by hand).
  git tag -f "$TAG" "$HEAD"
  git push -f origin "refs/tags/$TAG"
  FLAGS=(--title "$TITLE" --notes-file notes.md --verify-tag)
  if [ "${DRAFT:-false}" = "true" ]; then FLAGS+=(--draft); fi
  if [ "${PRERELEASE:-false}" = "true" ]; then FLAGS+=(--prerelease); fi
  gh release create "$TAG" --repo "$REPO" "${FLAGS[@]}"
  echo "Created $TITLE"
fi

echo "----- release notes -----"
cat notes.md
if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then
  cat notes.md >> "$GITHUB_STEP_SUMMARY"
fi
