#!/bin/sh

BIN_DIR=`dirname $0`
PROJECT_ROOT=`dirname $BIN_DIR`

PUBSPEC_FILE=$PROJECT_ROOT/app/pubspec.yaml

getGitCommit() {
  echo `git rev-parse --short HEAD`
}

getAppVersion() {
  grep "^version:" $PUBSPEC_FILE | sed -e 's/version: *//' -e 's/+.*//'
}

getBuildNumber() {
  grep "^version:" $PUBSPEC_FILE | sed -e 's/.*+//'
}

# Build number for a build: BUILD_NUMBER_OFFSET + the number of commits
# reachable from HEAD. Releases are always tagged on main and every release
# adds at least a version-bump commit, so it increases with each release
# without anything being committed back to main (branch protection rejects
# that). The offset keeps it above the old pubspec-based numbers (last one
# deployed: 1204). The web app's update prompt relies on it increasing.
BUILD_NUMBER_OFFSET=1000

getDeployBuildNumber() {
  if [ "$(git rev-parse --is-shallow-repository)" = "true" ]; then
    echo "Error: shallow git clone; the build number needs full history (actions/checkout: fetch-depth: 0)" >&2
    return 1
  fi
  COMMIT_COUNT=$(git rev-list --count HEAD) || return 1
  expr $BUILD_NUMBER_OFFSET + $COMMIT_COUNT
}

getFlutterVersion() {
  echo `flutter --version | grep "^Flutter" | sed -e 's/^Flutter \([^ ]*\).*/\1/'`
}