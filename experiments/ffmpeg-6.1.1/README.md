# FFmpeg 6.1.1 with explicit XeGfx encoder selection

This experiment changes FFmpeg on Intel macOS. It leaves the installed driver, IOGVA registry and boot configuration unchanged. It is separate from the shell launcher in PR #52. The patch against FFmpeg is provided under LGPL-2.1-or-later.

## Build

Use an Intel Mac with Command Line Tools and a trusted XeGfx installation at /Library/GPUBundles/nvmtl-xe/libnmxvt.dylib. From this directory run

```sh
curl -fLO https://ffmpeg.org/releases/ffmpeg-6.1.1.tar.xz
sh build.sh
```

The script verifies the archive, applies xegfx.patch and builds a minimal FFmpeg and FFprobe in a fresh directory. It does not install them. Run the following inside the resulting ffmpeg-6.1.1 directory.

```sh
unset DYLD_INSERT_LIBRARIES
for codec in h264 hevc; do
  for sw in 0 1; do
    out="$codec-$sw.mov"
    XEVT_LOG=1 ./ffmpeg -loglevel verbose -f lavfi -i testsrc2=size=1280x720:rate=30 -frames:v 30 -c:v "${codec}_videotoolbox" -allow_sw "$sw" "$out" || exit 1
    ./ffmpeg -xerror -hwaccel none -c:v "$codec" -i "$out" -fps_mode passthrough -progress "$out.progress" -f null - || exit 1
    grep '^frame=' "$out.progress" | tail -1
  done
done
```

Check both verified session messages, XeGfx picture counts of 1 and 30, and all 30 decoded frames. A zero exit code alone missed a broken HEVC file in the stock control. The commands above are a portable smoke test. The recorded short tests used a generated H.264 I_PCM pattern and an independent local H.264 clip, with a separate stock 6.1.1 software decoder.

## Behavior and limits

The patch calls NMXVT_Register before compression, requests the same explicit encoder ID for headers and frames and checks the returned ID. It sets ExpectedFrameRate before encoding. For H.264 low delay it applies and reads back the low-delay property on the verified XeGfx session. This avoids the -12902 seen when requesting low delay at selection time on this T14.

This build defaults to strict XeGfx selection even with -allow_sw 1. Missing XeGfx can therefore fail rather than fall back. Use -xegfx 0 for stock selection in a fresh process. No global loader variables are needed. This is a limited test build for trusted inputs, not a general FFmpeg distribution.

## Recorded results

Tiger Lake i5-1145G7, macOS 15.8.5, FFmpeg 6.1.1. In results.txt the columns are case, encode exit, decode exit, verified session count, XeGfx picture counts, decoded frame count and pass flag. The final digit in each name is allow_sw. The long cases used testsrc2 at 1080p60 for 3600 frames at 8 Mb/s. The 300-frame H.264 case also used -flags +low_delay -realtime 1 -bf 0. timestamps.txt records presentation timing. controls.sh is an additional MP4 and missing-encoder check to run from the build directory. api.c is a separate session identity probe.

The low-delay test does not measure end-to-end latency. UHD/macOS 26, Screen Sharing, sleep/wake, other applications and 10-bit profiles remain untested.
