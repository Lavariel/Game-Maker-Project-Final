if (instance_exists(obj_player_topdown)) {
    x = obj_player_topdown.x;
    y = obj_player_topdown.y;
    
    // IT MUST BE image_angle HERE:
    image_angle = obj_player_topdown.aim_dir; 
    
} else {
    instance_destroy(); 
}