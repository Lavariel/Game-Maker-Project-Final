/// @description Draw Drop Shadow and Door

// 1. Draw the shadow (offset by x+2, y+3, colored black, 50% opacity)
draw_sprite_ext(sprite_index, image_index, x + 2, y + 3, image_xscale, image_yscale, image_angle, c_black, 0.5);

// 2. Draw the actual door
draw_sprite_ext(sprite_index, image_index, x, y, image_xscale, image_yscale, image_angle, image_blend, image_alpha);