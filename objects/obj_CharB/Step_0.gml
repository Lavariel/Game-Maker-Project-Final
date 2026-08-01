// 1. Get Player Inputs & Dynamic Weapon Data
var key_left = keyboard_check(vk_left) or keyboard_check(ord("A"));
var key_right = keyboard_check(vk_right) or keyboard_check(ord("D"));
var key_down = keyboard_check(vk_down) or keyboard_check(ord("S"));
var key_jump = keyboard_check_pressed(vk_space);
var key_dash = keyboard_check_pressed(vk_shift);
var key_attack = mouse_check_button_pressed(mb_left); 
var key_throw = mouse_check_button_pressed(mb_right);

var _weapon_data = global.weapons[$ equipped_weapon_key];

// --- BULLETPROOF SAFETY CHECK ---
// If the database returns undefined, the weapon key was invalid!
if (_weapon_data == undefined) {
    show_debug_message("WARNING: Invalid weapon equipped: " + string(equipped_weapon_key) + ". Defaulting to Hand Wraps.");
    equipped_weapon_key = "hand_wraps";
    _weapon_data = global.weapons[$ equipped_weapon_key];
}

// --- Dynamic Dash Charge System ---
// 1. Set max rolls dynamically based on the equipped weapon
max_rolls = (equipped_weapon_key == "hand_wraps") ? 2 : 1;

// 2. Clamp charges so you don't keep 2 rolls when switching to the Bat
if (rolls_left > max_rolls) {
    rolls_left = max_rolls;
}

// Cooldown and Charge Regeneration Logic
if (dash_cooldown_timer > 0) {
    dash_cooldown_timer -= 1;
} else if (rolls_left < max_rolls) {
    // Timer hit 0 and we are missing charges, restore one
    rolls_left += 1;
    
    // If we are STILL missing charges, immediately restart the timer for the next one
    if (rolls_left < max_rolls) {
        dash_cooldown_timer = dash_cooldown_max;
    }
}

// ==========================================
// STATE 0: NORMAL MOVEMENT
// ==========================================
if (state == 0) {
    invincible = false;
    var move_dir = key_right - key_left; 
    hsp = move_dir * move_speed;
    
    if (move_dir != 0) {
        facing = move_dir; 
        image_xscale = facing;
    }
    
    vsp += gravity_force;

    // Jumping
    // INTEGRATED STEP 2: Changed obj_wall to par_solid so stairs count as the ground!
    var _on_ground = place_meeting(x, y + 1, par_solid_ss);

    // 2. If not on a wall, check if we are standing on a one-way platform
    if (!_on_ground) {
        var _platform_below = instance_place(x, y + 1, obj_oneway_platform);
        
        // If there is a platform below us, AND the bottom of our player is safely above it
        if (_platform_below != noone && round(bbox_bottom) <= round(_platform_below.bbox_top)) {
            _on_ground = true; 
        }
    }

    // 3. Execute jump if grounded and pressing the jump key
    if (_on_ground && key_jump) {
        
        // Ensure we are NOT trying to drop down through a platform
        if (!keyboard_check(ord("S")) && !keyboard_check(vk_down)) {
            
            // --- YOUR WEAPON JUMP LOGIC ---
            if (equipped_weapon_key == "tungsten_knuckle") {
                // Delayed hop: Shorter height, slight delay
                vsp = jump_speed * 0.6; 
                // Optional: Add a brief 5-frame freeze/delay state here if desired
            } else {
                // Standard jump
                vsp = jump_speed;
            }
        }
    }
    
    // Dash and Dodge Roll Logic
    if (key_dash && rolls_left > 0) {
        // 1. Consume a charge
        rolls_left -= 1;
    
        // 2. Start the recharge timer ONLY if it isn't already ticking
        if (dash_cooldown_timer <= 0) {
            dash_cooldown_timer = dash_cooldown_max;
        }
    
        // 3. Execute Movement
        if (equipped_weapon_key == "brand_new_air_force" || global.player_b_powerup == "rising_sun_bandana") {
            // --- DASH ---
            state = 1;
            dash_timer = dash_duration;
            hsp = (move_dir != 0) ? move_dir * dash_speed : facing * dash_speed; 
            vsp = 0; 
        } else {
            // --- DEFAULT DODGE ROLL --- 
            state = 1; 
            dash_timer = dash_duration + 5; // Rolls usually take slightly longer than dashes
            
            var roll_speed = 12; // Slower than the 20 dash_speed, but faster than 8 move_speed
            hsp = (move_dir != 0) ? move_dir * roll_speed : facing * roll_speed; 
            vsp = 0; 
        }
    }

    // --- UPDATED: Trigger Melee Attack ---
    if (key_attack) {
        state = 2; 
        attack_timer = _weapon_data.cooldown; 
        
        // DYNAMIC HITBOX SPAWNING: Pulls the exact object from the database!
        var _hitbox = instance_create_depth(x + (facing * _weapon_data.hitbox_width), y, depth - 1, _weapon_data.hitbox_obj);
        
        _hitbox.image_xscale = facing; 
        _hitbox.damage = _weapon_data.damage;
        _hitbox.knockdown_time = _weapon_data.knockdown_time;
    }
    
// Trigger Throw
    if (key_throw) {
        if (stored_throwable != noone) {
            // Throw stored enemy weapon (placeholder)
            stored_throwable = noone; 
        } 
        else if (_weapon_data.can_be_thrown) {
            state = 2; 
            attack_timer = 15; // 15 frames of recovery
            
            var _thrown_wpn = instance_create_layer(x, y, "Instances", obj_Thrown_Weapon);
            _thrown_wpn.hspeed = facing * 15; 
            _thrown_wpn.image_xscale = facing;
            _thrown_wpn.knockdown_time = _weapon_data.knockdown_time;
            _thrown_wpn.damage = _weapon_data.damage;
            
            // Dynamic Sprite Assignment (Assuming you name your throw sprites based on the weapon key)
            var _sprite_name = "spr_" + equipped_weapon_key + "_thrown";
            var _spr_asset = asset_get_index(_sprite_name);
            
            if (_spr_asset != -1) {
                _thrown_wpn.sprite_index = _spr_asset;
            } else {
                _thrown_wpn.sprite_index = spr_MetalBat_Thrown; // Fallback
            }
            
            // Revert back to hand wraps after throwing your main weapon!
            equipped_weapon_key = "hand_wraps"; 
        }
    }
} 

// ==========================================
// STATE 1: DASHING
// ==========================================
else if (state == 1) {
    invincible = true; // Turn invincibility ON
    
    dash_timer -= 1;
    vsp = 0; // Floating during dash
    
    // --- UPDATED: Allow attacking out of a dash ---
    if (key_attack) {
        state = 2; 
        invincible = false; // Turn OFF immediately if canceling into an attack
        
        attack_timer = _weapon_data.cooldown; 
        
        // DYNAMIC HITBOX SPAWNING for Dash Attacks!
        var _hitbox = instance_create_depth(x + (facing * _weapon_data.hitbox_width), y, depth - 1, _weapon_data.hitbox_obj);
        _hitbox.image_xscale = facing; 
        _hitbox.damage = _weapon_data.damage;
        _hitbox.knockdown_time = _weapon_data.knockdown_time;
    }
    // When the timer hits 0, go back to normal movement
    else if (dash_timer <= 0) {
        state = 0;
        invincible = false; // Turn OFF when the dash ends
        hsp = 0; 
    }
}

// ==========================================
// STATE 2: ATTACKING / THROW RECOVERY
// ==========================================
else if (state == 2) {
    invincible = false;
    vsp += gravity_force; 
    
    // Grounded heavy swing - stop momentum
    // INTEGRATED STEP 2: Changed to par_solid
    if (place_meeting(x, y + 1, par_solid_ss)) {
        hsp = 0; // Note: If you want a "sliding dash attack", you can remove this!
    } 
    
    attack_timer -= 1;
    if (attack_timer <= 0) {
        state = 0;
    }
}

// ==========================================
// COLLISIONS
// ==========================================

// ==========================================
// 1. HORIZONTAL COLLISION & STAIRS (SLOPES)
// ==========================================
var step_limit = max(abs(hsp), 8); 
var was_on_ground = place_meeting(x, y + 1, par_solid_ss); // Record if we are on the ground BEFORE moving

// --- UPHILL STEP LOGIC ---
if (place_meeting(x + hsp, y, par_solid_ss)) {
    var yplus = 0;
    
    // Check upwards pixel by pixel
    while (place_meeting(x + hsp, y - yplus, par_solid_ss) && yplus <= step_limit) {
        yplus += 1;
    }
    
    // Stop if it's a flat wall
    if (place_meeting(x + hsp, y - yplus, par_solid_ss)) {
        while (!place_meeting(x + sign(hsp), y, par_solid_ss)) {
            x += sign(hsp);
        }
        hsp = 0;
    } 
    // Otherwise, step up the slope!
    else {
        y -= yplus;
    }
}
x += hsp;

// --- DOWNHILL SNAP (Fixes Coyote Time Float) ---
// DASH/JUMP FIX: Added "&& vsp >= 0" so the slope doesn't cancel your jump or downward dashes!
if (was_on_ground && vsp >= 0 && !place_meeting(x, y + 1, par_solid_ss)) {
    var yminus = 0;
    
    // Look downward to see if the ground simply sloped away
    while (!place_meeting(x, y + yminus, par_solid_ss) && yminus <= step_limit) {
        yminus += 1;
    }
    
    // If we found the slope beneath us, snap our feet perfectly down to it!
    if (place_meeting(x, y + yminus, par_solid_ss)) {
        y += yminus - 1; 
    }
}

// --- VERTICAL COLLISION ---
// 1. Standard Solid Wall Check
if (place_meeting(x, y + vsp, par_solid_ss)) {
    while (!place_meeting(x, y + sign(vsp), par_solid_ss)) {
        y += sign(vsp);
    }
    vsp = 0;
} 
// 2. Platform collision (Restored Original Logic!)
else {
    var _platform = instance_place(x, y + vsp, obj_oneway_platform);
    
    // Check if falling (vsp > 0) AND player is above the platform
    if (_platform != noone && vsp > 0 && round(bbox_bottom) <= round(_platform.bbox_top)) {
        
        // Allow dropping down with 'S' key
        if (!keyboard_check(ord("S"))) {
            while (!place_meeting(x, y + sign(vsp), obj_oneway_platform)) {
                y += sign(vsp);
            }
            vsp = 0;
        }
    }
}
y += vsp;

// ==========================================
// ANIMATION LOGIC
// ==========================================

// 1. Check Universally if on the ground (INTEGRATED STEP 2)
var _is_grounded = place_meeting(x, y + 1, par_solid_ss);
if (!_is_grounded) {
    var _plat = instance_place(x, y + 1, obj_oneway_platform);
    if (_plat != noone && round(bbox_bottom) <= round(_plat.bbox_top)) {
        _is_grounded = true;
    }
}

// 2. State-Specific Animations
if (state == 0) {
    
    // --- IMPACT DETECTION ---
    if (was_in_air && _is_grounded) {
        landing_timer = 10; 
    }

    if (!_is_grounded) {
        // --- IN THE AIR ---
        image_speed = 1; 
        
        if (vsp < 0) {
            // RISING 
            if (sprite_index != spr_charB_rise) {
                sprite_index = spr_charB_rise;
                image_index = 0; 
            }
            if (image_index >= image_number - 1) image_speed = 0; 
        } 
        else {
            // FALLING 
            if (sprite_index != spr_charB_fall) {
                sprite_index = spr_charB_fall;
                image_index = 0; 
            }
            if (image_index >= image_number - 1) image_speed = 0; 
        }
        
        landing_timer = 0; 
    }
    else {
        // --- ON THE GROUND ---
        image_speed = 1;
        
        if (landing_timer > 0) {
            sprite_index = spr_charB_land; 
            landing_timer -= 1;            
        } 
        else {
            if (hsp == 0) {
                sprite_index = spr_char_B; // Change to Idle Sprite
            } else {
                sprite_index = spr_char_B; // Change to Run Sprite
            }
        }
        
        if (key_jump && !keyboard_check(ord("S")) && !keyboard_check(vk_down)) {
            sprite_index = spr_charB_rise;
            image_index = 0;
            landing_timer = 0; 
        }
    }
} 
// DASH UPDATE: Give Character B his Dash and Attack Animations!
else if (state == 1) {
    // sprite_index = spr_charB_roll; <-- Change to your Dash/Roll Sprite!
    image_speed = 1;
} 
else if (state == 2) {
    // sprite_index = spr_charB_attack; <-- Change to your Swing/Punch Sprite!
    image_speed = 1;
}

// 4. Update the "Memory" variable for the NEXT frame
was_in_air = !_is_grounded;