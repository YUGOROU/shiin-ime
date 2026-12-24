#!/bin/bash
set -e

UDID="$1"
ACTION="$2"

if [ "$ACTION" = "start" ]; then
    mkdir -p /tmp/recording
    nohup xcrun simctl io "$UDID" recordVideo --codec=h264 /tmp/recording/demo.mov > /tmp/recording/record.log 2>&1 &
    RECORD_PID=$!
    echo "RECORD_PID=$RECORD_PID" >> "$GITHUB_ENV"
    sleep 5
    echo "Recording started (PID: $RECORD_PID)"
    cat /tmp/recording/record.log
elif [ "$ACTION" = "stop" ]; then
    pkill -INT -f "simctl io.*recordVideo" || true
    sleep 5
    ls -la /tmp/recording/
    cat /tmp/recording/record.log
fi
