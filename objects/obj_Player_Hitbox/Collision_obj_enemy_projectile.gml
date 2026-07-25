// obj_Player_Hitbox - Collision Event with obj_Enemy_Projectile

with (other) {
    if (other.can_deflect) {
        // Reverse the bullet's direction and make it friendly
        hspeed = -hspeed;
        is_friendly = true; 
        image_xscale = -image_xscale;
    } else if (other.can_cut) {
        // Destroy the bullet outright, perhaps spawn a spark particle
        instance_destroy();
    }
}