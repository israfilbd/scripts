#!/bin/bash

rm -rf .repo/local_manifests/

# Rom source repo
repo init --depth=1 -u https://github.com/DerpFest-AOSP/android_manifest.git -b 17 --git-lfs
echo "=================="
echo "Repo init success"
echo "=================="

# Clone local_manifests repository
git clone -b derp-17 https://github.com/ij-project/local_manifests .repo/local_manifests
echo "============================"
echo "Local manifest clone success"
echo "============================"

# Sync the repositories
repo sync -c --no-clone-bundle --no-tags --optimized-fetch --prune --force-sync -j$(nproc)
echo "============================"

# Export
echo "======= Export Done ======"

# Decompress prebuilt compressed GMS APEXes for Linux 4.9 compatibility
if [ -d "vendor/pixel/gms" ]; then
    find vendor/pixel/gms -type f -name "*.apex" -print0 2>/dev/null | while IFS= read -r -d '' f; do
        if unzip -l "$f" 2>/dev/null | grep -q "original_apex"; then
            echo "[RMX1901] Decompressing $f..."
            unzip -p "$f" original_apex > "${f}.tmp" && mv "${f}.tmp" "$f"
        fi
    done
fi

# UDFPS & Mic Fix
echo ">>> Cherry picking..." && cd frameworks/base && git fetch https://github.com/ij-project/frameworks_base && (git cherry-pick df727e5 || git cherry-pick --skip) && cd ../..
echo "======= Cherry picking Done ======"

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
m derp
