#!/bin/bash

# Enable cron logging
mkdir -p /var/log
touch /var/log/cron.log
echo "cron.* /var/log/cron.log" > /etc/rsyslog.d/50-cron.conf
service rsyslog start

# Clear all crontabs at startup
echo "Clearing all crontabs..."
crontab -r -u root 2>/dev/null || true
crontab -r -u displayuser 2>/dev/null || true

if [ ! -z ${DISABLE_SCREEN} ] && [ "$DISABLE_SCREEN" -eq "1" ]
then
    echo "Scheduler not starting, as DISABLE_SCREEN is set!"
    exit
fi

if [ ! -z ${ENABLE_SCREEN_TIMER} ] && [ "$ENABLE_SCREEN_TIMER" -eq "1" ]
then
    on=${SCREEN_ON:-0 8 * * *}
    off=${SCREEN_OFF:-0 23 * * *}
    echo "setting crontab (ON: $on, OFF: $off)"
    (crontab -l -u displayuser 2>/dev/null;echo "$on /usr/src/app/scheduler/screen_on.sh") | crontab -u displayuser -
    (crontab -l -u displayuser 2>/dev/null;echo "$off /usr/src/app/scheduler/screen_off.sh") | crontab -u displayuser -

    echo "Starting cron: $TIMEZONE (TZ: $TZ)"
    cat /etc/default/timezone

    # Get current timestamp
    current_time=$(date +%s)
    
    # Get last trigger times for ON and OFF cron expressions
    last_on=$(python3 /usr/src/app/cron_eval.py "$on")
    last_off=$(python3 /usr/src/app/cron_eval.py "$off")
    
    echo "Current time: $(date -d @$current_time)"
    echo "Last ON trigger: $(date -d @$last_on)"
    echo "Last OFF trigger: $(date -d @$last_off)"

    # Determine screen state based on which trigger was most recent
    if [ $last_on -gt $last_off ]; then
        echo "Last ON trigger was more recent than OFF trigger, turning screen ON"
        su displayuser /usr/src/app/scheduler/screen_on.sh
    else
        echo "Last OFF trigger was more recent than ON trigger, turning screen OFF"
        su displayuser /usr/src/app/scheduler/screen_off.sh
    fi

    service cron start
fi
