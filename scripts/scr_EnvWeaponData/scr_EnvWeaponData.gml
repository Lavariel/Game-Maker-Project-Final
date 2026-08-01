// scr_EnvWeaponData
global.env_weapons = {
    
    door_slam: {
        name: "Door Slam",
        base_damage: 0,           // Non-lethal by default
        lethal_damage: 99,        // Lethal ONLY with Brand-New Air Force
        knockdown_time: 1.5,        // Stuns for 3 seconds
        knockback_x: 12,          // Horizontal throw force
        knockback_y: -4,          // Vertical pop-up force
        reach: 96                 // The AoE pixel reach
    },
    
    power_line: {
        name: "Exposed Power Line",
        base_damage: 99,          // Lethal by default
        lethal_damage: 99,        
        knockdown_time: 0,        // No stun, just death
        knockback_x: 5,           // Slight jitter knockback
        knockback_y: -5,
        reach: 32                 // Small hazard radius
    }
    
    // Future ideas: explosive_barrel, ceiling_fan, steam_pipe...
}