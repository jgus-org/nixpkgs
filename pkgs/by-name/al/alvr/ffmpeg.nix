{
  fetchpatch2,
  lib,
  ffmpeg_6,
  alvr,
}:

(ffmpeg_6.override {
  version = "6.0";
  hash = "sha256-RVbgsafIbeUUNXmUbDQ03ZN42oaUo0njqROo7KOQgv0=";

  withHardcodedTables = false;

  withHtmlDoc = false;
  withManPages = false;
  withPodDoc = false;
  withTxtDoc = false;
  withDocumentation = false;
}).overrideAttrs
  (old: {
    # apply our own ffmpeg patches, but skip texinfo-7.1.patch as it does not apply to 6.0.
    # apply upstream patches for ALVR as well.
    patches =
      (lib.filter (p: !(lib.hasSuffix "texinfo-7.1.patch" (baseNameOf (toString p)))) old.patches)
      ++ [
        # FFmpeg 6.0 predates the SVT-AV1 3.0 and 4.0 encoder API changes. Both patches are
        # guarded by SVT_AV1_CHECK_VERSION, so they stay inert against older SVT-AV1.
        (fetchpatch2 {
          name = "unbreak-svt-av1-3.0.0.patch";
          url = "https://git.ffmpeg.org/gitweb/ffmpeg.git/patch/d1ed5c06e3edc5f2b5f3664c80121fa55b0baa95";
          hash = "sha256-2NVkIhQVS1UQJVYuDdeH+ZvWYKVbtwW9Myu5gx7JnbA=";
        })
        (fetchpatch2 {
          name = "svt-av1-4.0.0-compat.patch";
          url = "https://git.ffmpeg.org/gitweb/ffmpeg.git/patch/a5d4c398b411a00ac09d8fe3b66117222323844c";
          hash = "sha256-peIXXU5+5DRQc3Xdpz5V+xIN7Vohs0Dlal6mHiMryXc=";
        })
        (alvr.src + "/alvr/xtask/patches/0001-Add-AV_VAAPI_DRIVER_QUIRK_HEVC_ENCODER_ALIGN_64_16-f.patch")
        (alvr.src + "/alvr/xtask/patches/0001-av1-encode-backport.patch")
        (alvr.src + "/alvr/xtask/patches/0001-clip-constants-used-with-shift-instr.patch")
        (alvr.src + "/alvr/xtask/patches/0001-guid-conftest.patch")
        (alvr.src + "/alvr/xtask/patches/0001-lavu-hwcontext_vulkan-Fix-importing-RGBx-frames-to-C.patch")
        (alvr.src + "/alvr/xtask/patches/0001-update-rc-modes.patch")
        (alvr.src + "/alvr/xtask/patches/0001-vaapi_encode-Add-filler_data-option.patch")
        (alvr.src + "/alvr/xtask/patches/0001-vaapi_encode-Allow-to-dynamically-change-bitrate-and.patch")
        (alvr.src + "/alvr/xtask/patches/0001-vaapi_encode-Enable-global-header.patch")
        (alvr.src + "/alvr/xtask/patches/0001-vaapi_encode_h265-Set-vui_parameters_present_flag.patch")
      ];

    doCheck = false;
  })
