# SPDX-FileCopyrightText: 2026 robotnix contributors
# SPDX-License-Identifier: MIT

{ config, lib, ... }:
lib.mkIf (config.androidVersion == 17) {
  source.dirs = {
    "system/core".patches = [
      ./platform_system_core_permissions.patch
    ];

    "build/make".patches = [
      ./0001-Readonly-source-fix.patch
    ];

    "external/avb".patches = [
      ./avbtool-set-perms.patch
    ];

    # Avoid a Soong panic on cc prebuilts whose module is not a cc Module
    # (seen with Android 17 rust prebuilts; from robotnix PR #391).
    "build/soong".patches = [
      ./0001-soong-rust-prebuilt-panic.patch
    ];
  };

  # In https://android.googlesource.com/platform/build/+/322b51b245bc70bcbbd5538d40dd47c45565b67f,
  # AOSP switched over to using Soong for otatools.zip.
  otatoolsOutPath = "$ANDROID_HOST_OUT/obj/ETC/otatools-packagelinux_glibc_x86_64_intermediates/otatools-packagelinux_glibc_x86_64";
}
