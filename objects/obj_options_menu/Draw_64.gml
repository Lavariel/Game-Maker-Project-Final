// Setup terminal font
draw_set_font(fnt_pixel); // Replace with your monospace font name
draw_set_halign(fa_left);
draw_set_valign(fa_top);

var _base_x = 100;
var _base_y = 100;
var _line_spacing = 50;

// 1. Draw Background
draw_set_color(cctv_bg);
draw_rectangle(0, 0, display_get_gui_width(), display_get_gui_height(), false);

// 2. Draw BIOS Header
draw_set_color(cctv_green);
draw_text(_base_x, _base_y - 60, "GLASS CITY SECURE-OS v1.0.4 // DISPLAY CONFIGURATION");
draw_text(_base_x, _base_y - 40, "====================================================");

// 3. Draw Main Menu Items
for (var i = 0; i < array_length(menu_items); i++) {
    var _y = _base_y + (i * _line_spacing);
    
    // Blinking cursor logic
    var _prefix = "  ";
    if (cursor_index == i && menu_state == 0) {
        if ((current_time % 600) < 300) _prefix = "> "; // Blinks every 300ms
    }
    
    // Draw the option name
    draw_text(_base_x, _y, _prefix + menu_items[i]);
    
    // Draw the variables next to them
    var _val_x = _base_x + 350; 
    
    if (i == 0) { // Resolution
        draw_text(_val_x, _y, "[" + resolutions[current_res_index][2] + "]");
    } 
    else if (i == 1) { // Display Mode Checkboxes
        var _chk_win = (window_mode == 0) ? "[X] WIN" : "[ ] WIN";
        var _chk_fs  = (window_mode == 1) ? "[X] FULL" : "[ ] FULL";
        var _chk_bd  = (window_mode == 2) ? "[X] BORDERLESS" : "[ ] BORDERLESS";
        
        draw_text(_val_x, _y, _chk_win + "   " + _chk_fs + "   " + _chk_bd);
    } 
    else if (i == 2) { // V-Sync
        var _vs_str = vsync_enabled ? "[X] ENABLED" : "[ ] DISABLED";
        draw_text(_val_x, _y, _vs_str);
    }
}

// 4. Draw Resolution Overlay (If state == 1)
if (menu_state == 1) {
    var _box_x = _base_x + 330;
    var _box_y = _base_y - 10;
    
    // Overlay Dark Background
    draw_set_color(c_black);
    draw_set_alpha(0.9);
    draw_rectangle(_box_x, _box_y, _box_x + 320, _box_y + 180, false);
    draw_set_alpha(1.0);
    
    // Overlay Glowing Border
    draw_set_color(cctv_green);
    draw_rectangle(_box_x, _box_y, _box_x + 320, _box_y + 180, true);
    
    // Draw inside list
    for (var j = 0; j < array_length(resolutions); j++) {
        var _res_y = _box_y + (j * 30) + 15;
        var _res_prefix = "  ";
        
        if (res_cursor_index == j) _res_prefix = "> ";
        
        draw_text(_box_x + 20, _res_y, _res_prefix + resolutions[j][2]);
    }
}

// 5. Cheap & Effective Scanline Overlay Filter
draw_set_alpha(0.05); // Very faint
draw_set_color(c_black);
for(var s = 0; s < display_get_gui_height(); s += 4) {
    draw_line(0, s, display_get_gui_width(), s);
}
draw_set_alpha(1.0); // Reset alpha