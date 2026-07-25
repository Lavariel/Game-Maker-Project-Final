if (level_cleared == true) {
    // Set the text alignment to the center
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    
    // Draw the text directly in the middle of the screen
    var screen_x = display_get_gui_width() / 2;
    var screen_y = display_get_gui_height() / 2;
    
    draw_text(screen_x, screen_y, "TARGETS ELIMINATED.");
    draw_text(screen_x, screen_y + 20, "Proceed to the next level.");
}

// Align text to the top-left
draw_set_halign(fa_left);
draw_set_valign(fa_top);

// Draw the Score
draw_text(20, 20, "SCORE: " + string(global.player_score));

// Only draw the combo if we actually have one!
if (global.combo > 0) {
    draw_text(20, 40, "COMBO x" + string(global.combo));
    
    // Draw a shrinking Combo Bar
    // Math: (current timer / max timer) gives us a percentage from 1.0 to 0.0
    var bar_width = 100 * (global.combo_timer / global.combo_timer_max);
    
    // draw_rectangle(x1, y1, x2, y2, outline)
    draw_rectangle(20, 60, 20 + bar_width, 70, false);
}

// ==========================================
// DRAW THE DASH COOLDOWN BAR
// ==========================================

// 1. Figure out which player is currently in the room
var p = noone;

if (instance_exists(obj_player_topdown)) {
    p = obj_player_topdown;
} 
else if (instance_exists(obj_CharB)) { 
    p = obj_CharB;
}

// 2. If we found a player, draw the bar using their data!
if (p != noone) {
    
    // Calculate percentage (0.0 to 1.0) for the CURRENTLY charging roll
    var dash_percent = (p.dash_cooldown_max - p.dash_cooldown_timer) / p.dash_cooldown_max;
    
    // UI positioning
    var total_bar_w = 150; // Total width of the entire UI element
    var bar_h = 15;        // Height of the bar
    var bar_x = 20;        // 20 pixels from the left
    var bar_y = display_get_gui_height() - 40; // 40 pixels from the bottom
    
    // Get the player's roll data (Fail-safe to 1 if the variable doesn't exist yet on obj_player_topdown)
    // Pull the exact max_rolls we just calculated in the Step Event
	var _max_rolls = p.max_rolls;
    var _rolls_left = p[$ "rolls_left"] ?? (dash_percent >= 1 ? 1 : 0);
    
    // Calculate the width of each individual charge block (with a 5 pixel gap between them)
    var gap = 5;
    var single_bar_w = (total_bar_w - (gap * (_max_rolls - 1))) / _max_rolls;
    
    // Draw the "DASH" Text once above the bars
    draw_set_color(c_white);
    draw_set_halign(fa_left);
    draw_set_valign(fa_bottom);
    draw_text(bar_x, bar_y - 5, "DASH");
    
    // 3. Loop through and draw a segment for every max roll
    for (var i = 0; i < _max_rolls; i++) {
        
        // Calculate where this specific bar should be drawn on the X axis
        var current_x = bar_x + (i * (single_bar_w + gap));
        
        // A. Draw the empty background
        draw_set_color(c_dkgray);
        draw_rectangle(current_x, bar_y, current_x + single_bar_w, bar_y + bar_h, false);
        
        // B. Draw the fill based on the charge state
        if (i < _rolls_left) {
            // This charge is fully ready
            draw_set_color(c_aqua);
            draw_rectangle(current_x, bar_y, current_x + single_bar_w, bar_y + bar_h, false);
        } 
        else if (i == _rolls_left) {
            // This charge is currently cooling down, draw it partially filled
            draw_set_color(c_red);
            draw_rectangle(current_x, bar_y, current_x + (single_bar_w * dash_percent), bar_y + bar_h, false);
        }
        // (If i > _rolls_left, it remains empty dark gray)
        
        // C. Draw an outline for this individual block
        draw_set_color(c_white);
        draw_rectangle(current_x, bar_y, current_x + single_bar_w, bar_y + bar_h, true);
    }
}