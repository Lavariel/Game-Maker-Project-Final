/// @description Spin and Floor Collision

// Make the sprite rotate
image_angle += spin_speed;

// Check for collision with your invisible floor object (obj_solid)
if (place_meeting(x, y + vspeed, obj_wall_td)) {
    // If we are about to hit the floor, stop moving downwards
    while (!place_meeting(x, y + sign(vspeed), obj_wall_td)) {
        y += sign(vspeed);
    }
    
    // Kill the speed and gravity so it rests on the ground
    vspeed = 0;
    hspeed = 0;
    gravity = 0;
    spin_speed = 0; // Stop spinning when it lands
}