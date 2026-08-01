// obj_hitbox_handwraps_ss - Collision with obj_guard_ss

// 1. IS THE ENEMY ALREADY ON THE FLOOR? (EXECUTION)
if (other.state == 4) { 
    
    // Play a brutal crunch sound
    // audio_play_sound(snd_bone_crunch, 1, false);
    
    // GUARANTEED KILL: Force the enemy to die, regardless of weapon damage!
    instance_destroy(other); 
    
    // Add hit-pause and massive screen shake for maximum juice
    var _freeze_time = current_time + 40;
    while (current_time < _freeze_time) { /* Pause */ }
    
    var _shake = instance_create_depth(0,0,0, obj_screenshake_door);
    _shake.shake_amount = 8;
} 
// 2. IS THE ENEMY STANDING UP? (KNOCKDOWN)
else {
    
    // Apply damage (Even if it is 0, we still run this line!)
    other.hp -= damage;
    
    // Trigger the Stun/Knockdown state!
    // We removed the "other.hp > 0" check here, because if they took lethal damage (like from a Katana), 
    // they will be destroyed instantly by their own Step Event anyway!
    if (knockdown_time > 0 && other.state != 4) {
        other.state = 4; 
        
        // Dynamically set the stun timer based on weapon stats
        other.stun_timer = knockdown_time * 60; 
        
        // Apply a slight physical push back from the punch
        other.hsp = sign(image_xscale) * 6; 
        other.vsp = -3; // Slight pop into the air
    }
}