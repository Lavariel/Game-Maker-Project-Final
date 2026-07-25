if (mouse_check_button_pressed(mb_left) && can_attack) {
    is_attacking = true;
    can_attack = false;
    
    // Set a timer to reset the attack (using Alarm 0)
    alarm[0] = attack_cooldown; 
    
    // Determine the direction the player is facing (1 for right, -1 for left)
    var _facing = sign(image_xscale);
    if (_facing == 0) _facing = 1;
    
    // Spawn the short-range hitbox slightly in front of the player
    var _hitbox = instance_create_layer(x + (_facing * 15), y, "Instances", obj_HandWraps_Hitbox);
    _hitbox.image_xscale = _facing;
}