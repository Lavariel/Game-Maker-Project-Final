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
    // and grabs its specific ID so we can check its variables!
    var _incoming_attack = instance_place(x, y, par_enemy_attack);
    
    // If an attack is touching us, AND that specific attack is currently deadly...
    if (_incoming_attack != noone && _incoming_attack.is_lethal == true) {
        
        state = 3; // Trigger Death State
        
        if (instance_exists(obj_Player_Hitbox)) {
            instance_destroy(obj_Player_Hitbox);
        }
        
        // OPTIONAL: If it was a projectile, destroy it so it doesn't pass through his body
        // if (_incoming_attack.object_index == obj_brick_projectile) {
        //     instance_destroy(_incoming_attack);
        // }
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
        // Compare where we are aiming vs where we are moving
        var input_angle_diff = abs(angle_difference(aim_dir, move_angle));
        
        // If the difference is > 90, we are moving backward. (Exactly 90 is side-stepping)
        if (input_angle_diff > 90) {
            current_speed = move_speed * 0.7; // 30% slower when walking backward
        }
    }
    
    hsp = lengthdir_x(current_speed * move_mag, move_angle);
    vsp = lengthdir_y(current_speed * move_mag, move_angle);

    // --- FIX FOR GETTING STUCK ON WALLS ---
    // Keep physical collision box completely locked so it never shifts!
    image_yscale = 1; 
    image_xscale = 1; 

    // Use a custom variable to handle the visual flip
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
            dash_timer = dash_duration + 5; 
            var roll_speed = 12; 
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
            depth - 1, obj_Player_Hitbox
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
    
    // --- TRIGGER THROW ---
    if (key_throw) {
        if (stored_throwable != noone) {
            stored_throwable = noone; 
        } 
        else if (_weapon_data.can_be_thrown) {
            state = 2; 
            attack_timer = 15; 
            
            sprite_index = spr_charB_throwing;
            image_index = 0;
            image_speed = 1;
            
            var _thrown_bat = instance_create_layer(x, y, "Instances", obj_Thrown_Weapon);
            _thrown_bat.direction = aim_dir; 
            _thrown_bat.speed = 15; 
            _thrown_bat.image_angle = aim_dir; 
            _thrown_bat.sprite_index = spr_MetalBat_Thrown;
            _thrown_bat.knockdown_time = _weapon_data.knockdown_time;
            
            equipped_weapon_key = "hand_wraps"; 
        }
    }
} 

// ==========================================
// STATE 1: DASHING / ROLLING
// ==========================================
else if (state == 1) {
    invincible = true; 
    dash_timer -= 1;
    
    if (key_attack) {
        state = 2; 
        invincible = false; 
        attack_timer = _weapon_data.cooldown; 
        
        if (combo_step == 0) {
            sprite_index = spr_charB_hitting_r; 
            combo_step = 1;                     
        } else {
            sprite_index = spr_charB_hitting_l; 
            combo_step = 0;                     
        }
        
        combo_timer = 60; 
        image_index = 0;
        image_speed = 1;
        
        var _hitbox = instance_create_depth(
            x + lengthdir_x(_weapon_data.hitbox_width, aim_dir), 
            y + lengthdir_y(_weapon_data.hitbox_width, aim_dir), 
            depth - 1, obj_Player_Hitbox
        );
        _hitbox.image_angle = aim_dir;
        _hitbox.damage = _weapon_data.damage;
        _hitbox.knockdown_time = _weapon_data.knockdown_time;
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
    
    attack_timer -= 1;
    if (attack_timer <= 0) {
        state = 0;
        image_speed = 1; 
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
    
    // If our current X or Y is different from where we started this frame, we moved.
    if (x != xprevious || y != yprevious) {
        
        // Find out what direction we ACTUALLY traveled (this factors in wall-sliding gracefully!)
        var actual_move_dir = point_direction(xprevious, yprevious, x, y);
        var visual_angle_diff = abs(angle_difference(aim_dir, actual_move_dir));
        
        // If the angle diff is > 90, we are dragging backward
        if (visual_angle_diff > 90) {
            if (sprite_index != spr_charB_walking_backward) {
                sprite_index = spr_charB_walking_backward;
                image_index = 0;
            }
        } else {
            // Moving Forward or Side-Stepping
            if (sprite_index != spr_charB_walking) {
                sprite_index = spr_charB_walking;
                image_index = 0;
            }
        }
        image_speed = 1; // Play the chosen animation
        
    } else {
        // We pressed keys, but the wall blocked us entirely (x == xprevious)
        sprite_index = spr_charB_walking; // Switch this to spr_charB_idle if you have one!
        image_index = 0;
        image_speed = 0; // Freeze the frame
    }
}