// obj_Elevator_Transition - Create Event

// State machine for the transition
// 0 = Waiting for Loadout Menu
// 1 = Doors Opening
// 2 = Transitioning to Level
state = 0;

// Door visual variables
door_width = display_get_gui_width() / 2;
door_left_x = 0;
door_right_x = display_get_gui_width() / 2;
door_open_speed = 8; // How fast the doors slide open

// Target Room (Change this to whatever your first level room is named)
target_room = rm_sidescroll;