#!/usr/bin/env bash
set -euo pipefail

DEVICE="${1:-/dev/vdb}"
MOUNT_POINT="${2:-/data}"
SUBDIR="${3:-index}"
OWNER="${4:-ubuntu:ubuntu}"

sudo mkdir -p "$MOUNT_POINT"

if ! sudo blkid "$DEVICE" >/dev/null 2>&1; then
  sudo mkfs.ext4 "$DEVICE"
fi

if ! mountpoint -q "$MOUNT_POINT"; then
  sudo mount "$DEVICE" "$MOUNT_POINT"
fi

sudo mkdir -p "$MOUNT_POINT/$SUBDIR"
sudo chown -R "$OWNER" "$MOUNT_POINT/$SUBDIR"