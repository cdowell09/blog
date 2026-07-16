#!/usr/bin/env bash
set -euo pipefail

build_dir=$(mktemp -d)
trap 'rm -rf "$build_dir"' EXIT

hugo --quiet --destination "$build_dir"
homepage="$build_dir/index.html"
styles=$(find "$build_dir" -type f -name '*.css' -exec cat {} +)

assert_contains() {
  local pattern=$1
  local message=$2

  if ! grep -Fq "$pattern" "$homepage"; then
    printf 'FAIL: %s\n' "$message" >&2
    exit 1
  fi
}

assert_contains 'name="color-scheme" content="light dark"' 'advertises both supported color schemes'
assert_contains 'prefers-color-scheme: dark' 'uses the system theme on a first visit'
assert_contains "localStorage.getItem('theme')" 'restores an explicit theme choice'
assert_contains 'data-theme-toggle' 'renders the theme control'
assert_contains "localStorage.setItem('theme', nextTheme)" 'remembers a changed theme'
assert_contains "new CustomEvent('themechange'" 'notifies theme-aware diagrams'
assert_contains "systemTheme.addEventListener('change'" 'follows live system changes without a saved choice'

post_with_diagram=$(find "$build_dir/posts" -type f -name 'index.html' -exec grep -l 'themechange.*renderDiagrams' {} + | head -n 1 || true)
if [[ -z $post_with_diagram ]]; then
  printf 'FAIL: re-renders diagrams after a theme change\n' >&2
  exit 1
fi

if [[ $styles != *':root[data-theme=dark]'* ]] || [[ $styles != *'.theme-toggle'* ]]; then
  printf 'FAIL: ships dark theme and toggle styles\n' >&2
  exit 1
fi

printf 'Dark mode acceptance check passed.\n'
