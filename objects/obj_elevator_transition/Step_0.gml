// obj_Elevator_Transition - Step Event

if (state == 0) {
    // Check if the loadout menu exists and has been completed
    if (instance_exists(obj_loadout_menu)) {
        if (!obj_loadout_menu.menu_active) {
            state = 1; // Start opening the doors
            
            // Optional: Destroy the menu object so it stops drawing completely
            instance_destroy(obj_loadout_menu);
        }
    }
} 
else if (state == 1) {
    // Slide the doors apart
    door_left_x -= door_open_speed;
    door_right_x += door_open_speed;
    
    // Check if the doors are fully open
    if (door_left_x <= -door_width) {
        state = 2;
    }
} 
else if (state == 2) {
    // Move to the actual level
    room_goto(rm_sidescroll);
}