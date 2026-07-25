/// @description Elevator Logic & Level Transition

var _player = obj_player_topdown; // Ensure this matches your player's object name

if (instance_exists(_player)) {
    var _dist = point_distance(x, y, _player.x, _player.y);

    // ==========================================
    // STATE 0: WAITING (Closed)
    // ==========================================
    if (state == 0) {
        // If the player gets within 100 pixels, start opening
        if (_dist < 100) {
            state = 1;
        }
    }

    // ==========================================
    // STATE 1: OPENING
    // ==========================================
    else if (state == 1) {
        open_amount = min(1, open_amount + open_speed);
        if (open_amount >= 1) state = 2; // Fully opened
    }

    // ==========================================
    // STATE 2: OPEN (Waiting for entry)
    // ==========================================
    else if (state == 2) {
        // Did Character B step exactly into the center of the elevator?
        if (_dist < trigger_radius) {
            player_locked = true;
            state = 3; // Trigger door close
            
            // LOCK THE PLAYER
            // (Assuming you add a state == 4 in your player for "Cutscene/Transition")
            _player.state = 4; 
            _player.x = x;     // Snap him perfectly to the elevator's center
            _player.y = y;
            _player.hsp = 0;
            _player.vsp = 0;
            _player.aim_dir = 270; // Force him to face forward toward the camera/door
        }
    }

    // ==========================================
    // STATE 3: CLOSING & TRANSITION
    // ==========================================
    else if (state == 3) {
        open_amount = max(0, open_amount - open_speed);

        // When the doors are fully shut, trigger the transition!
        if (open_amount <= 0) {
            state = 4; // Elevator is completely shut down
            
            // Trigger the Dome Camera CCTV transition we built previously!
            if (!instance_exists(obj_transition_dome_ss)) {
                instance_create_layer(x, y, "Instances", obj_transition_dome_ss);
            }
        }
    }
}