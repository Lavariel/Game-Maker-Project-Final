// 1. Get Inputs
var _up = keyboard_check_pressed(vk_up) || keyboard_check_pressed(ord("W"));
var _down = keyboard_check_pressed(vk_down) || keyboard_check_pressed(ord("S"));
var _left = keyboard_check_pressed(vk_left) || keyboard_check_pressed(ord("A"));
var _right = keyboard_check_pressed(vk_right) || keyboard_check_pressed(ord("D"));
var _confirm = keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_space);
var _back = keyboard_check_pressed(vk_escape);

// ==========================================
// STATE 0: MAIN MENU
// ==========================================
if (menu_state == 0) {
    // Move Cursor
    if (_up) cursor_index--;
    if (_down) cursor_index++;
    
    // Wrap around
    if (cursor_index < 0) cursor_index = array_length(menu_items) - 1;
    if (cursor_index >= array_length(menu_items)) cursor_index = 0;
    
    // Quick-Toggles with Left/Right arrows
    if (cursor_index == 1) { // Display Mode
        if (_right) window_mode = (window_mode + 1) % 3;
        if (_left) window_mode = (window_mode + 2) % 3;
    }
    if (cursor_index == 2) { // V-Sync
        if (_left || _right) vsync_enabled = !vsync_enabled;
    }
    
    // Execute Selections
    if (_confirm) {
        switch (cursor_index) {
            case 0: // Open Resolution Overlay
                menu_state = 1; 
                res_cursor_index = current_res_index;
                break;
                
            case 1: // Cycle Window Mode on Confirm
                window_mode = (window_mode + 1) % 3;
                break;
                
            case 2: // Toggle V-Sync on Confirm
                vsync_enabled = !vsync_enabled;
                break;
                
            case 3: // APPLY SYSTEM SETTINGS
                var _res = resolutions[current_res_index];
                
                // Set Internal Render Resolution
                surface_resize(application_surface, _res[0], _res[1]);
                display_reset(0, vsync_enabled); // Apply V-Sync
                
                // Apply Display Mode
                if (window_mode == 0) { // Windowed
                    window_set_fullscreen(false);
                    window_set_showborder(true);
                    window_set_size(_res[0], _res[1]);
                } else if (window_mode == 1) { // Fullscreen
                    window_set_fullscreen(true);
                } else if (window_mode == 2) { // Borderless
                    window_set_fullscreen(false);
                    window_set_showborder(false);
                    window_set_size(display_get_width(), display_get_height());
                    window_set_position(0, 0);
                }
                
                // Center the window (helps when swapping back to Windowed)
                if (window_mode == 0) alarm[0] = 1; // Needs a 1-frame delay to center correctly
                
                // Exit Menu
                instance_destroy(); 
                break;
        }
    }
} 
// ==========================================
// STATE 1: RESOLUTION OVERLAY LIST
// ==========================================
else if (menu_state == 1) {
    if (_up) res_cursor_index--;
    if (_down) res_cursor_index++;
    
    if (res_cursor_index < 0) res_cursor_index = array_length(resolutions) - 1;
    if (res_cursor_index >= array_length(resolutions)) res_cursor_index = 0;
    
    if (_confirm) {
        current_res_index = res_cursor_index; // Save choice
        menu_state = 0; // Return to main menu
    }
    
    if (_back) {
        menu_state = 0; // Cancel and return
    }
}