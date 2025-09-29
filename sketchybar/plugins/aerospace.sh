#!/usr/bin/env bash

MONITOR_CNT=$(aerospace list-monitors | wc -l | xargs)
BUILTIN_CNT=$(aerospace list-monitors --format "%{monitor-name}" | grep -i "built-in\|retina" | wc -l | xargs)

if [[ $MONITOR_CNT -eq 1 ]]; then
    if [[ $BUILTIN_CNT -eq 1 ]]; then
        AEROSPACE_OUTER_TOP_GAPS='10'
    else
        AEROSPACE_OUTER_TOP_GAPS='48'
    fi
else
    if [[ $BUILTIN_CNT -eq 1 ]]; then
        AEROSPACE_OUTER_TOP_GAPS='[{ monitor.main = 10 }, 10]'
    else
        AEROSPACE_OUTER_TOP_GAPS='48'
    fi
fi

sed -i "" "/outer\.top/s/=\([ ]*\)[^ ].*/=\1$AEROSPACE_OUTER_TOP_GAPS/" /Users/yaoyu/.config/aerospace/aerospace.toml

aerospace reload-config
