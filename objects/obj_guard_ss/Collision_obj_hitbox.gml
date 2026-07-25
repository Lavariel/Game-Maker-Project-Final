// Take 1 damage
hp -= 1;

// IF this hit kills the enemy...
if (hp <= 0) {
    // Increase combo
    global.combo += 1;
    
    // Reset the combo timer so the player has 2 seconds to find the next guy
    global.combo_timer = global.combo_timer_max;
    
    // Add to score (Base 100 points, plus 50 extra for every hit in the combo!)
    global.player_score += 100 + (global.combo * 50);
}