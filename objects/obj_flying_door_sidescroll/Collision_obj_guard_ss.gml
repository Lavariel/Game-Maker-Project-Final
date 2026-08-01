// obj_Flying_Door - Collision Event with obj_Enemy_Parent

with (other) {
    // The flying door acts as a lethal or heavy knockdown strike
    hp -= 99; 
    state = "dead";
}

// Optional: Destroy the door upon hitting a solid wall
if (place_meeting(x, y, obj_wall_td)) {
    instance_destroy();
}