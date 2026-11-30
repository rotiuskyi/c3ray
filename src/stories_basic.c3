module c3ray;

import raylib6::rl;
import raygui::rg;
import std::math;

bool sink_check = true;
bool sink_toggle;
int sink_group;
int sink_combo;
int sink_spin = 5;
float sink_slider = 40;
char[64] sink_text = "Edit me";
int sink_list_scroll;
int sink_list = 1;
RLColor sink_color = { 91, 178, 217, 255 };

fn void story_sink(Rect a)
{
	float x = a.x;
	float y = a.y;
	if (rg::button({ x, y, 120, 28 }, rg::icon_text(RGGuiIconName.FILE_SAVE, "Save"))) log_action("Button: Save");
	if (rg::toggle({ x + 130, y, 120, 28 }, "Toggle", &sink_toggle)) log_action("Toggle: %s", sink_toggle);
	if (rg::check_box({ x, y + 42, 18, 18 }, "CheckBox", &sink_check)) log_action("CheckBox: %s", sink_check);
	if (rg::toggle_group({ x, y + 74, 80, 26 }, "One;Two;Three", &sink_group)) log_action("ToggleGroup: %d", sink_group);
	if (rg::combo_box({ x, y + 112, 250, 26 }, "Low;Medium;High", &sink_combo)) log_action("ComboBox: %d", sink_combo);
	if (edit_box({ x, y + 150, 250, 26 }, &sink_text, SINK_TEXT)) log_action("TextBox: %s", (ZString)&sink_text);
	if (rg::spinner({ x, y + 188, 250, 26 }, null, &sink_spin, 0, 10, editing == SINK_SPIN)) toggle_edit(SINK_SPIN);
	rg::slider_bar({ x, y + 226, 210, 18 }, null, fmt("%.0f", sink_slider), &sink_slider, 0, 100);
	rg::progress_bar({ x, y + 256, 210, 18 }, null, "progress", &sink_slider, 0, 100);

	if (rg::list_view({ x + 290, y, 180, 150 }, "Apple;Banana;Cherry;Date;Elderberry;Fig", &sink_list_scroll, &sink_list))
	{
		log_action("ListView: %d", sink_list);
	}
	rg::color_picker({ x + 290, y + 170, 150, 150 }, null, &sink_color);
}

int label_align;
int label_valign = 1;
int label_wrap = 2;
char[96] label_text = "The quick brown fox jumps over the lazy dog. Labels can wrap onto several lines.";

fn void story_label(Rect a)
{
	Rect box = { a.x, a.y, min(a.width, 320f), 160 };
	rg::dummy_rec(box, "");
	@styled()
	{
		push_style(LABEL, TEXT_ALIGNMENT, label_align);
		push_style(DEFAULT, TEXT_ALIGNMENT_VERTICAL, label_valign);
		push_style(DEFAULT, TEXT_WRAP_MODE, label_wrap);
		rg::label({ box.x + 8, box.y + 8, box.width - 16, box.height - 16 }, (ZString)&label_text);
	};
}

fn void props_label()
{
	knob_text("Text", &label_text, LABEL);
	knob_choice("Align", "Left;Center;Right", &label_align);
	knob_choice("Vertical", "Top;Middle;Bottom", &label_valign);
	knob_choice("Wrap", "None;Char;Word", &label_wrap);
}

char[32] button_text = "Click me";
int button_width = 160;
int button_height = 36;
int button_border = 2;
int button_icon;
int button_align = 1;

fn void story_button(Rect a)
{
	@styled()
	{
		push_style(BUTTON, BORDER_WIDTH, button_border);
		push_style(BUTTON, TEXT_ALIGNMENT, button_align);
		ZString text = (ZString)&button_text;
		if (button_icon) text = rg::icon_text((RGGuiIconName)button_icon, text);
		if (rg::button({ a.x, a.y, button_width, button_height }, text)) log_action("Button: pressed");
	};

	// Every state side by side, regardless of the global state.
	float y = a.y + 140;
	rg::label({ a.x, y, 200, 20 }, "All states:");
	ZString[4] names = { "Normal", "Focused", "Pressed", "Disabled" };
	RGGuiState previous = rg::get_state();
	foreach (i, name : names)
	{
		rg::set_state((RGGuiState)i);
		rg::button({ a.x + (float)(i * 110), y + 26, 100, 30 }, name);
	}
	rg::set_state(previous);
}

fn void props_button()
{
	knob_text("Text", &button_text, BUTTON);
	knob_int("Icon id", &button_icon, 0, 255);
	knob_int("Width", &button_width, 20, 400);
	knob_int("Height", &button_height, 10, 120);
	knob_int("Border", &button_border, 0, 8);
	knob_choice("Align", "Left;Center;Right", &button_align);
}

fn void story_label_button(Rect a)
{
	if (rg::label_button({ a.x, a.y, 160, 24 }, "Open settings")) log_action("LabelButton: settings");
	if (rg::label_button({ a.x, a.y + 34, 160, 24 }, rg::icon_text(RGGuiIconName.FILE_OPEN, "Open file"))) log_action("LabelButton: file");
}

bool[3] toggles = { true, false, false };

fn void story_toggle(Rect a)
{
	ZString[3] names = { "Bold", "Italic", "Underline" };
	foreach (i, name : names)
	{
		if (rg::toggle({ a.x + (float)(i * 110), a.y, 100, 30 }, name, &toggles[i])) log_action("Toggle %s: %s", name, toggles[i]);
	}
}

int group_row;
int group_grid = 4;
int group_padding = 2;

fn void story_toggle_group(Rect a)
{
	@styled()
	{
		push_style(TOGGLE, GROUP_PADDING, group_padding);
		if (rg::toggle_group({ a.x, a.y, 100, 28 }, "Left;Center;Right", &group_row)) log_action("ToggleGroup row: %d", group_row);
		if (rg::toggle_group({ a.x, a.y + 70, 100, 28 }, "1;2;3\n4;5;6\n7;8;9", &group_grid)) log_action("ToggleGroup grid: %d", group_grid);
	};
}

fn void props_toggle_group()
{
	knob_int("Padding", &group_padding, 0, 20);
}

int switch_two;
int switch_three = 1;

fn void story_toggle_slider(Rect a)
{
	if (rg::toggle_slider({ a.x, a.y, 160, 28 }, "OFF;ON", &switch_two)) log_action("ToggleSlider: %d", switch_two);
	if (rg::toggle_slider({ a.x, a.y + 44, 300, 28 }, "Day;Week;Month", &switch_three)) log_action("ToggleSlider: %d", switch_three);
}

bool[3] checks = { true, false, false };
int check_size = 18;
int check_padding = 1;

fn void story_check_box(Rect a)
{
	@styled()
	{
		push_style(CHECKBOX, CHECK_PADDING, check_padding);
		ZString[3] names = { "Enable sound", "Show grid", "Autosave" };
		foreach (i, name : names)
		{
			Rect r = { a.x, a.y + (float)((int)i * (check_size + 12)), check_size, check_size };
			if (rg::check_box(r, name, &checks[i])) log_action("CheckBox %s: %s", name, checks[i]);
		}
	};
}

fn void props_check_box()
{
	knob_int("Size", &check_size, 10, 60);
	knob_int("Padding", &check_padding, 0, 8);
}

int combo_value;
int combo_button = 32;

fn void story_combo_box(Rect a)
{
	@styled()
	{
		push_style(COMBOBOX, COMBO_BUTTON_WIDTH, combo_button);
		if (rg::combo_box({ a.x, a.y, 240, 30 }, "Red;Green;Blue;Yellow", &combo_value)) log_action("ComboBox: %d", combo_value);
	};
}

fn void props_combo_box()
{
	knob_int("Button width", &combo_button, 20, 100);
}

int dropdown_value;
bool dropdown_up;
bool dropdown_no_arrow;

fn void story_dropdown(Rect a)
{
	@styled()
	{
		push_style(DROPDOWNBOX, DROPDOWN_ROLL_UP, (int)dropdown_up);
		push_style(DROPDOWNBOX, DROPDOWN_ARROW_HIDDEN, (int)dropdown_no_arrow);
		// Controls below the list are locked while it is open; the list is drawn last.
		if (input_blocked) rg::lock();
		if (rg::button({ a.x, a.y + 190, 220, 28 }, "Button near the list")) log_action("Button: pressed");
		if (!globals.locked) rg::unlock();

		int before = dropdown_value;
		if (rg::dropdown_box({ a.x, a.y + 150, 220, 30 }, "First;Second;Third;Fourth", &dropdown_value, dropdown_open))
		{
			dropdown_open = !dropdown_open;
			if (before != dropdown_value) log_action("DropdownBox: %d", dropdown_value);
		}
	};
}

fn void props_dropdown()
{
	knob_bool("Roll up", &dropdown_up);
	knob_bool("Hide arrow", &dropdown_no_arrow);
}
