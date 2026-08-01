// obj_Elevator - Step Event

if (state == "closing") {
    door_width += slide_speed;
    
    // Once the doors meet in the middle
    if (door_width >= max_width) {
        door_width = max_width;
        
        // CRITICAL FIX: Go to the room the Menu told us to go to!
        if (room_exists(target_room)) {
            room_goto(target_room);
        }
        
        // Immediately start opening the doors in the new room
        state = "opening"; 
    }
} 
else if (state == "opening") {
    door_width -= slide_speed;
    
    // Once the doors are fully open and off-screen
    if (door_width <= 0) {
        // Destroy the persistent object so it doesn't linger forever
        instance_destroy(); 
    }
}