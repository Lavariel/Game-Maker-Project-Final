/// @description Draw Bullet Cam Effect
var gw = display_get_gui_width();
var gh = display_get_gui_height();

// ==========================================
// 1. DRAW THE DIGITAL TEAR WIPE
// ==========================================
if (state == 0) {
    // Wiping IN: Draw black from left side (0) to wipe_x
    draw_set_color(c_black);
    draw_rectangle(0, 0, wipe_x, gh, false);
    
    // Draw violent digital static/glitch on the edge of the wipe
    draw_set_color(c_white);
    for(var i = 0; i < 15; i++) {
        var glitch_y = irandom(gh); // Random height
        var glitch_h = irandom_range(5, 25); // Thickness of the glitch
        var glitch_w = irandom_range(20, 100); // Length of the glitch
        // Draw the glitch blocks slightly ahead of and behind the wipe line
        draw_rectangle(wipe_x - glitch_w, glitch_y, wipe_x + irandom(40), glitch_y + glitch_h, false);
    }
} 
else if (state == 1) {
    // Wiping OUT: Draw black from wipe_x to the right side (gw)
    draw_set_color(c_black);
    draw_rectangle(wipe_x, 0, gw, gh, false);
    
    // Draw glitch on the trailing edge as it reveals the new room
    draw_set_color(c_white);
    for(var i = 0; i < 15; i++) {
        var glitch_y = irandom(gh);
        var glitch_h = irandom_range(5, 25);
        var glitch_w = irandom_range(20, 100);
        draw_rectangle(wipe_x - irandom(40), glitch_y, wipe_x + glitch_w, glitch_y + glitch_h, false);
    }
}

// ==========================================
// 2. DRAW BULLET CAM OVERLAY (Only in the new room)
// ==========================================
if (state == 1) {
    draw_set_color(c_white);
    draw_set_alpha(0.8);
    
    // A. Bullet cams often have horizontal FOV lines (Letterboxing)
    draw_line_width(0, 40, gw, 40, 2);
    draw_line_width(0, gh - 40, gw, gh - 40, 2);
    
    // B. Security Text (Different layout from the Dome Cam)
    draw_set_halign(fa_left);
    draw_set_valign(fa_middle);
    draw_text(20, 20, "CH: 04 // BULLET_OPTIC // FEED_ACTIVE");
    
    draw_set_halign(fa_right);
    draw_text(gw - 20, 20, "LOC: ALLEY_SS");
    
    // C. Live Feed Icon (Instead of a blinking REC, it's a constant stream icon)
    if ((timer div 15) % 2 == 0) { // Fast blink
        draw_text(gw - 20, gh - 20, "LIVE >>");
    }
    
    // D. Heavy Horizontal Tracking Line (A line that slowly pans down the screen)
    var tracking_y = (current_time / 10) % gh; 
    draw_set_alpha(0.3);
    draw_rectangle(0, tracking_y, gw, tracking_y + 10, false);
    
    // E. Subtle Scanlines
    draw_set_color(c_black);
    draw_set_alpha(0.15);
    for (var i = 0; i < gh; i += 4) {
        draw_line(0, i, gw, i);
    }
    
    // Reset alpha
    draw_set_alpha(1);
}