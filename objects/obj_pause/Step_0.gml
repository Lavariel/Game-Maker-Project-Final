// Toggle Pause
if (keyboard_check_pressed(vk_escape)) {
    paused = !paused; // Flip between true and false
    
    if (paused) {
        // Freeze everything EXCEPT this pause object
        instance_deactivate_all(true); 
    } else {
        // Unfreeze everything
        instance_activate_all();
    }
}

// If paused, handle menu navigation
if (paused) {
    var move = 0;
    if (keyboard_check_pressed(vk_down) || keyboard_check_pressed(ord("S"))) move = 1;
    if (keyboard_check_pressed(vk_up) || keyboard_check_pressed(ord("W"))) move = -1;

    if (move != 0) {
        pause_index += move;
        var array_size = array_length(pause_options);
        if (pause_index < 0) pause_index = array_size - 1;
        if (pause_index >= array_size) pause_index = 0;
    }

    // Selection
    if (keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_space)) {
        switch (pause_index) {
            case 0: // RESUME
                paused = false;
                instance_activate_all();
                break;
            case 1: // RESTART LEVEL
                paused = false;
                instance_activate_all();
                room_restart();
                break;
            case 2: // MAIN MENU
                paused = false;
                instance_activate_all();
                room_goto(rm_menu); 
                break;
        }
    }
}