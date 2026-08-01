/// @description Smash, Pause, and Shake!

// --- 1. THE HIT PAUSE ---
// Freeze the entire game for exactly 30 milliseconds.
// It sounds short, but in 60FPS, 30ms is a massive, crunchy pause!
var _freeze_time = current_time + 30;
while (current_time < _freeze_time) {
    // The game literally halts here for 30ms
}

// --- 2. THE SCREEN SHAKE ---
// Tell our invisible camera object to violently shake by 10 pixels
if (instance_exists(obj_screen_enemy_td)) {
    obj_screen_enemy_td.shake_magnitude = 10; 
}

// --- 3. THE VISUAL PARTICLE BURST ---
// Create the particle system you made in the editor and save it to a temporary variable
var _impact_effect = part_system_create(par_explosion_test);
part_system_position(_impact_effect, x, y);

// Check which way Character B is facing using image_xscale
// If image_xscale is 1, B faces Right, so the explosion should be flipped Left.
if (obj_CharB.image_xscale == 1) {
    // Option A: Rotate the entire particle system by 180 degrees
    part_system_angle(_impact_effect, 0);
    
    // Option B: Alternatively, mirror it horizontally by setting X scale to -1
    // part_system_scale(_impact_effect, -1, 1);
} else {
    // B faces Left, so leave the system at its original direction (facing Right)
    part_system_angle(_impact_effect, 180);
    
    // If you used Option B above, match it here:
    // part_system_scale(_impact_effect, 1, 1);
}


// --- 4. THE DESTRUCTION ---
// Destroy the window (which triggers its Destroy Event and spawns your debris!)
instance_destroy(other); 

// (Optional but recommended) Play your crunch sound effect!
audio_play_sound(snd_test, 1, false);