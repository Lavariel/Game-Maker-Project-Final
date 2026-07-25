if (choice_made == false) {
    
    // If the player presses '1' (FAST WEAPON)
    if (keyboard_check_pressed(ord("1"))) {
        global.weapon_equipped = true;
        global.attack_duration = 8;
        global.hitbox_scale = 0.8; // Short reach
        
        choice_made = true; // Closes the menu
    }
    
    // If the player presses '2' (HEAVY WEAPON)
    else if (keyboard_check_pressed(ord("2"))) {
        global.weapon_equipped = true;
        global.attack_duration = 20;
        global.hitbox_scale = 2; // Long reach
        
        choice_made = true; // Closes the menu
    }
}