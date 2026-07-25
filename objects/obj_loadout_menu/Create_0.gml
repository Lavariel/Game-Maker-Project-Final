// obj_Loadout_Menu - Create Event

// Data
weapon_list = ["hand_wraps", "metal_bat", "brand_new_air_force", "tungsten_knuckle", "chipped_katana"];
powerup_list = ["energy_drink", "chewing_gum", "wristbands", "rising_sun_bandana", "eyes_of_the_tiger_headband"]; 

// Navigation
current_selection = 0;
menu_active = true;
menu_state = 0; // 0 = Weapon Select (Left), 1 = Power-Up Select (Right)

// UI Visuals
panel_width = 300;
panel_height = display_get_gui_height();
panel_x = 0; 
panel_right_x = display_get_gui_width() - panel_width; // For the right side

col_bg = c_black;
col_text = c_white;
col_highlight = c_fuchsia;