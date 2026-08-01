// Check if the player is ALREADY in our hit list
if (ds_list_find_index(hit_list, other.id) == -1) {
    
    // Add player to the list so they don't get hit twice by the same swing
    ds_list_add(hit_list, other.id);
    
    // ==========================================
    // 1. LETHAL DAMAGE (1-Hit Kill)
    // ==========================================
    // Character B doesn't use HP! Force him straight into his defeated state.
    other.state = 3; 
    
    // ==========================================
    // 2. SHATTER & DISARM LOGIC
    // ==========================================
    // Check if the enemy who swung this still exists
    if (creator != noone && instance_exists(creator)) {
        
        // Did the weapon they used have the 'shatters' trait?
        if (creator.my_weapon.shatters == true) {
			
			// ==========================================
            // THE HIT CONFIRM: Swap the creator's animation mid-swing!
            // ==========================================
            creator.sprite_index = creator.spr_attack_hit;
            
            // Play a glass breaking sound!
            // audio_play_sound(snd_glass_break, 1, false);
            
            // DISARM THE ENEMY: 
            // Force the enemy to switch to their bare hands for the rest of the fight!
            creator.my_weapon = global.enemy_weapons[$ "unarmed"];
            
            // Create a glass shatter particle effect here if you have one!
            // instance_create_depth(x, y, depth, obj_glass_shatter_effect);
            
            // Destroy the weapon hitbox immediately so it doesn't linger
            instance_destroy(); 
        }
    }
}