#!/bin/bash

# Run this script in WSL. To verify the processes are running (WSL): ps aux | grep '[f]fmpeg'
# To view test feeds run: ffplay -protocol_whitelist file,udp,rtp -i /tmp/video0.sdp
# To stop test feeds, run: killall ffmpeg
# To view in Basestation, run chrome with: "C:\Program Files\Google\Chrome\Application\chrome.exe" --disable-features=WebRtcHideLocalIpsWithMdns
# (Only Chrome natively supports H265)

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
        -preset ultrafast \
        -tune zerolatency \
        -b:v 1.5M \
        -x265-params "keyint=15:min-keyint=15:scenecut=0:bframes=0:repeat-headers=1" \
        -threads 2 \
        -pix_fmt yuv420p \
        -an \
        -f rtp -sdp_file "/tmp/video${i}.sdp" "rtp://127.0.0.1:${PORT}?pkt_size=1200" \
        > "/tmp/video${i}-ffmpeg.log" 2>&1 &
done