#!/bin/sh
# run-smoke.sh - run tests/smoke-rootfs.sh in a throwaway Alpine container
# Needs Docker. On an x86 host Docker must be able to run arm64 images
# (qemu/binfmt); on Apple Silicon or an arm64 Linux host it runs natively.
# ALPINE_ARCH=armhf tests the 32-bit system, which needs QEMU everywhere.
set -eu
REPO_DIR=$(cd "$(dirname "$0")/.." && pwd)
. "$REPO_DIR/build.conf"
case "$ALPINE_ARCH" in
	aarch64) platform="--platform linux/arm64" ;;
	armhf) platform="--platform linux/arm/v6 -e QEMU_CPU=arm1176" ;;
	*) echo "no smoke test for $ALPINE_ARCH" >&2; exit 2 ;;
esac
# shellcheck disable=SC2086  # several arguments
exec docker run --rm $platform -e ALPINE_ARCH="$ALPINE_ARCH" -e M17_APK_REPO="$M17_APK_REPO" \
	-v "$REPO_DIR":/repo:ro \
	"alpine:${ALPINE_VERSION}" sh /repo/tests/smoke-rootfs.sh
