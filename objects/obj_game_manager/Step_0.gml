// Check if all enemies are dead
if (room == rm_firstroom_1) {
	if (level_cleared == false) {
		if (instance_number(obj_guard_ss) == 0) {
			level_cleared = true; // You win!
		}
	}
}
if (room == rm_secondroom) {
	if (level_cleared == false) {
		if (instance_number(obj_enemy_topdown_idle) == 0) {
			level_cleared = true; // You win!
		}
	}
}

// Combo Timer Countdown
if (global.combo_timer > 0) {
    global.combo_timer -= 1;
} else {
    // Timer ran out, reset the combo.
    global.combo = 0; 
}


