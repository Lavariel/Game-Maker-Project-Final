// 1. Stick to the enemy who spawned it
if (creator != noone && instance_exists(creator)) {
    x = creator.x;
    y = creator.y;
} else {
    // If the enemy dies mid-swing, destroy the dangerous hitbox!
    instance_destroy(); 
}

// 2. Timeout / Lifespan
duration -= 1;
if (duration <= 0) {
    instance_destroy();
}