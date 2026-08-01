/// @description Door Logic & Slamming

// ==========================================
// STATE 0: CLOSED & WAITING
// ==========================================
if (state == 0) {
    var trigger_open = false;

    // 1. Check for Player Pushing 
    var player_left = instance_place(x - 4, y, obj_CharB); 
    if (player_left != noone && keyboard_check(ord("D"))) {
        open_dir = 1; 
        trigger_open = true;
    }

    var player_right = instance_place(x + 4, y, obj_CharB);
    if (player_right != noone && keyboard_check(ord("A"))) {
        open_dir = -1; 
        trigger_open = true;
    }

    // 2. Check for Player Attack
    var attack = instance_place(x, y, obj_hitbox); 
    if (attack != noone) {
        if (attack.x < x) open_dir = 1; 
        else open_dir = -1; 
        trigger_open = true;
    }

// 3. Trigger the Door Slam!
    if (trigger_open) {
        state = 1;
        slam_timer = slam_duration;
        
        // --- VISUAL SWAP & WALL SHIFT ---
        sprite_index = spr_door_ss_open;
        x = x + (48 * open_dir);
        image_xscale = 0.5 * open_dir; 
        depth = base_depth + 10; 
        
        // ==========================================
        // 💥 IMPACT EFFECTS (SHAKE, DUST, SPLINTERS)
        // ==========================================
        
        // Calculate the center of the doorway to spawn effects
        // (Because we moved the door to the wall, we subtract 48 to find the frame)
        var fx_x = x - (48 * open_dir);
        var fx_y = y - 48; // Middle of the door height

        // --- IMMEDIATE PROTOTYPE EFFECTS ---
        // These use GameMaker's built-in particles so it looks good immediately
        effect_create_above(ef_smoke, fx_x, fx_y, 1, c_dkgray); // Dust
        effect_create_above(ef_spark, fx_x, fx_y, 1, c_orange); // Splinters

        // -----------------------------------------------------------------
        // 🎨 CUSTOM SPRITE ANIMATION PLACEHOLDERS
        // When your artist finishes the actual dust/splinter animations, 
        // delete the two 'effect_create_above' lines above, and uncomment this:
        // -----------------------------------------------------------------
        /*
        // 1. Spawn Custom Dust
        var _dust = instance_create_depth(fx_x, fx_y, depth - 1, obj_fx_door_dust);
        _dust.image_xscale = open_dir; // Flips dust direction to match the kick!

        // 2. Spawn Custom Wood Splinters
        var _splinter = instance_create_depth(fx_x, fx_y, depth - 1, obj_fx_door_splinters);
        _splinter.image_xscale = open_dir; // Flips splinters to blast outward!
        */
        
        // --- SCREEN SHAKE TRIGGER ---
        // Spawns our custom screen shake object (See Step 2 below)
        var _shake = instance_create_depth(0, 0, 0, obj_screenshake_door);
        _shake.shake_amount = 5; // Heavy impact!
    }
}

// ==========================================
// STATE 1: SLAMMING (WEAPONIZED DOOR)
// ==========================================
else if (state == 1) { 
    
    // 1. Pull the stats from our new Environmental Database
    var _door_stats = global.env_weapons.door_slam;
    
    // Calculate the weaponized AoE from the ORIGINAL doorway location
    var doorway_x = x - (48 * open_dir); 
    
    // 2. Check for the "Brand-New Air Force" Power-Up
    var is_lethal = false;
    if (instance_exists(obj_CharB)) {
        if (obj_CharB.equipped_weapon_key == "brand_new_air_force") {
            is_lethal = true;
        }
    }

    // 3. Area of Effect Collision Math
    var hit_list = ds_list_create();
    var num_hits = collision_rectangle_list(
        doorway_x, 
        y - 96, 
        doorway_x + (_door_stats.reach * open_dir), // Uses database reach!
        y, 
        par_enemy, 
        false, 
        true, 
        hit_list, 
        false
    );

    // 4. Apply Dynamic Damage / Knockdown
    for (var i = 0; i < num_hits; i++) {
        var enemy = hit_list[| i];
        
        // IF USING AIR FORCE KICKS:
        if (is_lethal) {
            // Apply massive damage (Instant kill)
            enemy.hp -= _door_stats.lethal_damage;
            
            // Optional: Give it even crazier knockback when lethal!
            enemy.hsp = (_door_stats.knockback_x + 8) * open_dir; 
            enemy.vsp = _door_stats.knockback_y - 2;
        } 
	// IF USING STANDARD KICKS:
        else {
            if (enemy.state != 4) { 
                enemy.state = 4; // KNOCKDOWN STATE
                
                // Set the stun timer (Assuming 60 FPS: 3 seconds * 60 = 180 frames)
                enemy.stun_timer = _door_stats.knockdown_time * 60; 
                
                // Apply the physical throw force
                enemy.hsp = _door_stats.knockback_x * open_dir; 
                enemy.vsp = _door_stats.knockback_y;            
            }
        }
    }
    ds_list_destroy(hit_list);

    // Advance the timer
    slam_timer -= 1;
    
    // --- VISUAL SWING ---
    image_xscale = lerp(image_xscale, 1.0 * open_dir, 0.4);

    // Transition to fully open
    if (slam_timer <= 0) {
        state = 2; 
        mask_index = spr_door_ss_empty; 
    }
}
// ==========================================
// STATE 2: FULLY OPEN
// ==========================================
else if (state == 2) { 
    image_xscale = 1.0 * open_dir;
}