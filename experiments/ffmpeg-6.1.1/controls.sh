#!/bin/sh
set -eu
unset DYLD_INSERT_LIBRARIES XEVT_LOG
for codec in h264 hevc; do
 ./ffmpeg -hide_banner -nostdin -y -f lavfi -i testsrc2=size=1280x720:rate=30 -frames:v 30 -an -c:v "${codec}_videotoolbox" -allow_sw 0 "normal-$codec.mp4" >"normal-$codec.log" 2>&1
 ./ffprobe -v error -count_frames -show_entries stream=nb_read_frames,codec_name,avg_frame_rate "normal-$codec.mp4" >"normal-$codec.count"
 grep -q '^nb_read_frames=30$' "normal-$codec.count"
done
if XEVT_NO_ENC=1 ./ffmpeg -hide_banner -nostdin -y -f lavfi -i testsrc2=size=1280x720:rate=30 -frames:v 2 -an -c:v h264_videotoolbox -allow_sw 1 -f null - >disabled.log 2>&1; then exit 2; fi
grep 'cannot create compression session' disabled.log
