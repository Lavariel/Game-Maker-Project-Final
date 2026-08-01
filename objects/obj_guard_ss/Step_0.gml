// obj_guard_ss - Step Event

// --- DEATH CHECK ---
if (hp <= 0) {
    instance_destroy();
    exit; 
}

// --- FRAME INITIALIZATION ---
var is_dropping = false; // Determines if we should phase through platforms

// 1. GRAVITY
vsp += grv;

// 2. THE STATE MACHINE
switch (state) {
    
    // ==========================================
    // STATE 0: IDLE (Standing still)
    // ==========================================
    case 0:
        hsp = 0;
        state_timer--;
        
        if (state_timer <= 0) {
            state = 1;
            state_timer = irandom_range(180, 360); 
            facing_dir = choose(-1, 1);
        }
        break;

    // ==========================================
    // STATE 1: STROLLING (Casual patrol)
    // ==========================================
    case 1:
        hsp = walk_sp * facing_dir;
        var step_limit = 8; 
        
        var _wall_ahead = place_meeting(x + facing_dir, y, par_solid_ss) && place_meeting(x + facing_dir, y - step_limit, par_solid_ss);
        var _solid_ledge = !place_meeting(x + (facing_dir * 16), y + 24, par_solid_ss);
        var _plat_ledge = !place_meeting(x + (facing_dir * 16), y + 24, obj_oneway_platform);
        
        if (_wall_ahead || (_solid_ledge && _plat_ledge)) {
            facing_dir *= -1;
        }

        if (!never_stops) {
            state_timer--;
            if (state_timer <= 0) {
                state = 0;
                state_timer = irandom_range(120, 360); 
            }
        }
        break;

    // ==========================================
    // STATE 2: SMART CHASE (BUMPER-STAIR AI)
    // ==========================================
    case 2:
        if (instance_exists(obj_CharB)) {
            
            var dist_x = obj_CharB.x - x;
            var dist_y = obj_CharB.y - y;
            var dir = sign(dist_x);
            if (dir == 0) dir = facing_dir;

            // Environmental Physics Check
            var on_stairs = place_meeting(x, y + 24, par_stairs_ss); 
            var block_solid = collision_line(x, y - 16, obj_CharB.x, obj_CharB.y - 16, par_solid_ss, false, true);
            var block_plat  = collision_line(x, y - 16, obj_CharB.x, obj_CharB.y - 16, obj_oneway_platform, false, true);
            var path_blocked = (block_solid != noone) || (block_plat != noone);

            // IF PLAYER IS HIDING ON ANOTHER FLOOR
            if (path_blocked && abs(dist_y) > 48) {
                
                if (on_stairs) {
                    // WE ARE AT THE STAIRS! Feel which side goes downhill
                    var down_right = place_meeting(x + 32, y + 32, par_stairs_ss);
                    var down_left  = place_meeting(x - 32, y + 32, par_stairs_ss);
                    var down_dir = 0;

                    if (down_right && down_left) down_dir = sign(dist_x);
                    else if (down_right) down_dir = 1;
                    else if (down_left) down_dir = -1;
                    else down_dir = sign(dist_x);

                    if (dist_y > 0) { // Player is BELOW
                        dir = down_dir; // WALK DOWN THE SLOPE!
                        
                        // If standing on an orange platform, tell collisions to ignore it
                        if (place_meeting(x, y + 1, obj_oneway_platform)) {
                            is_dropping = true; 
                        }
                    } 
                    else { // Player is ABOVE
                        dir = -down_dir; // WALK UP THE SLOPE!
                    }
                } 
                else {
                    // SEARCH THE FLOOR FOR STAIRS
                    dir = facing_dir;
                    
                    var hit_wall = place_meeting(x + dir * chase_sp, y, par_solid_ss);
                    if (hit_wall) {
                        var is_slope = false;
                        for (var i = 1; i <= 8; i++) {
                            if (!place_meeting(x + dir * chase_sp, y - i, par_solid_ss)) {
                                is_slope = true; break;
                            }
                        }
                        if (!is_slope) {
                            dir = -dir; // Turn around!
                            facing_dir = dir;
                        }
                    }
                }
            }

            // 3. APPLY MOVEMENT
            hsp = dir * chase_sp;
            if (dir != 0) facing_dir = dir;

            // Stop jittering when right on top of the player
            if (!path_blocked && abs(dist_x) < chase_sp && abs(dist_y) < 48) {
                hsp = 0; 
            }
            
            // 4. THE PIN
            if (place_meeting(x, y, obj_CharB)) {
                state = 3;
                hsp = 0;
            }
        }
        break;

    // ==========================================
    // STATE 3: PINNING THE PLAYER
    // ==========================================
    case 3:
        hsp = 0;
        if (instance_exists(obj_CharB)) {
            obj_CharB.x = x;
            obj_CharB.is_pinned = true; 
        }
        break;

    // ==========================================
    // STATE 4: STUNNED / KNOCKED DOWN
    // ==========================================
    case 4:
        var _on_ground = (place_meeting(x, y + 1, par_solid_ss) || place_meeting(x, y + 1, obj_oneway_platform));
        if (_on_ground) hsp = lerp(hsp, 0, 0.15); 
        
        if (stun_timer > 0) {
            stun_timer--;
        } else {
            state = 2; 
            is_alerted = true;
        }
        break;
}

// 3. LINE OF SIGHT (Alert Check)
if (state == 0 || state == 1) {
    if (instance_exists(obj_CharB)) {
        var dist = distance_to_object(obj_CharB);
        if (dist < alert_distance && !collision_line(x, y, obj_CharB.x, obj_CharB.y, par_solid_ss, false, true)) {
            if (sign(obj_CharB.x - x) == facing_dir || dist < 50) { 
                state = 2; 
                is_alerted = true;
            }
        }
    }
}

// ==========================================
// 4. HORIZONTAL COLLISION & STAIRS (SLOPES)
// ==========================================
var step_limit = max(abs(hsp), 8); 
var was_on_ground = place_meeting(x, y + 1, par_solid_ss) || place_meeting(x, y + 1, obj_oneway_platform); 

// --- UPHILL STEP LOGIC ---
if (place_meeting(x + hsp, y, par_solid_ss)) {
    var yplus = 0;
    while (place_meeting(x + hsp, y - yplus, par_solid_ss) && yplus <= step_limit) {
        yplus += 1;
    }
    if (place_meeting(x + hsp, y - yplus, par_solid_ss)) {
        while (!place_meeting(x + sign(hsp), y, par_solid_ss)) {
            x += sign(hsp);
        }
        hsp = 0;
    } else {
        y -= yplus;
    }
}
x += hsp;

// --- DOWNHILL SNAP ---
// CRITICAL FIX: If we are actively dropping through a platform, ignore the platform check 
// so the engine is FORCED to snap us to the solid stairs underneath!
var plat_below = place_meeting(x, y + 1, obj_oneway_platform);
if (is_dropping) plat_below = false; 

if (was_on_ground && vsp >= 0 && !place_meeting(x, y + 1, par_solid_ss) && !plat_below) {
    var yminus = 0;
    while (!place_meeting(x, y + yminus, par_solid_ss) && yminus <= step_limit) {
        yminus += 1;
    }
    if (place_meeting(x, y + yminus, par_solid_ss)) {
        y += yminus - 1; 
    }
}

// ==========================================
// 5. VERTICAL COLLISION & PLATFORMS
// ==========================================
if (place_meeting(x, y + vsp, par_solid_ss)) {
    while (!place_meeting(x, y + sign(vsp), par_solid_ss)) {
        y += sign(vsp);
    }
    vsp = 0;
} 
else {
    var _platform = instance_place(x, y + vsp, obj_oneway_platform);
    
    if (_platform != noone && vsp > 0 && round(bbox_bottom) <= round(_platform.bbox_top) && !is_dropping) {
        while (!place_meeting(x, y + sign(vsp), obj_oneway_platform)) {
            y += sign(vsp);
        }
        vsp = 0;
    }
}
y += vsp;

// ==========================================
// 6. ANIMATION LOGIC
// ==========================================
if (state != 4) { 
    if (hsp != 0) image_xscale = sign(hsp); 
    else image_xscale = facing_dir; 
}

switch (state) {
    case 0: image_blend = c_white; break;  
    case 1: image_blend = c_yellow; break; 
    case 2: image_blend = c_red; break;     
    case 3: image_blend = c_purple; break;  
    case 4: image_blend = c_gray; break;    
}