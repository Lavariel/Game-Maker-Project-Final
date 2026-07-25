/// @description Setup Bullet Camera Transition

// State: 0 = Wiping screen to black, 1 = Revealing new room
state = 0; 
target_room = noone; 

var screen_w = display_get_gui_width();

wipe_x = 0; // The X coordinate of our wipe
wipe_speed = screen_w * 0.08; // Moves 8% of the screen per frame (very fast!)

timer = 0;
surf = -1;