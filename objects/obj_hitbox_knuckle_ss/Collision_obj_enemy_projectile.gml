// Slice the bullet in half (destroy it)
with (other) {
    instance_destroy();
}

// Play a slicing sound and a spark
// audio_play_sound(snd_sword_ting, 1, false);
effect_create_above(ef_spark, x, y, 1, c_white);