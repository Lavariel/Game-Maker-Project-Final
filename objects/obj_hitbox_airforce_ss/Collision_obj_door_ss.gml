// ONLY the Air Force kicks can do this!
with (other) {
    // Only rip the door off if it is currently closed (State 0)
    if (state == 0) {
        // Turn the stationary door into a flying hitbox
        var _flying_door = instance_create_layer(x, y, "Instances", obj_Flying_Door);
        
        // Give it massive momentum based on the player's facing direction
        _flying_door.hspeed = sign(other.image_xscale) * 20; 
        _flying_door.image_xscale = sign(other.image_xscale);
        
        // Destroy the original stationary door object
        instance_destroy();
    }
}