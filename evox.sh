#!/bin/bash

rm -rf .repo/local_manifests/

# Rom source repo
repo init --depth=1 -u https://github.com/Evolution-X/manifest -b cnb --git-lfs
echo "=================="
echo "Repo init success"
echo "=================="

# Clone local_manifests repository
git clone -b evox-17 https://github.com/ij-project/local_manifests .repo/local_manifests
echo "============================"
echo "Local manifest clone success"
echo "============================"

# Sync the repositories
repo sync -c -j$(nproc) --force-sync --no-clone-bundle --no-tags
echo "============================"

# UDFPS & Mic Fix
echo ">>> Cherry picking..." && cd frameworks/base && git fetch https://github.com/ij-project/frameworks_base && (git cherry-pick df727e5 || git cherry-pick --skip) && cd ../..
echo "======= Cherry picking Done ======"

# Export
echo "======= Export Done ======"

# Set up build environment
. build/envsetup.sh
echo "====== Envsetup Done ======="

# Lunch
lunch lineage_RMX1901-cp2a-user
echo "============="

# Make cleaninstall
make installclean
echo "============="

# Build rom
m evolution
