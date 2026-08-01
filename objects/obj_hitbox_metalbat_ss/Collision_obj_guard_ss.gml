// obj_hitbox_handwraps_ss - Collision with obj_guard_ss

// 1. IS THE ENEMY ALREADY ON THE FLOOR? (EXECUTION)
if (other.state == 4) { 
    // Play a brutal crunch sound
    // audio_play_sound(snd_bone_crunch, 1, false);
    
    // Kill the enemy
    other.hp = 0; 
    
    // Add hit-pause and massive screen shake for maximum juice
    var _freeze_time = current_time + 40;
    while (current_time < _freeze_time) { /* Pause */ }
    
    var _shake = instance_create_depth(0,0,0, obj_screenshake);
    _shake.shake_amount = 8;
} 
// 2. IS THE ENEMY STANDING UP? (KNOCKDOWN)
else {
    // Apply normal damage
    other.hp -= damage;
    
    // Trigger the Stun/Knockdown state!
    if (knockdown_time > 0 && other.hp > 0 && other.state != 4) {
        other.state = 4; 
        
        // Dynamically set the stun timer based on weapon stats
        other.stun_timer = knockdown_time * 60; 
        
        // Apply a slight physical push back from the punch
        other.hsp = sign(image_xscale) * 6; 
        other.vsp = -3; // Slight pop into the air
    }
}