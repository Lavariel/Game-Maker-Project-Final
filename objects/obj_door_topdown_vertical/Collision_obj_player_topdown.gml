// Only trigger if the door is mostly closed
if (abs(image_angle) < 10) {
    // If the player is on the LEFT side of the door
    if (other.x < x) {
        swingspeed = 15; // Swing negatively (open away from player)
    } 
    // If the player is on the RIGHT side of the door
    else {
        swingspeed = -15;  // Swing positively
    }
}