#!/bin/bash
# -*- coding: utf-8, tab-width: 2 -*-


function verify_demo () {
  export LANG{,UAGE}=en_US.UTF-8  # make error messages search engine-friendly
  set -o errexit -o pipefail
  trap 'echo T: "Failed at $BASH_SOURCE line $LINENO: $BASH_COMMAND" >&2' ERR

  local TEST_NAME="$(basename -- "$1" .sh)"
  local TEST_LOGF="tmp.$TEST_NAME.actual.log"
  local VDO="$(ghciu --print-funcs-dir)/vdo.sh"
  VDO_TEE_LOG="$TEST_LOGF" "$VDO" "$@"
  local TEST_WANT="tmp.$TEST_NAME.expected.log"
  local WANT_SED='/^ +echo /{s!^ +echo \x27?!!;s!\x27$!!;p};s!^ +#= !!p'
  sed -nre "$WANT_SED" -- "$1" >"$TEST_WANT"
  diff --report-identical-files --unified=9009009 -- "$TEST_WANT" "$TEST_LOGF"
  rm -- "$TEST_LOGF" "$TEST_WANT"
}




verify_demo "$@"; exit $?
