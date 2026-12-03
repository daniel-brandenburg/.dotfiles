#!/usr/bin/env fish

function dspeak -d "Print UTC time and if it is in deepseek peek pricing window"
    set -l utc (date -u '+%H:%M:%S')
    set -l mins (math (date -u +%H) \* 60 + (date -u +%M))

    set -l in_window 0
    if test $mins -ge 60 -a $mins -lt 240
        set in_window 1
    else if test $mins -ge 360 -a $mins -lt 600
        set in_window 1
    end

    echo "PEAK: (01:00-04:00 / 06:00-10:00 UTC)"
    echo "UTC time: $utc"
    if test $in_window -eq 1
        echo "PEAK "
        return 0
    end

    echo "OFFPEAK"
    return 1

end
