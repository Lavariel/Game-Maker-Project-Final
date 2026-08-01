// ==========================================
// STORED WEAPON UI (BOTTOM RIGHT)
// ==========================================
var _gui_width = display_get_gui_width();
var _gui_height = display_get_gui_height();

// UI Box Settings
var _box_size = 64; 
var _padding = 32;  // Distance from the edge of the screen

var _box_x = _gui_width - _padding - _box_size;
var _box_y = _gui_height - _padding - _box_size;

// 1. Draw Transparent Background
draw_set_alpha(0.6);
draw_set_color(c_black);
draw_rectangle(_box_x, _box_y, _box_x + _box_size, _box_y + _box_size, false);

// 2. Draw Clean Outline
draw_set_alpha(1.0);
draw_set_color(c_white);
draw_rectangle(_box_x, _box_y, _box_x + _box_size, _box_y + _box_size, true);

// 3. Draw the Stored Item Sprite
if (stored_throwable != noone) {
    // Calculate the center of the UI box
    var _center_x = _box_x + (_box_size / 2);
    var _center_y = _box_y + (_box_size / 2);
    
    // Draw the stored sprite (e.g., the brick) in the middle of the box
    draw_sprite(stored_throwable, 0, _center_x, _center_y);
}