// obj_Elevator - Create Event

// CRITICAL FIX: Make this object survive the room transition!
persistent = true; 

// State machine: "idle", "closing", "opening"
state = "idle"; 

// Visual variables
door_width = 0;
max_width = display_get_gui_width() / 2; // Half the screen for each door
slide_speed = 25; // Adjusted slightly for snappy full-screen movement

// Fallback target room (Menu will overwrite this)
target_room = room_next(room);