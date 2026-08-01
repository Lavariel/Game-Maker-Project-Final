// obj_Elevator - Draw GUI Event

// Only draw the doors if the transition is active
if (state != "idle") {
    var _screen_w = display_get_gui_width();
    var _screen_h = display_get_gui_height();

    // Draw Left Elevator Panel
    draw_set_color(c_dkgray); // Dark metal color
    draw_rectangle(0, 0, door_width, _screen_h, false);

    // Draw Right Elevator Panel
    // (We start at the right edge and draw inwards based on door_width)
    draw_rectangle(_screen_w - door_width, 0, _screen_w, _screen_h, false);

    // Optional: Draw a line down the middle for the "seam" where doors meet
    if (door_width >= max_width - 10) {
        draw_set_color(c_black);
        draw_line_width(_screen_w / 2, 0, _screen_w / 2, _screen_h, 4);
    }

    // Reset color to white so it doesn't tint other UI elements!
    draw_set_color(c_white);
}