// ==========================================
// 1. APPLY PHYSICS
// ==========================================
image_angle += swingspeed;
swingspeed = lerp(swingspeed, 0, friction_rate);

// ==========================================
// 2. THE ONE-WAY LOCK (Clamping)
// ==========================================
if (swing_dir == 1) {
    if (image_angle > open_angle) { image_angle = open_angle; swingspeed = 0; }
    else if (image_angle < closed_angle) { image_angle = closed_angle; swingspeed = 0; }
} else {
    if (image_angle < open_angle) { image_angle = open_angle; swingspeed = 0; }
    else if (image_angle > closed_angle) { image_angle = closed_angle; swingspeed = 0; }
}

// ==========================================
// 3. INTERACTION LOGIC (Simplified!)
// ==========================================
if (abs(swingspeed) < 2 && !is_broken) {
    
    // Check for ANY entity touching the door
    var _touching = instance_place(x, y, par_entity);
    if (_touching == noone) {
        _touching = instance_place(x + 2, y, par_entity);
        if (_touching == noone) _touching = instance_place(x - 2, y, par_entity);
        if (_touching == noone) _touching = instance_place(x, y + 2, par_entity);
        if (_touching == noone) _touching = instance_place(x, y - 2, par_entity);
    }

    if (_touching != noone) {
        // If the player pushes it, give it full speed
        if (_touching.object_index == obj_player_topdown) {
            swingspeed = 8 * swing_dir; 
        } 
        // If an enemy is touching it, open it gently
        else {
            swingspeed = 5 * swing_dir; 
        }
    }

    // ---------------------------------------------------
    // C. PLAYER SMASH (Melee Attack)
    // ---------------------------------------------------
    var _attack = instance_place(x, y, obj_hitbox_handwraps_td); 
    if (_attack != noone && instance_exists(obj_player_topdown)) {
        
        swingspeed = 20 * swing_dir; 
        
        // Dynamically break the hinge
        var _random_burst = irandom_range(130, 180);
        open_angle = closed_angle + (_random_burst * swing_dir);
        
        is_broken = true; 
    }
}
        
// ==========================================
// 4. VISION BLOCKING
// ==========================================
if (abs(image_angle - open_angle) > 15) {
    blocks_vision = true;
} else {
    blocks_vision = false;
}