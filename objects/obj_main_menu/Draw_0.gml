// ==========================================
// 1. DRAW THE BIG TITLE
// ==========================================
draw_set_font(fnt_title); 
draw_set_halign(fa_left); // Aligns text to the left
draw_set_valign(fa_top);

// Draw a slight drop shadow for the title to make it pop
draw_set_color(c_black);
draw_text(menu_x + 4, title_y + 4, "[Placeholder]"); // Shadow

// Draw the actual title
draw_set_color(c_white);
draw_text(menu_x, title_y, "[Placeholder]"); 

// ==========================================
// 2. DRAW THE MENU OPTIONS
// ==========================================
draw_set_font(fnt_pixel); // Switch to the smaller font

for (var i = 0; i < array_length(menu_options); i++) {
    // Calculate the Y position for this specific menu item
    var _y = options_start_y + (i * line_spacing);
    
    // Check if this is the currently selected option
    if (i == menu_index) {
        draw_set_color(color_selected);
        // Add a classic cursor bracket to the selected item
        draw_text(menu_x, _y, "> " + menu_options[i]); 
    } else {
        draw_set_color(color_unselected);
        // Add spacing so unselected items align with the "> " prefix
        draw_text(menu_x, _y, "  " + menu_options[i]); 
    }
}