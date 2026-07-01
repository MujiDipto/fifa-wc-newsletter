#!/usr/bin/env bash
# Shuts down the World Cup newsletter pipeline permanently.
# Run on the OCI server: bash terminate.sh

set -euo pipefail

echo "=== World Cup Newsletter — Shutdown ==="

# 1. Stop and disable the Python composer service
echo "[1/3] Stopping wc-composer service..."
if systemctl is-active --quiet wc-composer; then
    sudo systemctl stop wc-composer
    echo "      Stopped."
else
    echo "      Already stopped."
fi

if systemctl is-enabled --quiet wc-composer 2>/dev/null; then
    sudo systemctl disable wc-composer
    echo "      Disabled (won't restart on reboot)."
else
    echo "      Already disabled."
fi

# 2. Remove the hourly pipeline cron job
echo "[2/3] Removing cron job..."
if crontab -l 2>/dev/null | grep -q "worldcup-newsletter"; then
    crontab -l 2>/dev/null | grep -v "worldcup-newsletter" | crontab -
    echo "      Cron job removed."
else
    echo "      No matching cron job found — nothing to remove."
fi

# 3. Stop nginx (skip if you're using it for other sites)
echo "[3/3] Stopping nginx..."
read -r -p "      Stop and disable nginx? [y/N] " confirm
if [[ "${confirm,,}" == "y" ]]; then
    sudo systemctl stop nginx
    sudo systemctl disable nginx
    echo "      nginx stopped and disabled."
else
    echo "      Skipped — nginx left running."
fi

echo ""
echo "Done. The newsletter pipeline is shut down."
echo "Data is preserved in ~/fifa-wc-newsletter/worldcup.db if you need it."
