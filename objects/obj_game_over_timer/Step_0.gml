// 1. Handle the blinking text math
blink_timer++;
if (blink_timer >= blink_interval) {
    show_text = !show_text; // Flip between true and false
    blink_timer = 0;
}

// 2. The Instant Restart
if (keyboard_check_pressed(ord("R"))) {
    // Restarts the current room exactly as it was
    room_restart(); 
}