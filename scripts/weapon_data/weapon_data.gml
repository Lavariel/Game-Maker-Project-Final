// scr_WeaponData
global.weapons = {
    hand_wraps: {
        name: "Hand Wraps",
        damage: 0,
        knockdown_time: 3,
        cooldown: 12,
        hitbox_width: 15, 
        can_be_thrown: false,
		can_cut: false,
		can_deflect: false,
        max_rolls: 2,
        hitbox_obj: obj_hitbox_handwraps_ss, // Dedicated Object
		hitbox_obj_td: obj_hitbox_handwraps_td
    },
    metal_bat: {
        name: "Metal Bat",
        damage: 0,
        knockdown_time: 4,
        cooldown: 25,     
        hitbox_width: 30, 
        can_be_thrown: true,
		can_cut: false,
		can_deflect: false,
        max_rolls: 1,
        hitbox_obj: obj_hitbox_metalbat_ss// Dedicated Object
    },
    brand_new_air_force: {
        name: "Brand-New Air Force", 
        damage: 0, 
        knockdown_time: 3, 
        cooldown: 15, 
        hitbox_width: 20, 
        can_be_thrown: false, 
		can_cut: false,
		can_deflect: false,
        max_rolls: 2,
        hitbox_obj: obj_hitbox_airforce_ss // Dedicated Object
    },
    tungsten_knuckle: {
        name: "Tungsten Knuckle", 
        damage: 99, 
        knockdown_time: 0, 
        cooldown: 20, 
        hitbox_width: 15, 
        can_be_thrown: false, 
		can_cut: false,
		can_deflect: true,
        max_rolls: 1,
        hitbox_obj: obj_hitbox_knuckle_ss // Dedicated Object
    },
    chipped_katana: {
        name: "Chipped Katana", 
        damage: 99, 
        knockdown_time: 0, 
        cooldown: 18,
        hitbox_width: 40,
        can_be_thrown: false, 
		can_cut: true,
		can_deflect: false,
        max_rolls: 1,
        hitbox_obj: obj_hitbox_katana_ss // Dedicated Object
    }
}