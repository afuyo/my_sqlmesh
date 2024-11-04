#!/bin/bash

# Detect the operating system
OS="$(uname -s)"

case "$OS" in
    Linux*)
        echo "Running Linux binary..."
        ./golinters/flink -dir ./infrastructure
        ;;
    Darwin*)
        echo "This hook does not support macOS."
        exit 0
        ;;
    CYGWIN*|MINGW32*|MSYS*|MINGW*)
        echo "Running Windows binary..."
        ./golinters/flink.exe -dir ./infrastructure
        ;;
    *)
        echo "Unknown OS: $OS. Skipping hook."
        exit 0
        ;;
esac
