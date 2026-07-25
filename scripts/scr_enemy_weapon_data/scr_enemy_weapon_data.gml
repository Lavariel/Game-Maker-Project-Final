// scr_enemy_weapon_data
global.enemy_weapons = {
    
    // --- PROJECTILES ---
    brick: {
        type: "projectile",
        sprite: spr_brick_projectile,       // Make sure this matches your actual brick sprite name
        damage: 1,
        proj_speed: 40,          // Moved from start_speed
        friction: 0.75,           // Moved from brick Create Event
        is_spinning: true,       // Moved from brick Create Event
        spin_speed: 30,          // We will randomize the positive/negative in the object
        knockback: 4,            // Added for future melee/projectile standardization
        attack_cooldown: 120     // Moved from Thrower Step Event
    },
    
    // --- MELEE WEAPONS (From earlier) ---
    glass_bottle: {
        type: "melee",
    //    sprite: spr_glass_bottle,
        damage: 1,           
        duration: 10,        
        knockback: 2,
		range: 50,
        attack_cooldown: 45, 
        shatters: true      
    },
	
	 // --- MELEE WEAPONS (From earlier) ---
    unarmed: {
        type: "melee",
        damage: 0,           
        duration: 10,        
        knockback: 2,
		range: 50,
        attack_cooldown: 45, 
        shatters: false   
	}
};