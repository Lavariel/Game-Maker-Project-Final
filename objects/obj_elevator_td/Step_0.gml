/// @description Room Clear, Proximity & Door Control
var _player = obj_player_topdown;

if (instance_exists(_player)) {
    var _dist = point_distance(x, y, _player.x, _player.y);

    // ==========================================
    // STATE 0: WAITING FOR CLEAR & PROXIMITY
    // ==========================================
    if (state == 0) {
        // Both conditions must be met: All enemies dead AND player is near!
        if (instance_number(par_enemy) == 0 && _dist < open_radius) { 
            state = 1; 
        }
    }

    // ==========================================
    // STATE 1: OPENING (Outer first, Inner delayed)
    // ==========================================
    else if (state == 1) {
        outer_open = min(1, outer_open + door_speed);
        
        if (outer_open >= 0.25) {
            inner_open = min(1, inner_open + door_speed);
        }

        if (outer_open == 1 && inner_open == 1) {
            state = 2;
        }
    }

    // ==========================================
    // STATE 2: PASSIVE TRIGGER (Waiting for entry)
    // ==========================================
    else if (state == 2) {
        if (_dist < trigger_radius) {
            state = 3;
            player_locked = true;
            
            // Lock Player to Middle Centre
            _player.state = 4; // Transition state
            _player.x = x;     
            _player.y = y;
            _player.hsp = 0;
            _player.vsp = 0;
            _player.aim_dir = 270; // Face camera
        }
    }

    // ==========================================
    // STATE 3: CLOSING (Locking Down)
    // ==========================================
    else if (state == 3) {
        inner_open = max(0, inner_open - door_speed);

        if (inner_open <= 0.75) {
            outer_open = max(0, outer_open - door_speed);
        }

        if (outer_open == 0 && inner_open == 0) {
            state = 4; 
            
            if (!instance_exists(obj_transition_dome_ss)) {
                instance_create_layer(x, y, "Elevator", obj_transition_dome_ss);
            }
        }
    }
}

// ==========================================
// PHYSICAL DOOR MOVEMENT (Sliding Toward Origin)
// ==========================================

var _out_slide = outer_open * max_slide;
with (obj_elevator_outer) {
    // image_angle + 90 moves the object toward its local "Top Centre"
    var _slide_dir = image_angle + 90; 
    
    x = start_x + lengthdir_x(_out_slide, _slide_dir);
    y = start_y + lengthdir_y(_out_slide, _slide_dir);
}

var _in_slide = inner_open * max_slide;
with (obj_elevator_inner) {
    // image_angle + 90 moves the object toward its local "Top Centre"
    var _slide_dir = image_angle + 90; 
    
    x = start_x + lengthdir_x(_in_slide, _slide_dir);
    y = start_y + lengthdir_y(_in_slide, _slide_dir);
}