// obj_Loadout_Menu - Step Event
if (!menu_active) exit;

var _up = keyboard_check_pressed(ord("W"));
var _down = keyboard_check_pressed(ord("S"));
var _select = keyboard_check_pressed(vk_space) || keyboard_check_pressed(vk_enter);

// Determine which list is currently active
var _current_list = (menu_state == 0) ? weapon_list : powerup_list;
var _list_length = array_length(_current_list);

// Navigation
if (_up) {
    current_selection -= 1;
    if (current_selection < 0) current_selection = _list_length - 1; 
}

if (_down) {
    current_selection += 1;
    if (current_selection >= _list_length) current_selection = 0;
}

// Confirmation
if (_select) {
    if (menu_state == 0) {
        // Lock in weapon and move to Power-Up tab
        global.player_b_weapon = weapon_list[current_selection];
        menu_state = 1; 
        current_selection = 0; // Reset cursor for the right menu
    } else if (menu_state == 1) {
        // Lock in Power-Up
        global.player_b_powerup = powerup_list[current_selection]; 
        
        // Hide the menu
        menu_active = false; 
        
        // Trigger the elevator transition
        var _elevator = instance_create_layer(0, 0, "Instances", obj_elevator);
        
        // THE FIX: Use room_next(room) so it stores the room ID without instantly teleporting!
        _elevator.target_room = room_next(room); 
        _elevator.state = "closing";
    }
}