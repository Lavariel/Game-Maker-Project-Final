// ==========================================
// 1. MENU OVERLAY LOCKOUT
// ==========================================
// If the options menu is open, exit this code immediately. 
// This freezes the main menu in the background so it doesn't read your inputs!
if (instance_exists(obj_options_menu)) {
    exit; 
}

// ==========================================
// 2. MAIN MENU NAVIGATION
// ==========================================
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

// ==========================================
// 3. SELECTION LOGIC
// ==========================================
if (keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_space)) {
    switch (menu_index) {
        case 0: // PLAY
            room_goto_next(); // Or room_goto(rm_level_1);
            break;
            
        case 1: // OPTIONS
            // Spawn our new CCTV BIOS Menu!
            // We use -9999 depth to ensure it draws on top of anything else in the room.
            instance_create_depth(0, 0, -9999, obj_options_menu);
            break;
            
        case 2: // QUIT
            game_end();
            break;
    }
}