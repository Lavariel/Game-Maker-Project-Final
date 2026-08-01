// 1. Get Player Inputs & Dynamic Weapon Data
var key_left = 0, key_right = 0, key_up = 0, key_down = 0;
var key_dash = false, key_attack = false, key_throw = false;

// ONLY read the keyboard/mouse if Character B is alive
if (state != 3) {
    key_left = keyboard_check(vk_left) or keyboard_check(ord("A"));
    key_right = keyboard_check(vk_right) or keyboard_check(ord("D"));
    key_up = keyboard_check(vk_up) or keyboard_check(ord("W")); 
    key_down = keyboard_check(vk_down) or keyboard_check(ord("S"));
    key_dash = keyboard_check_pressed(vk_shift);
    key_attack = mouse_check_button_pressed(mb_left); 
    key_throw = mouse_check_button_pressed(mb_right);
    
    // --- STOP TRACKING AIM WHEN DEAD ---
    aim_dir = point_direction(x, y, mouse_x, mouse_y);
}

var _weapon_data = global.weapons[$ equipped_weapon_key];

// --- BULLETPROOF SAFETY CHECK ---
if (_weapon_data == undefined) {
    equipped_weapon_key = "hand_wraps";
    _weapon_data = global.weapons[$ equipped_weapon_key];
}

// --- Dynamic Dash Charge System ---
max_rolls = _weapon_data.max_rolls; 

if (rolls_left > max_rolls) {
    rolls_left = max_rolls;
}

if (dash_cooldown_timer > 0) {
    dash_cooldown_timer -= 1;
} else if (rolls_left < max_rolls) {
    rolls_left += 1;
    if (rolls_left < max_rolls) {
        dash_cooldown_timer = dash_cooldown_max;
    }
}

// --- Combo Decay Logic ---
if (combo_timer > 0) {
    combo_timer -= 1;
} else {
    combo_step = 0; 
}

// ==========================================
// LETHAL DAMAGE CHECK (1-Hit Kill)
// ==========================================
if (!invincible && state != 3) {
    
    // instance_place looks for ANY object that is a child of par_enemy_attack
    var _incoming_attack = instance_place(x, y, par_enemy_attack);
    
    // If an attack is touching us, AND that specific attack is currently deadly...
    if (_incoming_attack != noone && _incoming_attack.is_lethal == true) {
        
        state = 3; // Trigger Death State
        
        // Clean up active hitbox if player is killed mid-swing
        if (instance_exists(_weapon_data.hitbox_obj_td)) {
            instance_destroy(_weapon_data.hitbox_obj_td);
        }
        
        // --- NEW: Clean up frozen projectile if killed mid-catch! ---
        if (is_catching == true && instance_exists(caught_projectile_id)) {
            instance_destroy(caught_projectile_id);
        }
    }
}

// ==========================================
// STATE 0: NORMAL MOVEMENT
// ==========================================
if (state == 0) {
    invincible = false;
    
    // Calculate Movement Vector
    var move_x = key_right - key_left; 
    var move_y = key_down - key_up;
    var move_mag = (move_x != 0 || move_y != 0); 
    var move_angle = point_direction(0, 0, move_x, move_y);
    
    // --- BACKWARD SPEED PENALTY ---
    var current_speed = move_speed;
    if (move_mag) {
        var input_angle_diff = abs(angle_difference(aim_dir, move_angle));
        if (input_angle_diff > 90) {
            current_speed = move_speed * 0.7; // 30% slower when walking backward
        }
    }
    
    hsp = lengthdir_x(current_speed * move_mag, move_angle);
    vsp = lengthdir_y(current_speed * move_mag, move_angle);

    // --- FIX FOR GETTING STUCK ON WALLS ---
    image_yscale = 1; 
    image_xscale = 1; 

    if (mouse_x > x) {
        visual_yscale = 1;  
    } else {
        visual_yscale = -1; 
    }

    // --- DASH AND DODGE ROLL LOGIC ---
    if (key_dash && rolls_left > 0) {
        rolls_left -= 1;
        
        if (dash_cooldown_timer <= 0) {
            dash_cooldown_timer = dash_cooldown_max;
        }
        
        dash_dir = (move_mag) ? move_angle : aim_dir;
        
        if (equipped_weapon_key == "brand_new_air_force" || global.player_b_powerup == "rising_sun_bandana") {
            state = 1;
            dash_timer = dash_duration;
            hsp = lengthdir_x(dash_speed, dash_dir); 
            vsp = lengthdir_y(dash_speed, dash_dir); 
            
            sprite_index = spr_charB_dashing;
            image_index = 0;
            image_speed = 1;
        } else {
            state = 1; 
            dash_timer = dash_duration + 34; 
            var roll_speed = 8; 
            hsp = lengthdir_x(roll_speed, dash_dir); 
            vsp = lengthdir_y(roll_speed, dash_dir); 
            
            sprite_index = spr_charB_dodgeroll;
            image_index = 0;
            image_speed = 1;
        }
    }

    // --- TRIGGER MELEE ATTACK ---
    if (key_attack) {
        state = 2; 
        attack_timer = _weapon_data.cooldown; 
        
        var _is_left_hand = false; 
        
        if (combo_step == 0) {
            sprite_index = spr_charB_hitting_r; 
            combo_step = 1;                     
            _is_left_hand = false;
        } else {
            sprite_index = spr_charB_hitting_l; 
            combo_step = 0;                     
            _is_left_hand = true;
        }
        
        combo_timer = 60; 
        image_index = 0;
        image_speed = 1;
        
        var _hitbox = instance_create_depth(
            x + lengthdir_x(_weapon_data.hitbox_width, aim_dir), 
            y + lengthdir_y(_weapon_data.hitbox_width, aim_dir), 
            depth - 1, _weapon_data.hitbox_obj_td 
        );
        
        _hitbox.image_angle = aim_dir; 
        
        if (_is_left_hand) {
            _hitbox.image_yscale = -1; 
        } else {
            _hitbox.image_yscale = 1;  
        }
        
        _hitbox.damage = _weapon_data.damage;
        _hitbox.knockdown_time = _weapon_data.knockdown_time;
        _hitbox.can_deflect = _weapon_data.can_deflect;
        _hitbox.can_cut = _weapon_data.can_cut;
        _hitbox.is_air_force = (equipped_weapon_key == "brand_new_air_force");
    }
    
    // --- TRIGGER THROW (Catch, Stored Throw, or Weapon Throw) ---
    if (key_throw) {
        
        // PRIORITY 1: Do we already have an item stored? THROW IT!
        if (stored_throwable != noone) {
            state = 2; 
            attack_timer = 50; 
            
            sprite_index = spr_charB_throwing;
            image_index = 0;
            image_speed = 1;
            
            is_throwing = true;
            throw_type = 1; // Mark this as a "Stored Throw"
        }
        
        // PRIORITY 2: Are our hands empty (Hand Wraps)? CATCH IT!
        else if (equipped_weapon_key == "hand_wraps") {
            var _catch_radius = 160; 
            var _incoming = collision_circle(x, y, _catch_radius, obj_brick_projectile, false, true);
            
            if (_incoming != noone && _incoming.is_lethal == true) {
                
                pending_catch_sprite = _incoming.sprite_index; 
                
                // --- THE VISUAL FIX: Disarm & Freeze! ---
                _incoming.is_lethal = false;      // It can no longer hurt us!
                _incoming.speed = 0;              // Stop it from flying past us
                caught_projectile_id = _incoming; // Remember this specific brick
                
                state = 2;
                attack_timer = 15; 
                
                var _catch_spr = asset_get_index("spr_charB_catching");
                if (_catch_spr != -1) {
                    sprite_index = _catch_spr;
                } else {
                    sprite_index = spr_charB_hitting_r; // <-- FIX: Safe Fallback!
                }
                
                image_index = 0;
                image_speed = 1;
                
                is_catching = true; 
            }
        }
        
        // PRIORITY 3: We have a weapon that can be thrown (Metal Bat)
        else if (_weapon_data.can_be_thrown) {
            state = 2; 
            attack_timer = 40; 
            
            sprite_index = spr_charB_throwing;
            image_index = 0;
            image_speed = 1;
            
            is_throwing = true;
            throw_type = 2; // Mark this as a "Weapon Throw"
        }
    }
} 

// ==========================================
// STATE 1: DASHING / ROLLING
// ==========================================
else if (state == 1) {
    invincible = true; 
    dash_timer -= 1;
    
    // Allow dash-cancel attacks!
    if (key_attack) {
        state = 2; 
        invincible = false; 
        attack_timer = _weapon_data.cooldown; 
        
        var _is_left_hand = false;
        
        if (combo_step == 0) {
            sprite_index = spr_charB_hitting_r; 
            combo_step = 1;                     
            _is_left_hand = false;
        } else {
            sprite_index = spr_charB_hitting_l; 
            combo_step = 0;                     
            _is_left_hand = true;
        }
        
        combo_timer = 60; 
        image_index = 0;
        image_speed = 1;
        
        // SPAWN DYNAMIC TOP-DOWN HITBOX
        var _hitbox = instance_create_depth(
            x + lengthdir_x(_weapon_data.hitbox_width, aim_dir), 
            y + lengthdir_y(_weapon_data.hitbox_width, aim_dir), 
            depth - 1, _weapon_data.hitbox_obj_td
        );
        
        _hitbox.image_angle = aim_dir;
        
        if (_is_left_hand) {
            _hitbox.image_yscale = -1; 
        } else {
            _hitbox.image_yscale = 1;  
        }
        
        // Pass dynamic weapon attributes
        _hitbox.damage = _weapon_data.damage;
        _hitbox.knockdown_time = _weapon_data.knockdown_time;
        _hitbox.can_deflect = _weapon_data.can_deflect;
        _hitbox.can_cut = _weapon_data.can_cut;
        _hitbox.is_air_force = (equipped_weapon_key == "brand_new_air_force");
    }
    else if (dash_timer <= 0) {
        state = 0;
        invincible = false;
        hsp = 0; 
        vsp = 0; 
    }
}

// ==========================================
// STATE 2: ATTACKING / THROW RECOVERY
// ==========================================
else if (state == 2) {
    invincible = false;
    
    var move_x = key_right - key_left; 
    var move_y = key_down - key_up;
    var move_mag = (move_x != 0 || move_y != 0); 
    var move_angle = point_direction(0, 0, move_x, move_y);
    
    var attack_move_speed = move_speed * 0.4; 
    
    hsp = lengthdir_x(attack_move_speed * move_mag, move_angle);
    vsp = lengthdir_y(attack_move_speed * move_mag, move_angle);

    // Lock physical scale to prevent hitbox jumping
    image_yscale = 1;
    image_xscale = 1;
    
    if (mouse_x > x) {
        visual_yscale = 1;  
    } else {
        visual_yscale = -1; 
    }
    
    if (image_index >= image_number - 1) {
        image_speed = 0;
    }
    
    // ==========================================
    // FRAME-PERFECT ANIMATION EXECUTION
    // ==========================================
    
    // 1. THROW EXECUTION (Triggers exactly on Frame 4)
    if (is_throwing == true && image_index >= 4) {
        
        // Note: Ensure "Character" is the exact spelling of your instance layer!
        var _thrown_wpn = instance_create_layer(x, y, "Character", obj_player_thrown_brick);
        _thrown_wpn.direction = aim_dir; 
        _thrown_wpn.image_angle = aim_dir; 
        
        // Apply stats based on WHAT we are throwing
        if (throw_type == 1) { // We threw a stored brick
            _thrown_wpn.speed = 25; 
            _thrown_wpn.knockdown_time = global.weapons.hand_wraps.knockdown_time; 
            _thrown_wpn.damage = 0; 
            _thrown_wpn.sprite_index = stored_throwable; 
            
            stored_throwable = noone; // Clear the UI slot NOW!
        } 
        else if (throw_type == 2) { // We threw the equipped bat
            _thrown_wpn.speed = 15; 
            _thrown_wpn.knockdown_time = _weapon_data.knockdown_time;
            _thrown_wpn.damage = _weapon_data.damage; 
            
            var _sprite_name = "spr_" + equipped_weapon_key + "_thrown";
            var _spr_asset = asset_get_index(_sprite_name);
            if (_spr_asset != -1) _thrown_wpn.sprite_index = _spr_asset;
            else _thrown_wpn.sprite_index = spr_MetalBat_Thrown;
            
            equipped_weapon_key = "hand_wraps"; // Empty hands NOW!
        }
        
        is_throwing = false; // Mark as finished so it doesn't shoot a machine-gun of bricks!
    }
    
// 2. CATCH EXECUTION
    if (is_catching == true) {
        
        // --- MAGNET EFFECT: Pull the brick smoothly into Character B's hands! ---
        if (instance_exists(caught_projectile_id)) {
            // Lerp pulls the brick 30% closer to the player every single frame
            caught_projectile_id.x = lerp(caught_projectile_id.x, x, 0.3);
            caught_projectile_id.y = lerp(caught_projectile_id.y, y, 0.3);
            
            // --- FIX 1: Bring it up from the ground! ---
            // Force the brick to render ABOVE the player's body and the floor
            // so it doesn't look like it's laying on the ground while being caught!
            caught_projectile_id.depth = depth - 1; 
        }
        
        // --- FIX 2: GameMaker frames start at 0! ---
        // If the catch frame is Frame 3, the image_index is 2!
        if (image_index >= 2) {
            
            // NOW we finally physically destroy the brick from the room!
            if (instance_exists(caught_projectile_id)) {
                instance_destroy(caught_projectile_id);
            }
            
            // Display the caught item in the bottom-right UI box
            stored_throwable = pending_catch_sprite; 
            is_catching = false; // Mark as finished
        }
    }
    
    // ==========================================
    // STATE EXIT (The Missing Fix!)
    // ==========================================
    attack_timer -= 1;
    if (attack_timer <= 0) {
        state = 0;
        image_speed = 1;
        
        // Resets in case an animation got interrupted
        is_throwing = false; 
        is_catching = false; 
    }
}

// ==========================================
// STATE 3: DOWN (DEFEATED)
// ==========================================
else if (state == 3) {
    hsp = 0;
    vsp = 0;
    
    if (sprite_index != spr_charB_down) {
        sprite_index = spr_charB_down;
        image_index = 0;
        image_speed = 1;
    }
    
    if (image_index >= image_number - 1) {
        image_speed = 0; 
        if (!instance_exists(obj_game_over_timer)) {
            instance_create_depth(x, y, 0, obj_game_over_timer); 
        }
    }
}

// ==========================================
// COLLISIONS (Top-Down)
// ==========================================
// Check horizontally
if (place_meeting(x + hsp, y, par_solid_td)) {
    while (!place_meeting(x + sign(hsp), y, par_solid_td)) x += sign(hsp);
    hsp = 0; 
}
x += hsp;

// Check vertically
if (place_meeting(x, y + vsp, par_solid_td)) {
    while (!place_meeting(x, y + sign(vsp), par_solid_td)) y += sign(vsp);
    vsp = 0;
} 
y += vsp;

// ==========================================
// DISTANCE-BASED DYNAMIC ANIMATION 
// ==========================================
// By placing this *after* collisions, we know exactly what actually happened!
if (state == 0) {
    
    if (x != xprevious || y != yprevious) {
        
        var actual_move_dir = point_direction(xprevious, yprevious, x, y);
        var visual_angle_diff = abs(angle_difference(aim_dir, actual_move_dir));
        
        if (visual_angle_diff > 90) {
            if (sprite_index != spr_charB_walking_backward) {
                sprite_index = spr_charB_walking_backward;
                image_index = 0;
            }
        } else {
            if (sprite_index != spr_charB_walking) {
                sprite_index = spr_charB_walking;
                image_index = 0;
            }
        }
        image_speed = 1; 
        
    } else {
        sprite_index = spr_charB_walking; 
        image_index = 0;
        image_speed = 0; 
    }
}