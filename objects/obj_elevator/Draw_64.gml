// obj_Elevator - Draw GUI Event

if (state == "idle") exit; // Don't draw anything if the transition hasn't started

var _gui_w = display_get_gui_width();
var _gui_h = display_get_gui_height();

// Dark, corporate metallic gray to fit the Utopia City aesthetic
var _door_color = make_color_rgb(30, 30, 35); 
draw_set_color(_door_color);

// Draw Left Door
draw_rectangle(0, 0, door_width, _gui_h, false);

// Draw Right Door
draw_rectangle(_gui_w - door_width, 0, _gui_w, _gui_h, false);

// Draw the center seal line
if (door_width >= max_width) {
    draw_set_color(c_black);
    draw_line_width(_gui_w / 2, 0, _gui_w / 2, _gui_h, 4);
}

// Reset color
draw_set_color(c_white);