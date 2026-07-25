/// @description Draw Dome Camera Effect
var gw = display_get_gui_width();
var gh = display_get_gui_height();
var cx = gw / 2;
var cy = gh / 2;

// ==========================================
// 1. DRAW THE LENS MASK (The Black Cutout)
// ==========================================
if (current_radius < max_radius) {
    // Recreate surface if it was lost from memory
    if (!surface_exists(surf)) {
        surf = surface_create(gw, gh);
    }
    
    surface_set_target(surf);
    draw_clear(c_black); // Fill screen with black
    
    // Cut a transparent hole out of the black surface
    gpu_set_blendmode(bm_subtract);
    draw_circle(cx, cy, current_radius, false);
    gpu_set_blendmode(bm_normal);
    
    surface_reset_target();
    
    // Draw the actual surface to the screen
    draw_surface(surf, 0, 0);
}

// ==========================================
// 2. DRAW CCTV OVERLAY (Only in the new room)
// ==========================================
if (state == 1) {
    // A. Draw Subtle Scanlines
    draw_set_color(c_black);
    draw_set_alpha(0.15);
    for (var i = 0; i < gh; i += 4) {
        draw_line(0, i, gw, i);
    }
    
    // B. Draw Blinking "REC" Indicator
    draw_set_alpha(1);
    if ((timer div 30) % 2 == 0) { // Blinks every half second
        draw_set_color(c_red);
        draw_circle(40, 40, 8, false);
    }
    draw_set_color(c_white);
    draw_set_halign(fa_left);
    draw_set_valign(fa_middle);
    draw_text(60, 40, "REC - DOME CAM 02");
    
    // C. Draw Timestamp / Location Code
    draw_set_halign(fa_right);
    draw_text(gw - 40, 40, "SYS_TIME: " + string(current_time) + " // SECTOR_B");
    
    // D. Draw Dome Camera Viewfinder Brackets
    draw_set_color(c_white);
    var margin = 20;
    var len = 60; // Length of the bracket lines
    
    // Top Left
    draw_line_width(margin, margin, margin + len, margin, 3);
    draw_line_width(margin, margin, margin, margin + len, 3);
    // Top Right
    draw_line_width(gw - margin, margin, gw - margin - len, margin, 3);
    draw_line_width(gw - margin, margin, gw - margin, margin + len, 3);
    // Bottom Left
    draw_line_width(margin, gh - margin, margin + len, gh - margin, 3);
    draw_line_width(margin, gh - margin, margin, gh - margin - len, 3);
    // Bottom Right
    draw_line_width(gw - margin, gh - margin, gw - margin - len, gh - margin, 3);
    draw_line_width(gw - margin, gh - margin, gw - margin, gh - margin - len, 3);
}

// ==========================================
// 3. DRAW DIGITAL NOISE / STATIC
// ==========================================
if (static_alpha > 0) {
    draw_set_alpha(static_alpha);
    draw_set_color(c_white);
    // Draw 100 random horizontal static lines
    for (var i = 0; i < 100; i++) {
        var sx = irandom(gw);
        var sy = irandom(gh);
        draw_line_width(sx, sy, sx + irandom_range(20, 80), sy, irandom_range(1, 3));
    }
    draw_set_alpha(1); // Reset alpha
}