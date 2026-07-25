/// @description Setup Dome Camera Transition

// State: 0 = Closing lens, 1 = Opening lens in new room
state = 0; 
target_room = noone; // We will tell it which room to go to when we spawn it

// Calculate the maximum radius needed to cover the screen
var screen_w = display_get_gui_width();
var screen_h = display_get_gui_height();
max_radius = point_distance(0, 0, screen_w, screen_h);
current_radius = max_radius;

// CCTV Effect variables
timer = 0;
static_alpha = 0; // For digital noise

// Surface for the cutout mask
surf = -1;