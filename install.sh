
#!/bin/bash

set -e

echo "Mini Record Player V2.0 Installer"

# Only run on a 64-bit Raspberry Pi
if [[ "$(uname -m)" != "aarch64" ]] || \
   ! grep -aq "Raspberry Pi" /proc/device-tree/model; then
    echo "This installer requires a 64-bit Raspberry Pi."
    exit 1
fi

# Run as a normal user
if [[ "$EUID" -eq 0 ]]; then
    echo "Run this script without sudo."
    exit 1
fi

case "${1:-}" in

    hardware)

        # Install basic dependencies
        sudo apt update
        sudo apt install -y git curl alsa-utils i2c-tools

        # Download WM8960 drivers
        cd "$HOME"

        if [ ! -d WM8960-Audio-HAT ]; then
            git clone https://github.com/waveshare/WM8960-Audio-HAT.git
        fi

        # Install WM8960 drivers
        cd WM8960-Audio-HAT
        sudo chmod +x install.sh
        sudo ./install.sh

        echo "Hardware installation finished."
        echo "Reboot using: sudo reboot"
        ;;

    software)

        # Verify that the audio HAT is detected
        if ! aplay -l | grep -q wm8960soundcard; then
            echo "WM8960 not detected. Check the driver installation."
            exit 1
        fi

        # Install PipeWire
        sudo apt install -y pipewire pipewire-pulse wireplumber

        # Enable audio services
        systemctl --user enable --now pipewire pipewire-pulse wireplumber

        # Enable headless operation
        sudo loginctl enable-linger "$USER"

        # Download Spotify Soloist
        mkdir -p "$HOME/soloist"
        cd "$HOME/soloist"

        curl -fL -o soloist.tar.gz \
            https://soloist-builds.spotifycdn.com/soloist_release_arm64.tar.gz

        tar -xzf soloist.tar.gz

        # Install Spotify Soloist
        sudo install -m 755 soloist /usr/local/bin/soloist

        soloist --version

        echo "Software installation finished."
        echo "Configure your API key using: soloist setup-api-key"
        ;;

    *)

        echo "Usage:"
        echo "  bash install.sh hardware"
        echo "  bash install.sh software"
        ;;

esac
