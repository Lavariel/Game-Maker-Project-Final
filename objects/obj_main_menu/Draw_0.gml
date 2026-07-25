// Basic alignment
draw_set_font(fnt_pixel); 
draw_set_halign(fa_center);
draw_set_valign(fa_middle);

var center_x = room_width / 2;
var center_y = room_height / 2;
var spacing = 40; // Space between words

for (var i = 0; i < array_length(menu_options); i++) {
    var text = menu_options[i];
    
    // Highlight the selected option
    if (menu_index == i) {
        draw_set_color(c_fuchsia); // Cool neon pink color!
        text = "> " + text + " <"; // Add cursors
    } else {
        draw_set_color(c_white);
    }
    
    // Draw the text
    draw_text(center_x, center_y + (i * spacing), text);
}

// Reset alignment to default
draw_set_halign(fa_left);
draw_set_color(c_white);