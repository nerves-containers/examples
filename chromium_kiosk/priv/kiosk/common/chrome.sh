#!/bin/bash

export CHROME_DEVEL_SANDBOX=/usr/lib/chromium/chrome-sandbox

while true;
do chromium \
	--new-window \
	--disable-dev-shm-usage \
	--class=$3 \
	--user-data-dir=$2 \
	--start-fullscreen \
	--no-first-run \
	--no-default-browser-check \
	--disable-plugins-discovery \
	--disable-preconnect \
	--disable-translate \
	--dns-prefetch-disable \
	--disable-hang-monitor \
	--disable-session-crashed-bubble \
	--disable-infobars \
	--disable-save-password-bubble \
	--enable-offline-auto-reload \
	--enable-smooth-scrolling \
	--force-gpu-rasterization \
	--ignore-gpu-blacklist \
	--remote-debugging-port=$1 \
	--allow-running-insecure-content \
	--autoplay-policy=no-user-gesture-required \
	--no-user-gesture-required \
	--disable-site-isolation-trials \
	--test-type \
	--app=$4;
done


# --disable-site-isolation-trials needed for https://bugs.chromium.org/p/chromium/issues/detail?id=1050351
# --test-type needed for hiding warning about disabling site isolation
