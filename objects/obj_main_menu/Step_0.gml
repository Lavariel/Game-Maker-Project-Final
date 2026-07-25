// Navigation Inputs
var move = 0;
if (keyboard_check_pressed(vk_down) || keyboard_check_pressed(ord("S"))) move = 1;
if (keyboard_check_pressed(vk_up) || keyboard_check_pressed(ord("W"))) move = -1;

if (move != 0) {
    menu_index += move;
    
    // Loop the menu (if you go past the bottom, jump to top)
    var array_size = array_length(menu_options);
    if (menu_index < 0) menu_index = array_size - 1;
    if (menu_index >= array_size) menu_index = 0;
}

// Selection
if (keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_space)) {
    switch (menu_index) {
        case 0: // PLAY
            room_goto_next(); // Or room_goto(rm_level_1);
            break;
        case 1: // OPTIONS
            show_debug_message("Options menu not built yet!");
            break;
        case 2: // QUIT
            game_end();
            break;
    }
}