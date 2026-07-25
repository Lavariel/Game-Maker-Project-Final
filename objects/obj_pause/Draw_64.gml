if (paused) {
    // 1. Draw a dark translucent overlay over the screen
    draw_set_alpha(0.6);
    draw_set_color(c_black);
    draw_rectangle(0, 0, display_get_gui_width(), display_get_gui_height(), false);
    draw_set_alpha(1.0); // Reset transparency

    // 2. Setup text alignment
	draw_set_font(fnt_pixel);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    
    var center_x = display_get_gui_width() / 2;
    var center_y = display_get_gui_height() / 2;
    var spacing = 40;
    
    // Draw "PAUSED" title
    draw_set_color(c_aqua); // Neon blue
    draw_text(center_x, center_y - 80, "PAUSED");

    // 3. Draw the options
    for (var i = 0; i < array_length(pause_options); i++) {
        var text = pause_options[i];
        
        if (pause_index == i) {
            draw_set_color(c_fuchsia);
            text = "> " + text + " <";
        } else {
            draw_set_color(c_white);
        }
        
        draw_text(center_x, center_y + (i * spacing), text);
    }
    
    // Reset alignment
    draw_set_halign(fa_left);
    draw_set_color(c_white);
}