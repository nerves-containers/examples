#!/bin/bash

rm /tmp/.X0-lock &>/dev/null || true

export DISPLAY=:0
export TZ=${TIMEZONE=-UTC}

##################### xorg config stuff #####################

mkdir -p /etc/X11/xorg.conf.d/

if [ ! -z "$USE_XORG_INTEL_DDX" ]
then
	cp ./xorg-intel-ddx-sna.conf /etc/X11/xorg.conf.d/20-intel.conf
fi

if [ ! -z "$USE_XORG_INTEL_MODESETTING" ]
then
	cp ./xorg-intel-modesetting-ddx.conf /etc/X11/xorg.conf.d/20-intel.conf
fi

if [ ! -z "$USE_XORG_AMDGPU" ]
then
	cp ./xorg-amdgpu.conf /etc/X11/xorg.conf.d/20-amd.conf
fi

########################## LANGUAGE #########################

if [ ! -z "$LANG" ]
then
    echo "===== LANGUAGE ===="
    echo "setting LANG to $LANG"
    # uncomment line for generating locales
    sed -i "/$LANG/s/^#//g" /etc/locale.gen
    # generate locale
    locale-gen
    # update /etc/default/locale
    update-locale LANG=$LANG LC_ALL=$LANG
    source /etc/default/locale
fi

########################## TIMEZONE #########################

# Default to UTC if no TIMEZONE env variable is set
echo "Setting time zone to ${TIMEZONE=-UTC}"
# This only works on Debian-based images
ln -snf /usr/share/zoneinfo/${TIMEZONE=-UTC} /etc/localtime && echo "${TIMEZONE=-UTC}" > /etc/timezone
dpkg-reconfigure --frontend noninteractive tzdata

############################## X ############################

echo "STARTING X"
chown -R displayuser:displayuser /home/displayuser/chromium/

# run scheduler in background
./scheduler.sh &

# this allows chromium sandbox to run, see https://github.com/balena-os/meta-balena/issues/2319
sysctl -w user.max_user_namespaces=10000

chown -R displayuser:displayuser /dev/dri

su -c "startx ./autostart.sh -- :0" displayuser
