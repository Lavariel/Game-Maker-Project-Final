// ==========================================
// 1. PRECISE PUSHER DETECTION 
// ==========================================
var _touching = instance_place(x, y, par_entity);

if (_touching == noone) {
    _touching = instance_place(x + 2, y, par_entity);
    if (_touching == noone) _touching = instance_place(x - 2, y, par_entity);
    if (_touching == noone) _touching = instance_place(x, y + 2, par_entity);
    if (_touching == noone) _touching = instance_place(x, y - 2, par_entity);
}

// --- NEW: THE PHYSICS SHIELD ---
// Check if the entity touching the door is an enemy actively peeking!
var _is_peeking = false;
if (_touching != noone && variable_instance_exists(_touching, "search_phase")) {
    if (_touching.search_phase == 2) _is_peeking = true;
}

// ==========================================
// 2. MOMENTUM PUSH (Universal Sprite Fix)
// ==========================================
// ONLY push if the door isn't broken, someone is touching it, they aren't peeking, 
// and the door isn't currently locked by a peek target!
if (!is_broken && _touching != noone && !_is_peeking && peek_target == noone) {
    var _push_dir = 0;
    
    // If the door is mostly closed, calculate which side the player is on
    if (abs(angle_difference(image_angle, closed_angle)) < 15) {
        var _dir = point_direction(x, y, _touching.x, _touching.y);
        var _diff = angle_difference(_dir, closed_angle);
        
        var _side = 0;
        
        // Automatically detects if your sprite is Vertical or Horizontal!
        if (sprite_get_height(sprite_index) > sprite_get_width(sprite_index)) {
            _side = sign(dcos(_diff)); // X-Axis Check (Left/Right) for Vertical Doors
        } else {
            _side = sign(dsin(_diff)); // Y-Axis Check (Top/Bottom) for Horizontal Doors
        }
        
        if (_side == 0) _side = 1; 
        
        // Always swing AWAY from the player, and multiply by the sprite scale!
        _push_dir = -_side * sign(image_xscale * image_yscale);
    } 
    else {
        // If already open, COMMIT to the open direction so you can walk through safely!
        _push_dir = sign(angle_difference(image_angle, closed_angle));
    }

    if (_touching.object_index == obj_player_topdown) {
        swingspeed = lerp(swingspeed, 12 * _push_dir, 0.3); 
        swinger = _touching.id;
    } else {
        swingspeed = lerp(swingspeed, 6 * _push_dir, 0.3); 
        swinger = _touching.id;
    }
}

// ==========================================
// B. PLAYER SMASH (The Door Breaker)
// ==========================================
var _attack = instance_place(x, y, obj_hitbox_handwraps_td);
if (_attack != noone && instance_exists(obj_player_topdown) && !is_broken) {
    var _dir = point_direction(x, y, obj_player_topdown.x, obj_player_topdown.y);
    var _diff = angle_difference(_dir, closed_angle);
    
    var _side = 0;
    
    // Apply the exact same Universal math to the smash!
    if (sprite_get_height(sprite_index) > sprite_get_width(sprite_index)) {
        _side = sign(dcos(_diff)); 
    } else {
        _side = sign(dsin(_diff)); 
    }
    
    if (_side == 0) _side = 1; 
    
    var _smash_dir = -_side * sign(image_xscale * image_yscale);
    
    swingspeed = 25 * _smash_dir; 
    is_broken = true;         
    swinger = obj_player_topdown.id;
    peek_target = noone; // Instantly shatter the enemy's grip if they were peeking!
}

// ==========================================
// 3. SPRING PHYSICS & PEEK OVERRIDE
// ==========================================
var _prev_angle = image_angle; 

if (peek_target != noone) {
    // OVERRIDE: If an enemy is peeking, lock to the target angle and KILL physics.
    // Adding closed_angle makes it safe to rotate the door in the Room Editor!
    image_angle = lerp(image_angle, closed_angle + peek_target, 0.1);
    swingspeed = 0;
} 
else {
    // Normal Spring Physics
    if (!is_broken && _touching == noone) {
        var _diff = angle_difference(closed_angle, image_angle);
        swingspeed += _diff * spring_tension;
    }

    swingspeed *= dampening;
    image_angle += swingspeed;
}

// ==========================================
// 4. DYNAMIC COLLISIONS & YIELDING
// ==========================================

// A. FURNITURE & WALL COLLISION
if (abs(angle_difference(closed_angle, image_angle)) > 10) {
    
    with (par_solid_td) {
        if (point_distance(bbox_left + 16, bbox_top + 16, other.x, other.y) < 48) {
            x += 10000; 
        }
    } 
    
    if (place_meeting(x, y, par_solid_td)) {
        image_angle = _prev_angle; 
        swingspeed = 0; 
    }
    
    with (par_solid_td) {
        if (x > 5000) { 
            x -= 10000; 
        }
    } 
}

// B. YIELD TO BODIES
var _hit_entity = instance_place(x, y, par_entity);

// Ignore body collisions if the door is being held firmly open by a peeking enemy!
if (_hit_entity != noone && peek_target == noone) {
    
    // 1. Lethal Knockdown Check
    if (abs(swingspeed) > 6 && swinger == obj_player_topdown.id && _hit_entity.object_index != obj_player_topdown) {
        // (Make sure this state matches however your enemy handles being knocked down)
        with (_hit_entity) { state = 3; } 
    }
    
    // 2. The Shoulder Catch
    var _closing_dir = sign(angle_difference(closed_angle, image_angle));
    if (sign(swingspeed) == _closing_dir) {
        image_angle = _prev_angle; 
        swingspeed = 0; 
    }
}