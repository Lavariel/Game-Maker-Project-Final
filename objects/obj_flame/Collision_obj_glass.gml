/// @description Block flames if glass is intact

// If the glass has NOT been broken yet...
if (!other.is_broken) {
    // The flame hits the glass and stops.
    instance_destroy(); 
    
    // Optional: You could spawn a small smoke particle here 
    // to show the flame dissipating against the glass.
}

// If the glass IS broken, this code does nothing. 
// The flame simply ignores the collision and passes right through the shattered window!