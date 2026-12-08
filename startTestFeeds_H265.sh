#!/bin/bash

# NOTE: To view test feeds run: ffplay -protocol_whitelist file,udp,rtp -i /tmp/video0.sdp

# Start test feeds for camera server
# NOTE: Resizes feeds to 1280x720 @ 30 fps to match the server's expected input format.
# NOTE: This particular script was written only for GIFs.
for i in {0..7}; do
    PORT=$((8000 + ((i + 1) * 100))) # Should match the ports as specified in default_config.toml
    nohup ffmpeg -re -stream_loop -1 \
        -i "media/video${i}.gif" \
        -vf "scale=1280:720:force_original_aspect_ratio=decrease,pad=1280:720:(ow-iw)/2:(oh-ih)/2,format=yuv420p" \
        -r 30 \
        -c:v libx265 \
        -b:v 1.5M -crf 20 \
        -deadline realtime -cpu-used 5 \
        -g 15 -keyint_min 15 \
        -error-resilient 1 \
        -auto-alt-ref 1 \
        -threads 2 \
        -pix_fmt yuv420p \
        -f rtp -sdp_file "/tmp/video${i}.sdp" "rtp://127.0.0.1:${PORT}?pkt_size=1200" \
        > "/tmp/video${i}-ffmpeg.log" 2>&1 &
done