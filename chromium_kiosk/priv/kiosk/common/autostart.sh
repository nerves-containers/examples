#!/bin/bash

export DBUS_SYSTEM_BUS_ADDRESS=unix:path=/host/run/dbus/system_bus_socket
echo "autostart.sh ..."

xset s off
xset -dpms
xset s noblank

if [ ! -z ${DISABLE_SCREEN} ] && [ "$DISABLE_SCREEN" -eq "1" ]
then
    echo "Turning screen off and sleeping, bye!"
    /usr/src/app/scheduler/screen_off.sh
    sleep infinity
fi

cp i3.cfg.tpl i3.cfg

connectedOutputs=$(xrandr | grep " connected" | sed -e "s/\([A-Z0-9]\+\) connected.*/\1/")
i=1

echo "=============="
echo "available outputs"
echo "$connectedOutputs"
echo "=============="

echo "-------------------------------"

for display in $connectedOutputs
do
    echo "==========="
    echo "$display is output $i"

    output_mode=""
    output_rate=""
    output_pos=""

    # get edid info
    info=$(python3 ./edid/get-edid.py $display)
    if [ $? -eq 0 ]; then
        manufacturer=$(echo $info | jq -r ".manufacturer")
        manufacturer_id=$(echo $info | jq -r ".manufacturer_id")
        name=$(echo $info | jq -r ".name")
        serial=$(echo $info | jq -r ".serial")

        output_mode="OUTPUT_MODE_${manufacturer_id}_${serial}"
        output_rate="OUTPUT_RATE_${manufacturer_id}_${serial}"
        output_pos="OUTPUT_POS_${manufacturer_id}_${serial}"
        output_rotate="OUTPUT_ROTATION_${manufacturer_id}_${serial}"

        echo "got edid information from display"
        echo "$manufacturer (id=$manufacturer_id): $name (serial=$serial)"
    else
        echo "failed to get edid info for $display $i"

        output_mode="OUTPUT_MODE_$i"
        output_rate="OUTPUT_RATE_$i"
        output_pos="OUTPUT_POS_$i"
        output_rotate="OUTPUT_ROTATION_$i"
    fi

    # Sanitize variables by removing all whitespace
    output_mode="${output_mode//[[:space:]]/}"
    output_rate="${output_rate//[[:space:]]/}"
    output_pos="${output_pos//[[:space:]]/}"
    output_rotate="${output_rotate//[[:space:]]/}"

    if [ ! -z "${!output_mode}" ]
    then
        echo "output mode ($output_mode) = ${!output_mode}"
        xrandr --output $display --mode "${!output_mode}"
    else
        echo "output mode ($output_mode) not set!"
    fi

    if [ ! -z "${!output_mode}" ]
    then
        echo "output mode ($output_rate) = ${!output_rate}"
        xrandr --output $display --rate "${!output_rate}"
    else
        echo "output mode ($output_rate) not set!"
    fi

    if [ ! -z "${!output_pos}" ]
    then
        echo "output mode ($output_pos) = ${!output_pos}"
        xrandr --output $display --pos "${!output_pos}"
    else
        echo "output pos ($output_pos) is not set!"
        if [ ! $i -eq 1 ]
        then
            xrandr --output $display --auto --right-of $last
        fi
    fi

    if [ ! -z "${!output_rotate}" ]
    then
        echo "output rotation ($output_rotate) = ${!output_rotate}"
        xrandr --output $display --rotate "${!output_rotate}"
    else
        echo "output rotation ($output_rotate) not set!"
        xrandr --output $display --rotate normal
    fi

    echo "workspace $i output $display" >> ./i3.cfg
    echo "for_window [class=\"^chromium-$i$\"] move workspace number $i" >> ./i3.cfg

    i=$(( $i + 1 ))
    last=$display
done

echo "-------------------------------"

################################################

echo "exec /usr/src/app/start-browsers.sh" >> ./i3.cfg

while ! ping -c 1 -W 1 1.1.1.1; do
    echo "Waiting for 1.1.1.1 - network interface might be down..."
    sleep 1
done

until $(curl --output /dev/null --silent --fail --head https://anubis.steffend.me); do
    echo "Waiting for internet to be reachable..."
    sleep 5
done

echo "Internet is reachable. Waiting 5 seconds."
sleep 5

i3 -c ./i3.cfg
