/// @description Top-Down Knockdown & Execution

// 1. IS THE ENEMY ALREADY ON THE FLOOR? (EXECUTION)
// (State 5 is our Top-Down Knockdown state)
if (other.state == 5) { 
    
    // GUARANTEED KILL
    instance_destroy(other); 
    
    // Add hit-pause and screen shake
    var _freeze_time = current_time + 40;
    while (current_time < _freeze_time) { /* Pause */ }
    
    var _shake = instance_create_depth(0,0,0, obj_screenshake_door);
    _shake.shake_amount = 2;
} 
// 2. IS THE ENEMY STANDING UP? (KNOCKDOWN)
else {
    // Apply damage (Even if 0, run it)
    other.hp -= damage;
    
    // Trigger the Stun/Knockdown state!
    if (knockdown_time > 0 && other.state != 5) {
        other.state = 5; 
        
        other.stun_timer = knockdown_time * 60; 
        
        // --- TOP DOWN PUSH PHYSICS ---
        // Instead of hsp/vsp, we tell the enemy's Bumper Car physics 
        // to aggressively throw them in the direction of the punch!
        other.current_speed = 12; // Initial throw force
        other.current_move_dir = image_angle; // Throw them the exact angle of the punch
    }
}