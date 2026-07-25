// obj_Player_Hitbox - Collision Event with obj_Enemy_Parent

with (other) {
    // Apply damage (For Hand Wraps, this is 1)
    hp -= other.damage;
    
    // Check if the weapon has a knockdown effect and the enemy is still alive
    if (other.knockdown_time > 0 && hp > 0 && state != "knocked_down") {
        state = "knocked_down";
        sprite_index = spr_Enemy_Downed;
        hspeed = 0; 
        
        // Dynamically calculate the stun timer based on the weapon script
        alarm[1] = game_get_speed(gamespeed_fps) * other.knockdown_time; 
    }
}