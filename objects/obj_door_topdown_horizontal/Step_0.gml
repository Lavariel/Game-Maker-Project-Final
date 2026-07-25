/// @description HM Door Logic

// Apply the speed to the rotation
image_angle += swingspeed;

// Friction: Slow the door down over time so it stops naturally
swingspeed = lerp(swingspeed, 0, 0.1);

// 1. Limit and Wall Bounce (Hits the wall at 120 degrees)
if (image_angle > 130) {
    image_angle = 130;
    swingspeed = -9; // The force of the bounce back inward
} else if (image_angle < -130) {
    image_angle = -130;
    swingspeed = 9; // The force of the bounce back inward
}

// 2. The Catch & Settle (Rest exactly at 115 degrees)
// If the door is open past 110 degrees, and is swinging backwards (or stopped)
if (image_angle > 110 && swingspeed <= 0) {
    swingspeed = 0; // Stop the door from swinging all the way closed
    image_angle = lerp(image_angle, 115, 0.1); // Smoothly ease into the 115 resting spot
} else if (image_angle < -110 && swingspeed >= 0) {
    swingspeed = 0; // Stop the door from swinging all the way closed
    image_angle = lerp(image_angle, -115, 0.1); // Smoothly ease into the -115 resting spot
}

// 3. Handle Pushing (Let BOTH Player and Enemies push!)
var pusher = instance_place(x, y, obj_player_topdown);

// If the player isn't pushing it, check if an enemy is pushing it!
if (pusher == noone) {
    pusher = instance_place(x, y, par_enemy);
}

if (pusher != noone) {
    // Only apply force if the door is relatively still to prevent flip-flopping
    if (abs(swingspeed) < 2) { 
        
        // HORIZONTAL DOOR LOGIC: Check Y-axis (Above vs Below)
        if (pusher.y < y) {
            swingspeed = -12;  // Pushed from above -> swings down
        } else {
            swingspeed = 12; // Pushed from below -> swings up
        }
        swinger = pusher;
    }
}

// 4. Lethal Swing (Knockdown)
if (abs(swingspeed) > 4) {
    var hit_enemy = instance_place(x, y, par_enemy); // Changed to parent to catch all enemy types
    
    // Only knock them down if the PLAYER kicked the door
    if (hit_enemy != noone && swinger == obj_player_topdown.id) {
        with (hit_enemy) {
            state = "knocked_down"; // Make sure your enemies have a knocked_down state!
        }
        swingspeed *= 0.5; // Impact slows the door slightly
    }
}