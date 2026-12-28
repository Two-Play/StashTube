#!/usr/bin/env bash
# Runs "pod install" for an iOS build, trying again when it fails: GitHub
# answers CocoaPods' spec downloads with "429 Too Many Requests" now and then.
# Specs already downloaded stay in ~/.cocoapods, so each try needs fewer.
#
#   tool/release/pod_install.sh [flutter build ios options, e.g. --release]
#
# POD_RETRY_WAITS: the seconds to wait before each further try.
set -u

waits=(${POD_RETRY_WAITS-30 60 120 240})
attempt=1
# --config-only generates the Flutter build settings and installs the pods,
# without building.
until flutter build ios --config-only --no-codesign "$@"; do
  if ((attempt > ${#waits[@]})); then
    echo "::error::pod install failed $attempt times."
    exit 1
  fi
  wait=${waits[attempt - 1]}
  echo "::warning::pod install failed (try $attempt), trying again in $wait s."
  sleep "$wait"
  attempt=$((attempt + 1))
done
