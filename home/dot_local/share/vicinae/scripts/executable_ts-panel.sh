#!/bin/bash
# @vicinae.schemaVersion 1
# @vicinae.title Tailscale Panel
# @vicinae.mode silent
# @vicinae.packageName Tailscale
# @vicinae.icon 🔒
# @vicinae.keywords ["ts", "tailscale", "vpn"]

"$HOME/.local/bin/shell-msg" panel-toggle davemhammer/tailscale:manager
