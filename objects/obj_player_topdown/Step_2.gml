// 1. Get the camera data
var cam = view_camera[0];
var cam_w = camera_get_view_width(cam);
var cam_h = camera_get_view_height(cam);

// 2. Calculate the target position
// We find a point between the player and the mouse cursor. 
// 0.2 means the camera stretches 20% of the way toward your mouse. 
// (Increase to 0.3 or 0.4 if you want to see further away!)
var target_x = x + (mouse_x - x) * 0.1;
var target_y = y + (mouse_y - y) * 0.1;

// 3. Move the camera
// We subtract half the width/height to ensure our target point is in the dead center of the screen
camera_set_view_pos(cam, target_x - (cam_w / 2), target_y - (cam_h / 2));