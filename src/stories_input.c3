module c3ray;

import raylib6::rl;
import raygui::rg;
import std::math;

char[64] text_value = "Hello, raygui";
char[128] text_long = "A long value that does not fit into the box scrolls while you are editing it";
bool text_readonly;
int text_align;

fn void story_text_box(Rect a)
{
	@styled()
	{
		push_style(TEXTBOX, TEXT_READONLY, (int)text_readonly);
		push_style(TEXTBOX, TEXT_ALIGNMENT, text_align);
		if (edit_box({ a.x, a.y, 280, 30 }, &text_value, TEXT)) log_action("TextBox: %s", (ZString)&text_value);
		if (edit_box({ a.x, a.y + 46, 280, 30 }, &text_long, TEXT_LONG)) log_action("TextBox: %s", (ZString)&text_long);
	};
}

fn void props_text_box()
{
	knob_bool("Read only", &text_readonly);
	knob_choice("Align", "Left;Center;Right", &text_align);
}

int range_min;
int range_max = 100;
int value_int = 42;
int value_spin = 7;

fn void story_value_box(Rect a)
{
	if (rg::value_box({ a.x + 80, a.y, 160, 30 }, "Amount ", &value_int, range_min, range_max, editing == VALUE))
	{
		if (editing == VALUE) log_action("ValueBox: %d", value_int);
		toggle_edit(VALUE);
	}
}

fn void story_spinner(Rect a)
{
	int before = value_spin;
	if (rg::spinner({ a.x + 80, a.y, 160, 30 }, "Count ", &value_spin, range_min, range_max, editing == SPINNER))
	{
		toggle_edit(SPINNER);
	}
	if (before != value_spin) log_action("Spinner: %d", value_spin);
}

fn void props_range()
{
	knob_int("Min", &range_min, -100, 0);
	knob_int("Max", &range_max, 1, 200);
}

float value_float = 3.14;
char[32] value_float_text = "3.14";

fn void story_value_box_float(Rect a)
{
	if (rg::value_box_float({ a.x + 80, a.y, 160, 30 }, "Ratio ", (ZString)&value_float_text, &value_float, editing == FLOAT))
	{
		if (editing == FLOAT) log_action("ValueBoxFloat: %.4f", value_float);
		toggle_edit(FLOAT);
	}
	rg::label({ a.x + 80, a.y + 42, 200, 20 }, fmt("value = %.4f", value_float));
}

float slider_value = 50;
int slider_width = 260;
int slider_handle = 16;
int slider_padding = 1;

fn void story_slider(Rect a)
{
	@styled()
	{
		push_style(SLIDER, SLIDER_WIDTH, slider_handle);
		push_style(SLIDER, SLIDER_PADDING, slider_padding);
		if (rg::slider({ a.x + 40, a.y, slider_width, 24 }, "0", "100", &slider_value, 0, 100)) log_action("Slider: %.1f", slider_value);
		rg::label({ a.x + 40, a.y + 36, 200, 20 }, fmt("value = %.1f", slider_value));
	};
}

fn void story_slider_bar(Rect a)
{
	@styled()
	{
		push_style(SLIDER, SLIDER_WIDTH, slider_handle);
		push_style(SLIDER, SLIDER_PADDING, slider_padding);
		if (rg::slider_bar({ a.x + 40, a.y, slider_width, 24 }, "0", "100", &slider_value, 0, 100)) log_action("SliderBar: %.1f", slider_value);
		rg::label({ a.x + 40, a.y + 36, 200, 20 }, fmt("value = %.1f", slider_value));
	};
}

fn void props_slider()
{
	knob_float("Value", &slider_value, 0, 100);
	knob_int("Width", &slider_width, 60, 400);
	knob_int("Handle", &slider_handle, 4, 60);
	knob_int("Padding", &slider_padding, 0, 8);
}

float progress = 0.35;
bool progress_animate = true;
bool progress_reverse;

fn void story_progress(Rect a)
{
	if (progress_animate)
	{
		progress += rl::get_frame_time() * 0.25f;
		if (progress > 1) progress = 0;
	}
	@styled()
	{
		push_style(PROGRESSBAR, PROGRESS_SIDE, (int)progress_reverse);
		rg::progress_bar({ a.x + 40, a.y, 300, 24 }, "0%", "100%", &progress, 0, 1);
	};
	rg::label({ a.x + 40, a.y + 36, 200, 20 }, fmt("%d%%", (int)(progress * 100)));
}

fn void props_progress()
{
	knob_bool("Animate", &progress_animate);
	knob_float("Value", &progress, 0, 1);
	knob_bool("Right to left", &progress_reverse);
}
