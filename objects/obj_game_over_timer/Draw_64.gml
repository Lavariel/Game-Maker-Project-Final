var _gui_w = display_get_gui_width();
var _gui_h = display_get_gui_height();

// ==========================================
// 1. THE SCREEN DIM (Dead State)
// ==========================================
draw_set_alpha(0.6); // 60% opaque
draw_set_color(c_black);
draw_rectangle(0, 0, _gui_w, _gui_h, false);
draw_set_alpha(1.0); // Always reset alpha!

// ==========================================
// 2. PROCEDURAL VHS TRACKING GLITCH
// ==========================================
// We draw a few random, semi-transparent horizontal rectangles every single 
// frame. Because it changes every frame, it looks exactly like VHS static/tearing!
draw_set_alpha(0.15);
draw_set_color(c_white);

for (var i = 0; i < 6; i++) {
    var _y1 = irandom_range(0, _gui_h);
    var _h = irandom_range(2, 12); // Random thickness of the static line
    draw_rectangle(0, _y1, _gui_w, _y1 + _h, false);
}
draw_set_alpha(1.0);

// ==========================================
// 3. THE TEXT & UI
// ==========================================
// Set the alignment to dead center
draw_set_halign(fa_center);
draw_set_valign(fa_middle);

// If you have a custom pixel font, set it here! 
// draw_set_font(fnt_retro); 

if (show_text) {
    var _text = ">> PRESS 'R' TO RESTART <<";
    
    // CHROMATIC ABERRATION TRICK: 
    // Draw the text in pure Red slightly to the left, and pure Cyan slightly to the right.
    // It creates a violent, 3D "glitch" shadow effect around the word.
    draw_set_color(c_red);
    draw_text((_gui_w / 2) - 3, _gui_h / 2, _text);
    
    draw_set_color(c_aqua);
    draw_text((_gui_w / 2) + 3, _gui_h / 2, _text);
    
    // Draw the crisp white text right in the middle
    draw_set_color(c_white);
    draw_text(_gui_w / 2, _gui_h / 2, _text);
}

// Add a classic VHS "STOP" icon in the top left corner
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_color(c_white);
draw_text(30, 30, "STOP");
draw_rectangle(30, 55, 45, 70, false); // A literal square "Stop" button icon