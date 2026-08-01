/// @description Shatter the glass and spawn shards away from player

if (!other.is_broken) {
    // 1. Set the glass to broken and change the sprite
    other.is_broken = true;
    other.sprite_index = other.broken_sprite;
    
    // 2. Decide how many shards to spawn
    var _shard_count = irandom_range(5, 9);
    
    // --- NEW: CALCULATE IMPACT DIRECTION ---
    // Find the exact angle from the player's center to the glass's center
    var _burst_dir = point_direction(obj_player_topdown.x, obj_player_topdown.y, other.x, other.y);
    
    // 3. Loop to create multiple shards instantly
    repeat(_shard_count) {
        // Create a shard at the glass's X and Y position
        var _shard = instance_create_layer(other.x, other.y, "Structure", obj_glass_shard);
        
        // Make the shard fly in the calculated direction AWAY from the player, 
        // adding a random cone spread between -45 and 45 degrees
        _shard.direction = _burst_dir + random_range(-45, 45);
    }
}
    // 3. Optional: Add juice! Play a sound and spawn particles
    // audio_play_sound(snd_glass_shatter, 1, false);
    // effect_create_above(ef_spark, other.x, other.y, 1, c_white);


