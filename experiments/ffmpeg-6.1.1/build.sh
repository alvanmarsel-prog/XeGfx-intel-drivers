#!/bin/sh
set -eu
cd "$(dirname "$0")"
dir="$(mktemp -d "$PWD/build.XXXXXX")"
echo "Building in $dir"
echo '8684f4b00f94b85461884c3719382f1261f0d9eb3d59640a1f4ac0873616f968  ffmpeg-6.1.1.tar.xz' | shasum -a 256 -c -
tar -xf ffmpeg-6.1.1.tar.xz -C "$dir"
cd "$dir/ffmpeg-6.1.1"
patch -p1 < ../../xegfx.patch
./configure --disable-x86asm --disable-doc --disable-network --disable-ffplay --disable-everything --enable-ffmpeg --enable-ffprobe --enable-videotoolbox --enable-encoder=h264_videotoolbox,hevc_videotoolbox,wrapped_avframe,aac --enable-decoder=h264,hevc,aac,wrapped_avframe,rawvideo --enable-demuxer=h264,hevc,mov,rawvideo --enable-parser=h264,hevc,aac --enable-muxer=mov,mp4,null --enable-protocol=file,pipe --enable-filter=scale,format,testsrc2,aresample --enable-indev=lavfi --disable-debug
make -j6
