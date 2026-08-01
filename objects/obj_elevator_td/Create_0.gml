/// @description Elevator Setup (Spawning Solid Doors)

state = 0; 
outer_open = 0;
inner_open = 0;
door_speed = 0.02;
max_slide = 64;

open_radius = 200;   // How close the player must be to trigger opening
trigger_radius = 16; // How close to lock them inside
player_locked = false;

// ==========================================
// SPAWN SOLID PHYSICAL DOORS
// ==========================================
// Replace "Instances_Doors" with whatever layer you want them on
var _layer = "Elevator"; 

// 1. Right Outer Door
door_out_r = instance_create_layer(x, y, _layer, obj_elevator_door_panel);
door_out_r.sprite_index = spr_elevator_outer;
door_out_r.image_angle = image_angle; // Match elevator rotation

// 2. Left Outer Door (Flipped)
door_out_l = instance_create_layer(x, y, _layer, obj_elevator_door_panel);
door_out_l.sprite_index = spr_elevator_outer;
door_out_l.image_angle = image_angle;
door_out_l.image_xscale = -1; // Flip the collision box and sprite

// 3. Right Inner Door
door_in_r = instance_create_layer(x, y, _layer, obj_elevator_door_panel);
door_in_r.sprite_index = spr_elevator_inner;
door_in_r.image_angle = image_angle;

// 4. Left Inner Door (Flipped)
door_in_l = instance_create_layer(x, y, _layer, obj_elevator_door_panel);
door_in_l.sprite_index = spr_elevator_inner;
door_in_l.image_angle = image_angle;
door_in_l.image_xscale = -1;

