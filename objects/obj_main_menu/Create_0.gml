// --- EXISTING MENU OPTIONS ---
menu_options = ["PLAY", "OPTIONS", "QUIT"];
menu_index = 0; // 0 = PLAY, 1 = OPTIONS, 2 = QUIT

// --- VISUAL SETTINGS (Tweak these!) ---
menu_x = 100;           // Distance from the left side of the screen
title_y = 100;          // Distance from the top for the "GLASS CITY" title
options_start_y = 300;  // Where the first menu option ("PLAY") starts
line_spacing = 60;      // Pixel gap between each menu option

// Colors (You can use standard c_white or make custom RGB colors)
color_unselected = c_white;
color_selected = make_color_rgb(255, 50, 100); // A punchy Neo-Noir Pink/Red