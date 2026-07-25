// obj_Elevator - Create Event

// State machine: "idle", "closing", "opening"
state = "idle"; 

// Visual variables
door_width = 0;
max_width = display_get_gui_width() / 2; // Half the screen for each door
slide_speed = 15; // Fast, snappy door movement

// The room we want to go to
target_room = rm_sidescroll;