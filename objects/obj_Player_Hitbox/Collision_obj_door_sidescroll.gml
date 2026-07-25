// obj_Player_Hitbox - Collision Event with obj_Door

if (is_air_force) {
    with (other) {
        // Turn the stationary door into a flying hitbox
        var _flying_door = instance_create_layer(x, y, "Instances", obj_Flying_Door);
        
        // Give it momentum based on the player's facing direction
        _flying_door.hspeed = sign(other.image_xscale) * 20; 
        
        // Destroy the original stationary door object
        instance_destroy();
    }
}