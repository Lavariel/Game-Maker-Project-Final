/// @description Transition Logic

timer++;

if (state == 0) {
    // 1. Wipe in from the left
    wipe_x += wipe_speed;
    
    // Once the screen is fully covered, switch rooms!
    if (wipe_x >= display_get_gui_width() + 50) {
        wipe_x = 0; // Reset wipe_x for the reveal
        room_goto(target_room);
        state = 1; // Switch to reveal state
    }
} 
else if (state == 1) {
    // 2. Wipe away to the right
    wipe_x += wipe_speed;
    
    // Once the wipe has fully left the screen, destroy the object
    if (wipe_x >= display_get_gui_width() + 50) {
        instance_destroy();
    }
}