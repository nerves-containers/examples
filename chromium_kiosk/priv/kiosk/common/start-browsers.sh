#!/bin/bash

export GOOGLE_API_KEY="no"
export GOOGLE_DEFAULT_CLIENT_ID="no"
export GOOGLE_DEFAULT_CLIENT_SECRET="no"
export DBUS_SYSTEM_BUS_ADDRESS=unix:path=/host/run/dbus/system_bus_socket

connectedOutputs=$(xrandr | grep " connected" | sed -e "s/\([A-Z0-9]\+\) connected.*/\1/")
i=1

# Declare associative array to track seen serial numbers
declare -A seen_serials

for display in $connectedOutputs
do
    echo "======================"
    echo "starting chrome instance $i"

    info=$(python3 ./edid/get-edid.py $display)
    if [ $? -eq 0 ]; then
        manufacturer=$(echo $info | jq -r ".manufacturer")
        manufacturer_id=$(echo $info | jq -r ".manufacturer_id")
        name=$(echo $info | jq -r ".name")
        serial=$(echo $info | jq -r ".serial")

        olddir="/home/displayuser/chromium/chrome-$i"
        datadir="/home/displayuser/chromium/chrome-$manufacturer_id-$serial"
        url_screen="URL_${manufacturer_id}_${serial}"

        # Check if we've seen this serial before
        if [ "${seen_serials[$serial]}" ]; then
            # Replace dashes with underscores in display name
            display_name=${display//-/_}
            # Append display name to URL variable to handle duplicate serials
            url_screen="URL_${manufacturer_id}_${serial}_${display_name}"
            # Also append display to datadir to keep data separate
            datadir="${datadir}_${display_name}"
        fi
        # Record that we've seen this serial
        seen_serials[$serial]=1

        if [ -d $olddir ]; then
            echo "migrating old data dir"
            rm -rf $datadir
            mv $olddir $datadir
        fi

        echo "on display $display ($manufacturer, $name, $serial)"
    else
        echo "failed to get edid info for $display $i"
        datadir="/home/displayuser/chromium/chrome-$i"
        url_screen="URL_$i"
    fi

    # Sanitize url_screen by removing all whitespace
    url_screen="${url_screen//[[:space:]]/}"

    if [ ! -z "$SHARE_DATA" ]
    then
        # allows all screens to use the same chrome datadir
        datadir="/home/displayuser/chromium/shared"
    fi

    if [ ! -z "$CHROMIUM_FLAGS_APPEND" ]
    then
        flags=$CHROMIUM_FLAGS_APPEND
    else
        flags=""
    fi

    url=${!url_screen:-${URL:-https://example.com}}
    echo "with data directory $datadir"
    echo "debug port $(( 9221 + $i ))"

    echo "you can change the displayed url with the env var: $url_screen"

    # export CHROME_DEVEL_SANDBOX=/usr/bin/chrome_sandbox

    target="node ./chrome-wrapper/index.js --remote-debugging-port $(( 9221 + $i )) \
        --data-dir $datadir \
        --class chromium-$i \
        --url $url \
        --executable $(which chromium) \
        --flags=$flags"

    echo "starting wrapper with command"
    echo $target

    #echo "messaging workspace $i"

    $target &

    i=$(( $i + 1 ))
done

# hide mouse pointer
unclutter &
