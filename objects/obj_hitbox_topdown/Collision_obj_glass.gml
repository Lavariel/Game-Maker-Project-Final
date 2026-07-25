/// @description Shatter the glass as the attack passes through

if (!other.is_broken) {
    // 1. Set the glass to broken
    other.is_broken = true;
    
    // 2. Change the glass's sprite to the shattered version
    other.sprite_index = other.broken_sprite;
    
    // 3. Optional: Add juice! Play a sound and spawn particles
    // audio_play_sound(snd_glass_shatter, 1, false);
    // effect_create_above(ef_spark, other.x, other.y, 1, c_white);
}

// NOTE: We do NOT put instance_destroy() here for normal bullets/melee. 
// We want the bullet to keep traveling towards its target!