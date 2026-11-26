#!/bin/sh
set -e
install -Dm644 "$(dirname "$0")/lid.conf" /etc/systemd/logind.conf.d/lid.conf
systemctl kill -s HUP systemd-logind
echo "logind now ignores the lid."
