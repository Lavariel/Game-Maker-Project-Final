// obj_Thrown_Weapon - Collision Event with obj_Enemy_Parent

with (other) {
    // Check if enemy is alive and not already knocked down
    if (hp > 0 && state != "knocked_down") {
        state = "knocked_down";
        sprite_index = spr_Enemy_Downed;
        hspeed = 0; 
        
        // Apply the 4-second knockdown time from the bat
        alarm[1] = game_get_speed(gamespeed_fps) * other.knockdown_time; 
    }
}

// Convert the flying projectile into a physical dropped item
var _dropped_item = instance_create_layer(x, y, "Instances", obj_Dropped_MetalBat);
_dropped_item.vspeed = -3; // Give it a little bounce effect

// Destroy the projectile version
instance_destroy();