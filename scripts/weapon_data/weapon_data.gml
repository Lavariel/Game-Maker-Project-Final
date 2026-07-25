// scr_WeaponData
global.weapons = {
    hand_wraps: {
        name: "Hand Wraps",
        damage: 1,
        knockdown_time: 3,
        cooldown: 12,
        hitbox_width: 15, // Short range
        can_be_thrown: false,
		can_deflect: false,
		can_cut: false,
		max_rolls: 2
    },
    metal_bat: {
        name: "Metal Bat",
        damage: 2,
        knockdown_time: 4,
        cooldown: 25,     // Slower, heavier swing
        hitbox_width: 30, // Longer range
        can_be_thrown: true,
		can_deflect: false,
		can_cut: false,
		max_rolls: 1
    },
	brand_new_air_force: {
        name: "Brand-New Air Force", 
		damage: 1, 
		knockdown_time: 3, 
		cooldown: 15, 
		hitbox_width: 20, 
		can_be_thrown: false, 
		can_deflect: false, 
		can_cut: false,
		max_rolls: 2
    },
    tungsten_knuckle: {
        name: "Tungsten Knuckle", 
		damage: 99, 
		knockdown_time: 0, 
		cooldown: 20, 
		hitbox_width: 15, 
		can_be_thrown: false, 
		can_deflect: true, 
		can_cut: false,
		max_rolls: 1
    },
    chipped_katana: {
        name: "Chipped Katana", 
		damage: 99, 
		knockdown_time: 0, 
		cooldown: 18,
		hitbox_width: 40,
		can_be_thrown: false, 
		can_deflect: false, 
		can_cut: true,
		max_rolls: 1
    }
}