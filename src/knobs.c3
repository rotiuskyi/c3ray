// Shared story state: the event log, edit focus and the "Props" panel widgets.
module c3ray;

import raylib6::rl;
import raygui::rg;
import std::math;
import std::io;

const int LOG_CAPACITY = 64;
const int LOG_LINE = 120;

char[LOG_LINE][LOG_CAPACITY] log_lines;
int log_count;

<* Append a line to the Actions panel. *>
fn void log_action(String format, args...)
{
	@pool()
	{
		String text = string::tformat(format, ...args);
		char* line = &log_lines[log_count % LOG_CAPACITY];
		int len = min((int)text.len, LOG_LINE - 1);
		// Do not cut a UTF-8 sequence in half.
		while (len < text.len && len > 0 && (text[len] & 0xC0) == 0x80) len--;
		for (int i = 0; i < len; i++) line[i] = text[i];
		line[len] = 0;
		log_count++;
	};
}

enum Edit
{
	NONE,
	FILTER,
	SINK_TEXT,
	SINK_SPIN,
	LABEL,
	BUTTON,
	TEXT,
	TEXT_LONG,
	VALUE,
	FLOAT,
	SPINNER,
	CYRILLIC,
}

// Only one control is being edited at a time.
Edit editing;
// Takes the focus on the next frame, so that the control that loses it, wherever it is
// drawn, sees the click and ends its editing first.
Edit edit_next;

// See csrc/raygui_impl.c.
extern fn bool text_input_editing() @cname("c3ray_text_input_editing");
extern fn void end_text_input() @cname("c3ray_end_text_input");
extern fn void text_cursor_to_end() @cname("c3ray_text_cursor_to_end");

// Set while a dropdown is open, so that controls below it ignore clicks.
bool dropdown_open;
// The list closes on mouse press but other controls fire on release, so they
// stay blocked until the click that closed it is over.
bool input_blocked;

fn void update_input_block()
{
	bool click_active = rl::is_mouse_button_down(LEFT) || rl::is_mouse_button_released(LEFT);
	input_blocked = dropdown_open || (input_blocked && click_active);
}

fn void toggle_edit(Edit id)
{
	if (editing == id)
	{
		editing = NONE;
	}
	else
	{
		edit_next = id;
	}
}

fn void update_edit_focus()
{
	if (edit_next == NONE) return;
	editing = edit_next;
	edit_next = NONE;
	// The control that lost the focus may have reset the cursor shared by text boxes.
	text_cursor_to_end();
}

fn void end_editing()
{
	editing = NONE;
	edit_next = NONE;
	end_text_input();
}

<* Text box that takes part in the edit focus; true when editing has just ended. *>
fn bool edit_box(Rect bounds, char[] buffer, Edit id)
{
	if (!rg::text_box(bounds, (ZString)buffer.ptr, (int)buffer.len, editing == id)) return false;
	bool ended = editing == id;
	toggle_edit(id);
	return ended;
}

fn ZString fmt(String format, args...) => (ZString)string::tformat_zstr(format, ...args);

fn RLColor style_color(RGGuiProperty prop)
{
	return rl::get_color((uint)rg::get_style(DEFAULT, prop));
}

// Vertical layout cursor of the right panel.
Rect knob_row;

fn void knobs_begin(Rect area)
{
	knob_row = { area.x, area.y, area.width, 22 };
}

fn Rect knob_next(ZString name)
{
	rg::label({ knob_row.x, knob_row.y, 92, 22 }, name);
	Rect r = { knob_row.x + 94, knob_row.y, knob_row.width - 94, 22 };
	knob_row.y += 28;
	return r;
}

fn void knob_bool(ZString name, bool* value)
{
	Rect r = knob_next(name);
	rg::check_box({ r.x, r.y + 3, 16, 16 }, *value ? (ZString)"on" : (ZString)"off", value);
}

fn void knob_float(ZString name, float* value, float lo, float hi)
{
	Rect r = knob_next(name);
	rg::slider_bar({ r.x, r.y + 3, r.width - 40, 16 }, "", fmt("%.2f", *value), value, lo, hi);
}

fn void knob_int(ZString name, int* value, int lo, int hi)
{
	Rect r = knob_next(name);
	float v = *value;
	rg::slider_bar({ r.x, r.y + 3, r.width - 40, 16 }, "", fmt("%d", *value), &v, lo, hi);
	*value = (int)(v + (v < 0 ? -0.5f : 0.5f));
}

<* Works for int and for enums backed by it. *>
macro void knob_choice(ZString name, ZString options, value)
{
	$assert $Typeof(*value)::size == int::size;
	rg::combo_box(knob_next(name), options, (int*)value);
}

fn void knob_text(ZString name, char[] buffer, Edit id)
{
	edit_box(knob_next(name), buffer, id);
}

struct SavedStyle
{
	RGGuiControl control;
	RGGuiProperty prop;
	int value;
}

SavedStyle[16] saved_styles;
int saved_count;

<* Set a style property until the end of the enclosing @styled block. *>
fn void push_style(RGGuiControl control, RGGuiProperty prop, int value)
{
	saved_styles[saved_count++] = { control, prop, rg::get_style(control, prop) };
	rg::set_style(control, prop, value);
}

fn void pop_styles(int count)
{
	while (saved_count > count)
	{
		SavedStyle* s = &saved_styles[--saved_count];
		rg::set_style(s.control, s.prop, s.value);
	}
}

<* Restores every style set with push_style() inside of the block. *>
macro @styled(;@body)
{
	int mark = saved_count;
	defer pop_styles(mark);
	@body();
}
