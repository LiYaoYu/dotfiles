#!/usr/bin/env bash

apple_logo=(
    icon=$APPLE
    icon.color=$BLUE
    icon.font="$FONT:Bold:24.0"
    # popup.background.border_color=$POPUP_BORDER_COLOR
    # popup.background.border_width=$POPUP_BACKGROUND_CORNER_WIDTH
    popup.background.color=$POPUP_BACKGROUND_COLOR
    popup.background.corner_radius=$POPUP_BACKGROUND_CORNER_RADIUS
    popup.background.shadow.drawing=on
)

apple_lock=(
    icon=$LOCK
    label="Lock"
    label.width=100
    background.corner_radius=6
    background.padding_left=8
    background.padding_right=8
    click_script="sketchybar --set apple.logo popup.drawing=off; \
        /usr/local/bin/lock"
)

apple_logout=(
    icon=$LOGOUT
    label="Logout"
    label.width=100
    background.corner_radius=6
    background.padding_left=8
    background.padding_right=8
    click_script="sketchybar --set apple.logo popup.drawing=off; \
        osascript -e 'tell app \"loginwindow\" to «event aevtrlgo»'"
)

apple_shutdown=(
    icon=$SHUTDOWN
    label="Shutdown"
    label.width=100
    background.corner_radius=6
    background.padding_left=8
    background.padding_right=8
    click_script="sketchybar --set apple.logo popup.drawing=off; \
        osascript -e 'tell app \"loginwindow\" to «event aevtrsdn»'"
)

apple_reboot=(
    icon=$REBOOT
    label="Reboot"
    label.width=100
    background.corner_radius=6
    background.padding_left=8
    background.padding_right=8
    click_script="sketchybar --set apple.logo popup.drawing=off; \
        osascript -e 'tell app \"loginwindow\" to «event aevtrrst»'"
)

sketchybar \
    --add item apple.logo left                  \
    --set apple.logo "${apple_logo[@]}"         \
                     script="$PLUGIN_DIR/apple.sh" \
    --subscribe apple.logo mouse.entered mouse.exited \
    --add item apple.lock popup.apple.logo      \
    --set apple.lock "${apple_lock[@]}"         \
                     script="$PLUGIN_DIR/apple.sh" \
    --subscribe apple.lock mouse.entered mouse.exited \
    --add item apple.logout popup.apple.logo    \
    --set apple.logout "${apple_logout[@]}"     \
                       script="$PLUGIN_DIR/apple.sh" \
    --subscribe apple.logout mouse.entered mouse.exited \
    --add item apple.shutdown popup.apple.logo  \
    --set apple.shutdown "${apple_shutdown[@]}" \
                         script="$PLUGIN_DIR/apple.sh" \
    --subscribe apple.shutdown mouse.entered mouse.exited \
    --add item apple.reboot popup.apple.logo    \
    --set apple.reboot "${apple_reboot[@]}"     \
                       script="$PLUGIN_DIR/apple.sh" \
    --subscribe apple.reboot mouse.entered mouse.exited
