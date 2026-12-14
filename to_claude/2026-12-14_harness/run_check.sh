#!/usr/bin/env bash
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
PACK="$HOME/workspace/research/osaru_skillpack/おさる式全SNS投稿作成AIAgentTeamSkillパック"
declare -A SKILL=( [x]=sns-x-writer [youtube]=sns-youtube-writer [shorts]=sns-shorts-writer [instagram]=sns-instagram-writer [threads]=sns-threads-writer [substack]=sns-substack-writer [facebook]=sns-facebook-writer )
declare -A CHECK=( [x]=x_check.py [youtube]=yt_check.py [shorts]=shorts_check.py [instagram]=ig_check.py [threads]=threads_check.py [substack]=substack_check.py [facebook]=facebook_check.py )
usage(){ echo "使い方: ./run_check.sh --selftest|--setup|<x|youtube|shorts|instagram|threads|substack|facebook> <本文.md>|<媒体> --selfcheck|<媒体> --find"; exit 2; }
[ $# -ge 1 ] || usage
if [ "$1" = "--selftest" ]; then
  fail=0
  for m in x youtube shorts instagram threads substack facebook; do
    d="$PACK/${SKILL[$m]}/scripts"
    echo "== $m find_knowledge --selftest"; python3 "$d/find_knowledge.py" --selftest || fail=1
    echo "== $m ${CHECK[$m]} --selftest"; python3 "$d/${CHECK[$m]}" --selftest || fail=1
  done
  exit $fail
fi
if [ "$1" = "--setup" ]; then
  fail=0
  for m in x youtube shorts instagram threads substack facebook; do
    echo "== $m setup_check"; python3 "$PACK/${SKILL[$m]}/scripts/setup_check.py" --start "$HERE" || fail=1
  done
  exit $fail
fi
m="$1"; [ -n "${SKILL[$m]:-}" ] || usage
d="$PACK/${SKILL[$m]}/scripts"
[ $# -ge 2 ] || usage
if [ "$2" = "--selfcheck" ]; then exec python3 "$d/selfcheck.py"; fi
if [ "$2" = "--find" ]; then exec python3 "$d/find_knowledge.py" --start "$HERE"; fi
exec python3 "$d/${CHECK[$m]}" "$2"
