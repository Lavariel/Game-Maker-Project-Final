// Reverse the bullet's direction and make it friendly
with (other) {
    hspeed = -hspeed;
    is_friendly = true; 
    image_xscale = -image_xscale;
    
    // Optional: Turn the bullet blue/yellow to show it's deflected!
    image_blend = c_aqua; 
}

// Add a juicy spark effect at the point of deflection
effect_create_above(ef_spark, x, y, 1, c_yellow);