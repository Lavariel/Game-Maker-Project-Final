/// @description Draw Two-Speed Doors

// 1. Draw the Elevator Floor First (so it's under the player and doors)
draw_sprite_ext(spr_elevator_floor, 0, x, y, 1, 1, image_angle, c_white, 1);

// Optional: If you want to handle the player drawing inside the elevator cleanly 
// without messing with depth, you can manually draw the player here when locked.

// 2. Define the slide direction
// If the doors slide to the RIGHT relative to the elevator's front, we add 90 degrees.
// (Change this to - 90 if you want them to slide left!)
var _slide_dir = image_angle + 90; 

// 3. Draw the Slow Panel (Hoistway / Outer Door)
// It only moves 50% of the max_slide distance.
var _slow_dist = open_amount * (max_slide * 0.5);
var _slow_x = x + lengthdir_x(_slow_dist, _slide_dir);
var _slow_y = y + lengthdir_y(_slow_dist, _slide_dir);
draw_sprite_ext(spr_door_panel_slow, 0, _slow_x, _slow_y, 1, 1, image_angle, c_white, 1);

// 4. Draw the Fast Panel (Car / Inner Door)
// It moves 100% of the max_slide distance, neatly stacking perfectly over the slow panel.
var _fast_dist = open_amount * max_slide;
var _fast_x = x + lengthdir_x(_fast_dist, _slide_dir);
var _fast_y = y + lengthdir_y(_fast_dist, _slide_dir);
draw_sprite_ext(spr_door_panel_fast, 0, _fast_x, _fast_y, 1, 1, image_angle, c_white, 1);

// 5. Draw the Front Frame / Walls of the elevator covering the door tracks
draw_sprite_ext(spr_elevator_frame, 0, x, y, 1, 1, image_angle, c_white, 1);