/// @description Shatter the glass and spawn shards

if (!other.is_broken) {
    // 1. Set the glass to broken and change the sprite
    other.is_broken = true;
    other.sprite_index = other.broken_sprite;
    
    // --- NEW: SHATTER EFFECT ---
    // Decide how many shards to spawn (e.g., 10 to 20)
    var _shard_count = irandom_range(10, 20);
    
    // Loop to create multiple shards instantly
    repeat(_shard_count) {
        // Create a shard at the glass's X and Y position
        var _shard = instance_create_layer(other.x, other.y, "Structure", obj_glass_shard);
        
        // Make the shard fly in the general direction of the bullet/attack
        // Adding random_range(-45, 45) creates a cone-shaped burst instead of a straight line!
        _shard.direction = direction + random_range(-45, 45);
    }
}