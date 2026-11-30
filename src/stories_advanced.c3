module c3ray;

import raylib6::rl;
import raygui::rg;
import std::math;

int list_scroll;
int list_active = -1;
int list_ex_scroll;
int list_ex_active = -1;
int list_item_h = 28;
bool list_left;

fn void push_list_style()
{
	push_style(LISTVIEW, LIST_ITEMS_HEIGHT, list_item_h);
	push_style(LISTVIEW, SCROLLBAR_SIDE, list_left ? rg::SCROLLBAR_LEFT_SIDE : rg::SCROLLBAR_RIGHT_SIDE);
}

fn void story_list_view(Rect a)
{
	@styled()
	{
		push_list_style();
		if (rg::list_view({ a.x, a.y, 240, 240 }, "Alpha;Bravo;Charlie;Delta;Echo;Foxtrot;Golf;Hotel;India;Juliett;Kilo;Lima",
			&list_scroll, &list_active)) log_action("ListView: %d", list_active);
	};
}

ZString[*] list_items = { "Mercury", "Venus", "Earth", "Mars", "Jupiter", "Saturn", "Uranus", "Neptune", "Pluto", "Ceres", "Eris" };

fn void story_list_view_ex(Rect a)
{
	@styled()
	{
		push_list_style();
		int focus = -1;
		if (rg::list_view_ex({ a.x, a.y, 240, 240 }, &list_items, &list_ex_scroll, &list_ex_active, &focus))
		{
			log_action("ListViewEx: %d", list_ex_active);
		}
		rg::label({ a.x + 260, a.y, 200, 20 }, fmt("Hovered: %d", focus));
		rg::label({ a.x + 260, a.y + 24, 200, 20 }, fmt("Selected: %d", list_ex_active));
	};
}

fn void props_list()
{
	knob_int("Item height", &list_item_h, 16, 60);
	knob_bool("Left scrollbar", &list_left);
}

bool message_shown = true;

fn void story_message_box(Rect a)
{
	if (!message_shown)
	{
		if (rg::button({ a.x, a.y, 140, 28 }, "Show message")) message_shown = true;
		return;
	}
	int button = -1;
	if (rg::message_box({ a.x, a.y, 340, 150 }, "#191# Confirm", "Do you want to save the changes?", "Save;Discard;Cancel", &button))
	{
		message_shown = false;
		log_action("MessageBox: button %d%s", button, button == 0 ? " (closed)" : "");
	}
}

bool prompt_shown = true;
bool prompt_secret;
bool prompt_reveal;
char[32] prompt_text;

fn void story_text_input_box(Rect a)
{
	if (!prompt_shown)
	{
		if (rg::button({ a.x, a.y, 140, 28 }, "Show prompt")) prompt_shown = true;
		return;
	}
	int button = -1;
	if (rg::text_input_box({ a.x, a.y, 340, 170 }, "#2# Save file as...", "File name:", &prompt_text, 32, "OK;Cancel",
		&button, prompt_secret ? &prompt_reveal : null))
	{
		prompt_shown = false;
		if (prompt_secret)
		{
			log_action("TextInputBox: button %d", button);
		}
		else
		{
			log_action("TextInputBox: button %d, text '%s'", button, (ZString)&prompt_text);
		}
	}
}

fn void props_text_input_box()
{
	knob_bool("Secret", &prompt_secret);
}

RLColor picked = { 91, 178, 217, 255 };
RLVector3 picked_hsv = { 200, 0.6, 0.85 };
float picked_alpha = 0.75;
float picked_hue = 200;

// Not every color control returns CHANGED, so stories compare the value. The mouse
// check skips the rounding drift of the RGB/HSV round trip.
fn bool dragged() => rl::is_mouse_button_down(rl::RLMouseButton.LEFT);

fn void swatch(float x, float y, RLColor color)
{
	rl::draw_rectangle_rec({ x, y, 80, 50 }, color);
	rl::draw_rectangle_lines_ex({ x, y, 80, 50 }, 1, style_color(RGGuiProperty.BORDER_COLOR_NORMAL));
	rg::label({ x, y + 56, 180, 20 }, fmt("#%02X%02X%02X", color[0], color[1], color[2]));
}

fn void story_color_picker(Rect a)
{
	RLColor before = picked;
	rg::color_picker({ a.x, a.y, 220, 220 }, null, &picked);
	if (dragged() && before != picked) log_color("ColorPicker", picked);
	swatch(a.x + 270, a.y, picked);
}

fn void log_color(String name, RLColor c)
{
	log_action("%s: #%02X%02X%02X", name, c[0], c[1], c[2]);
}

fn void story_color_panel(Rect a)
{
	RLColor before = picked;
	rg::color_panel({ a.x, a.y, 220, 220 }, null, &picked);
	if (dragged() && before != picked) log_color("ColorPanel", picked);
	swatch(a.x + 250, a.y, picked);
}

fn void story_color_alpha(Rect a)
{
	float before = picked_alpha;
	rg::color_bar_alpha({ a.x, a.y, 300, 24 }, null, &picked_alpha);
	if (dragged() && before != picked_alpha) log_action("ColorBarAlpha: %.2f", picked_alpha);
	rg::label({ a.x, a.y + 36, 200, 20 }, fmt("alpha = %.2f", picked_alpha));
	rl::draw_rectangle_rec({ a.x, a.y + 66, 80, 50 }, picked.fade(picked_alpha));
}

fn void story_color_hue(Rect a)
{
	float before = picked_hue;
	rg::color_bar_hue({ a.x, a.y, 24, 220 }, null, &picked_hue);
	if (dragged() && before != picked_hue) log_action("ColorBarHue: %.0f", picked_hue);
	rg::label({ a.x + 50, a.y, 200, 20 }, fmt("hue = %.0f", picked_hue));
	swatch(a.x + 50, a.y + 30, rl::color_from_hsv(picked_hue, 1, 1));
}

fn void story_color_picker_hsv(Rect a)
{
	RLVector3 before = picked_hsv;
	rg::color_picker_hsv({ a.x, a.y, 220, 220 }, null, &picked_hsv);
	if (dragged() && before != picked_hsv) log_hsv("ColorPickerHSV");
	draw_hsv(a.x + 270, a.y);
}

fn void story_color_panel_hsv(Rect a)
{
	RLVector3 before = picked_hsv;
	rg::color_panel_hsv({ a.x, a.y, 220, 220 }, null, &picked_hsv);
	if (dragged() && before != picked_hsv) log_hsv("ColorPanelHSV");
	draw_hsv(a.x + 250, a.y);
}

fn void log_hsv(String name)
{
	log_action("%s: %.0f, %.2f, %.2f", name, picked_hsv[0], picked_hsv[1], picked_hsv[2]);
}

fn void draw_hsv(float x, float y)
{
	swatch(x, y, rl::color_from_hsv(picked_hsv[0], picked_hsv[1], picked_hsv[2]));
	rg::label({ x, y + 80, 200, 20 }, fmt("H %.0f  S %.2f  V %.2f", picked_hsv[0], picked_hsv[1], picked_hsv[2]));
}

const int ICON_COUNT = 256;
int icon_size = 28;
int icon_scale = 1;
int icon_first = 1;

fn void story_icons(Rect a)
{
	rg::set_icon_scale(icon_scale);
	int cols = max((int)(a.width / (float)(icon_size + 2)), 1);
	int rows = max((int)(a.height / (float)(icon_size + 2)), 1);
	for (int i = 0; i < cols * rows && icon_first + i <= ICON_COUNT; i++)
	{
		int id = icon_first + i;
		Rect r = { a.x + (float)((i % cols) * (icon_size + 2)), a.y + (float)((i / cols) * (icon_size + 2)), icon_size, icon_size };
		if (rg::button(r, rg::icon_text((RGGuiIconName)id, null))) log_action("Icon: #%d#", id);
	}
	rg::set_icon_scale(1);
}

fn void props_icons()
{
	knob_int("First id", &icon_first, 1, ICON_COUNT);
	knob_int("Cell size", &icon_size, 20, 64);
	knob_int("Scale", &icon_scale, 1, 4);
}

fn void story_tooltip(Rect a)
{
	ZString[3] names = { "New", "Open", "Save" };
	ZString[3] tips = { "Create a new file", "Open an existing file", "Save the current file" };
	if (globals.tooltips) rg::enable_tooltip();
	// Tooltips are drawn by the hovered control, so draw that one last.
	int hovered = -1;
	foreach (i, name : names)
	{
		Rect r = { a.x + (float)(i * 110), a.y, 100, 30 };
		if (rl::check_collision_point_rec(rl::get_mouse_position(), r)) { hovered = (int)i; continue; }
		rg::set_tooltip(null);
		rg::button(r, name);
	}
	if (hovered < 0) return;
	rg::set_tooltip(tips[hovered]);
	if (rg::button({ a.x + (float)(hovered * 110), a.y, 100, 30 }, names[hovered])) log_action("Button: %s", names[hovered]);
}

fn void story_style(Rect a)
{
	ZString[3] cols = { "Border", "Base", "Text" };
	ZString[4] rows = { "Normal", "Focused", "Pressed", "Disabled" };
	foreach (c, name : cols) rg::label({ a.x + 90 + (float)(c * 120), a.y, 110, 20 }, name);
	foreach (r, name : rows)
	{
		float y = a.y + 28 + (float)(r * 54);
		rg::label({ a.x, y, 90, 40 }, name);
		for (int c = 0; c < 3; c++)
		{
			// Base properties are ordered border, base, text for each state.
			uint value = (uint)rg::get_style(RGGuiControl.DEFAULT, (RGGuiProperty)(int)(r * 3 + c));
			Rect box = { a.x + 90 + (float)(c * 120), y, 100, 26 };
			rl::draw_rectangle_rec(box, rl::get_color(value));
			rl::draw_rectangle_lines_ex(box, 1, style_color(RGGuiProperty.LINE_COLOR));
			rg::label({ box.x, y + 28, 110, 16 }, fmt("#%08X", value));
		}
	}
}

char[128] cyrillic_text = "Редагуй мене: їжак, ґанок, єнот";
int cyrillic_choice;

fn void story_cyrillic(Rect a)
{
	rg::label({ a.x, a.y, a.width, 24 }, "АБВГҐДЕЄЖЗИІЇЙКЛМНОПРСТУФХЦЧШЩЬЮЯ");
	rg::label({ a.x, a.y + 28, a.width, 24 }, "абвгґдеєжзиіїйклмнопрстуфхцчшщьюя");
	rg::label({ a.x, a.y + 56, a.width, 24 }, "«Лапки», „лапки“ — тире, об’єкт, № 5, 100 ₴, 20 €, 36,6°…");
	if (rg::button({ a.x, a.y + 96, 160, 30 }, rg::icon_text(RGGuiIconName.FILE_SAVE, "Зберегти"))) log_action("Кнопка: Зберегти");
	if (rg::toggle_group({ a.x, a.y + 140, 100, 28 }, "Низький;Середній;Високий", &cyrillic_choice)) log_action("Вибір: %d", cyrillic_choice);
	if (edit_box({ a.x, a.y + 184, 320, 30 }, &cyrillic_text, CYRILLIC)) log_action("Текст: %s", (ZString)&cyrillic_text);
}
