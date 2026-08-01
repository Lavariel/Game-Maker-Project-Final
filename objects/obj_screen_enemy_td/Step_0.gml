/// @description Apply Shake to the Camera

if (shake_magnitude > 0.5) {
    // Get the current camera
    var _cam = view_camera[0];
    
    // Get the base X and Y of the camera (which is following Character B)
    var _cam_x = camera_get_view_x(_cam);
    var _cam_y = camera_get_view_y(_cam);
    
    // Add a random offset based on our shake magnitude
    var _random_x = random_range(-shake_magnitude, shake_magnitude);
    var _random_y = random_range(-shake_magnitude, shake_magnitude);
    
    // Apply the shake to the camera
    camera_set_view_pos(_cam, _cam_x + _random_x, _cam_y + _random_y);
    
    // Fade out the shake so it doesn't last forever
    shake_magnitude *= shake_fade; 
} else {
    shake_magnitude = 0; // Completely stop the shake when it gets too small
}