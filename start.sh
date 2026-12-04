#!/bin/sh
set -e

# Purane pid files clean karein (agar container restart ho)
rm -f /var/run/xrdp/xrdp.pid
rm -f /var/run/xrdp/xrdp-sesman.pid

# xrdp-sesman background mein start karein
/usr/sbin/xrdp-sesman --nodaemon &

# xrdp foreground mein chalayein taake container zinda rahe
exec /usr/sbin/xrdp --nodaemon
