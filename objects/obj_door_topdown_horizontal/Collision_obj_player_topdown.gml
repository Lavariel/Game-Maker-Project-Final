// Only trigger if the door is mostly closed
if (abs(image_angle) < 10) {
    // If the player is ABOVE the door
    if (other.y < y) {
        swingspeed = -12; 
    } 
    // If the player is BELOW the door
    else {
        swingspeed = 12;  
    }
}