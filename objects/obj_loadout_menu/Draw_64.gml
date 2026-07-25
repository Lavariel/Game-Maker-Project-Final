// obj_Loadout_Menu - Draw GUI Event
if (!menu_active) exit;

draw_set_alpha(0.8);
draw_set_halign(fa_left);
draw_set_valign(fa_top);

// ==========================================
// LEFT PANEL (WEAPONS)
// ==========================================
draw_set_color(col_bg);
draw_rectangle(panel_x, 0, panel_x + panel_width, panel_height, false);

draw_set_color(col_text);
draw_text(panel_x + 30, 40, "WEAPON SELECT");

for (var i = 0; i < array_length(weapon_list); i++) {
    var _key = weapon_list[i];
    
    // Fetch name if using a global struct, otherwise format the string
    var _weapon_name = global.weapons[$ _key].name; 
    var _y_pos = 120 + (i * 50); 
    
    if (i == current_selection && menu_state == 0) {
        draw_set_color(col_highlight);
        draw_text(panel_x + 30, _y_pos, "> " + _weapon_name);
    } else {
        // Dim the text if we've already locked it in and moved to the right panel
        var _text_color = (menu_state == 1 && global.player_b_weapon == _key) ? col_highlight : col_text;
        draw_set_color(_text_color);
        draw_text(panel_x + 30, _y_pos, _weapon_name);
    }
}

// ==========================================
// RIGHT PANEL (POWER-UPS)
// ==========================================
if (menu_state == 1) {
    draw_set_color(col_bg);
    draw_rectangle(panel_right_x, 0, panel_right_x + panel_width, panel_height, false);
    
    draw_set_color(col_text);
    draw_text(panel_right_x + 30, 40, "POWER-UP SELECT");
    
    for (var i = 0; i < array_length(powerup_list); i++) {
        var _key = powerup_list[i];
        
        // Replaces underscores with spaces and capitalizes for a clean display
        var _powerup_name = string_upper(string_replace_all(_key, "_", " "));
        var _y_pos = 120 + (i * 50); 
        
        if (i == current_selection) {
            draw_set_color(col_highlight);
            draw_text(panel_right_x + 30, _y_pos, "> " + _powerup_name);
        } else {
            draw_set_color(col_text);
            draw_text(panel_right_x + 30, _y_pos, _powerup_name);
        }
    }
}

draw_set_alpha(1.0);