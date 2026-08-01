// 1. Get Player Inputs (MUST be at the very top of the Step Event!)
var key_left = keyboard_check(vk_left) or keyboard_check(ord("A"));
var key_right = keyboard_check(vk_right) or keyboard_check(ord("D"));
var key_jump = keyboard_check_pressed(vk_space);
var key_dash = keyboard_check_pressed(vk_shift);
var key_attack = mouse_check_button_pressed(mb_left); 

// Cool down the dash timer over time
if (dash_cooldown_timer > 0) {
    dash_cooldown_timer -= 1;
}

// ==========================================
// STATE 0: NORMAL MOVEMENT
// ==========================================
if (state == 0) {
    // Horizontal Movement
    var move_dir = key_right - key_left; 
    hsp = move_dir * move_speed;
    
    if (move_dir != 0) {
        facing = move_dir; 
    }
    
    // Apply Gravity
    vsp += gravity_force;

    // Jumping
    if (place_meeting(x, y + 1, obj_wall_td)) {
        if (key_jump) {
            vsp = jump_speed;
        }
    }
    
// Trigger Dash (Only if cooldown is 0!)
    if (key_dash && dash_cooldown_timer <= 0) {
        state = 1;
        dash_timer = dash_duration;
        dash_cooldown_timer = dash_cooldown_max; // Start the 3-second cooldown!
        
        // Dash in the direction we are holding, or default to facing direction
        if (move_dir != 0) {
            hsp = move_dir * dash_speed;
        } else {
            // If standing still, dash to the right by default
            hsp = dash_speed; 
        }
        
        vsp = 0; // Suspend gravity during the dash!
    } // <-- DASH BLOCK CLOSES HERE

// Triggering an Attack (Side-Scrolling)
    if (key_attack && global.weapon_equipped == true) {
        state = 2; 
        attack_timer = global.attack_duration; // Uses GLOBAL speed
        
        var hitbox = instance_create_depth(x, y, depth - 1, obj_hitbox);
        
        // Multiplies the global size by your facing direction
        hitbox.image_xscale = global.hitbox_scale * facing; 
    }
} 

// ==========================================
// STATE 1: DASHING
// ==========================================
else if (state == 1) {
    // Count down the timer
    dash_timer -= 1;
    
    // Keep vertical speed at 0 so we dash in a straight horizontal line
    vsp = 0; 
    
// Triggering an Attack (Side-Scrolling)
    if (key_attack && global.weapon_equipped == true) {
        state = 2; 
        attack_timer = global.attack_duration; // Uses GLOBAL speed
        
        var hitbox = instance_create_depth(x, y, depth - 1, obj_hitbox);
        
        // Multiplies the global size by your facing direction
        hitbox.image_xscale = global.hitbox_scale * facing; 
    }
    // When the timer hits 0, go back to normal movement
    else if (dash_timer <= 0) {
        state = 0;
        hsp = 0; // Stop the dash momentum
    }
}

// ==========================================
// STATE 2: ATTACKING
// ==========================================
else if (state == 2) {
    // 1. Apply Gravity so we still fall naturally
    vsp += gravity_force; 
    
    // 2. MOMENTUM CHECK: Only stop horizontal movement IF we are on the ground!
    if (place_meeting(x, y + 1, obj_wall_td)) {
        hsp = 0; // Heavy, grounded swing
    } 
    // (If we are not on the ground, the game ignores hsp = 0 and lets us fly through the air!)
    
    // 3. Count down the attack timer
    attack_timer -= 1;
    
    // 4. When the attack is over, go back to normal
    if (attack_timer <= 0) {
        state = 0;
    }
}

// ==========================================
// COLLISIONS & MOVEMENT (Applies to ALL states)
// ==========================================
// Horizontal Collision
if (place_meeting(x + hsp, y, obj_wall_td)) {
    while (!place_meeting(x + sign(hsp), y, obj_wall_td)) {
        x += sign(hsp);
    }
    hsp = 0; 
}
x += hsp;

// Vertical Collision
if (place_meeting(x, y + vsp, obj_wall_td)) {
    while (!place_meeting(x, y + sign(vsp), obj_wall_td)) {
        y += sign(vsp);
    }
    vsp = 0; 
}
y += vsp;
