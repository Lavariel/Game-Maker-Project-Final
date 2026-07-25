// obj_Elevator - Step Event

if (state == "closing") {
    door_width += slide_speed;
    
    // Once the doors meet in the middle
    if (door_width >= max_width) {
        door_width = max_width;
        
        // Swap to the actual game level
        room_goto(rm_sidescroll);
        
        // Immediately start opening the doors in the new room
        state = "opening"; 
    }
} 
else if (state == "opening") {
    door_width -= slide_speed;
    
    // Once the doors are fully open and off-screen
    if (door_width <= 0) {
        instance_destroy(); // Clean up the object to free memory
    }
}