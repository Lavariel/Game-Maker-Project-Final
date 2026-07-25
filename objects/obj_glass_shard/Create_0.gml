/// @description Initialize Shard Physics

// We will set the specific direction when the bullet creates the shard, 
// but we want a random speed for that explosive "pop"
speed = random_range(4, 10); 

// Friction is the secret ingredient! It slows the shard down every frame 
// so it slides and eventually stops on the floor.
friction = 0.4; 

// Give it a random rotation and slightly random size for variety
image_angle = random(360);
image_xscale = random_range(0.5, 1.2);
image_yscale = image_xscale;

// Depth sorting (using the same trick we used for furniture!)
//depth = -y;