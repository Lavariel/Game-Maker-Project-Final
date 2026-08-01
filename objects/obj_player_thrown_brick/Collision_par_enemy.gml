var _hit_enemy = other;

// ONLY hit them if the weapon is actively flying through the air!
if (speed > 0) {
    
    // Make sure the enemy is actually standing up
    if (_hit_enemy.state != 5 && _hit_enemy.state != "dead") {
        
        // Apply Lethal Damage (Metal Bat)
        if (damage > 0) {
            _hit_enemy.hp -= damage;
            // Trigger enemy death logic here...
        } 
        // Apply Non-Lethal Stun (Caught Brick / Hand Wraps)
        else if (knockdown_time > 0) {
            _hit_enemy.state = 5; // Trigger the Stun State we just built!
            _hit_enemy.stun_timer = knockdown_time * 60; // Convert seconds to frames
        }
        
        // Destroy the thrown weapon after it hits
        instance_destroy();
    }
}