// Storybook shell: sidebar, canvas, props panel and action log.
module c3ray;

import raylib6::rl;
import raygui::rg;
import std::math;

alias StoryFn = fn void(Rect area);
alias PropsFn = fn void();

struct Story
{
	ZString group;
	ZString name;
	ZString note;
	StoryFn draw;
	PropsFn props; // optional
}

const float SIDEBAR_W = 210;
const float PROPS_W = 270;
const float HEADER_H = 44;
const float LOG_H = 140;
const float STATUS_H = 24;
const float ROW_H = 22;

int selected;
char[32] filter_text;
RLVector2 sidebar_scroll;
bool reveal_selected; // scroll the sidebar to the selection on the next frame

// Globals of the story on the canvas.
struct Globals
{
	RGGuiState state;
	float alpha;
	int text_size;
	bool locked;
	bool tooltips;
}
const Globals DEFAULT_GLOBALS = { .alpha = 1, .text_size = UI_TEXT_SIZE, .tooltips = true };

Globals globals = DEFAULT_GLOBALS;

fn void select_story(int index)
{
	if (index == selected) return;
	selected = index;
	end_editing();
	dropdown_open = false;
}

fn bool matches_filter(ZString name)
{
	return name.str_view().to_lower_tcopy().contains(((ZString)&filter_text).str_view().to_lower_tcopy());
}

<* Move the selection to the next story that passes the filter. *>
fn void step_story(int dir)
{
	for (int i = selected + dir; i >= 0 && i < stories.len; i += dir)
	{
		if (!matches_filter(stories[i].name)) continue;
		select_story(i);
		reveal_selected = true;
		return;
	}
}

fn void shell_lock()
{
	if (input_blocked) rg::lock();
}

fn void draw_sidebar(Rect area)
{
	shell_lock();
	rg::panel(area, "Stories");
	Rect filter = { area.x + 8, area.y + 32, area.width - 16, 24 };
	edit_box(filter, &filter_text, FILTER);
	if (!filter_text[0] && editing != FILTER) rg::label({ filter.x + 6, filter.y, 150, 24 }, "Filter...");

	float content_h = 4;
	float selected_y = 0;
	ZString group;
	foreach (i, &s : stories)
	{
		if (!matches_filter(s.name)) continue;
		if (s.group != group) content_h += ROW_H;
		group = s.group;
		if (i == selected) selected_y = content_h;
		content_h += ROW_H;
	}

	Rect list = { area.x, area.y + 62, area.width, area.height - 62 };
	if (reveal_selected)
	{
		reveal_selected = false;
		// The group header above the row is kept in view as well.
		sidebar_scroll[1] = min(sidebar_scroll[1], list.height - 8 - selected_y - ROW_H);
		sidebar_scroll[1] = max(sidebar_scroll[1], ROW_H + 4 - selected_y);
		sidebar_scroll[1] = min(sidebar_scroll[1], 0f);
	}
	Rect view;
	Rect content = { 0, 0, list.width - 16, content_h };
	rg::scroll_panel(list, null, content, &sidebar_scroll, &view);

	begin_clip(view);
	// Rows scrolled out of view must not take clicks.
	if (!rl::check_collision_point_rec(rl::get_mouse_position(), view)) rg::lock();
	@styled()
	{
		push_style(TOGGLE, TEXT_ALIGNMENT, RGGuiTextAlignment.LEFT);
		push_style(TOGGLE, TEXT_PADDING, 12);
		push_style(TOGGLE, BORDER_WIDTH, 0);
		// Modern lists are flat: only the hovered and the selected rows have a background.
		if (skinned)
		{
			push_style(TOGGLE, BASE_COLOR_NORMAL, rg::get_style(DEFAULT, BACKGROUND_COLOR));
			push_style(TOGGLE, TEXT_COLOR_NORMAL, rg::get_style(LABEL, TEXT_COLOR_NORMAL));
		}

		float y = list.y + 2 + sidebar_scroll[1];
		group = null;
		int clicked = -1;
		foreach (i, &s : stories)
		{
			if (!matches_filter(s.name)) continue;
			if (s.group != group)
			{
				rg::line({ view.x + 4, y, view.width - 8, ROW_H }, s.group);
				y += ROW_H;
			}
			group = s.group;
			bool on = i == selected;
			rg::toggle({ view.x + 4, y, view.width - 8, ROW_H - 2 }, s.name, &on);
			if (on && i != selected) clicked = (int)i;
			y += ROW_H;
		}
		if (clicked >= 0) select_story(clicked);
	};
	rl::end_scissor_mode();
	rg::unlock();
}

fn void draw_canvas(Rect area)
{
	Story* s = &stories[selected];
	rg::panel({ area.x, area.y, area.width, HEADER_H }, null);
	rg::label({ area.x + 16, area.y + 4, area.width - 32, 18 }, fmt("%s / %s", s.group, s.name));
	rg::label({ area.x + 16, area.y + 22, area.width - 32, 18 }, s.note);

	Rect canvas = { area.x, area.y + HEADER_H, area.width, area.height - HEADER_H };
	begin_clip(canvas);

	rg::set_alpha(globals.alpha);
	rg::set_state(globals.state);
	if (globals.locked) rg::lock();

	@styled()
	{
		push_style(DEFAULT, TEXT_SIZE, globals.text_size);
		rg::set_font(story_font());
		s.draw({ canvas.x + 24, canvas.y + 24, canvas.width - 48, canvas.height - 48 });
	};

	rg::set_font(ui_font);
	rg::unlock();
	rg::set_tooltip(null);
	rg::disable_tooltip();
	rg::set_state(NORMAL);
	rg::set_alpha(1);
	rl::end_scissor_mode();
}

fn void draw_props(Rect area)
{
	shell_lock();
	rg::panel(area, "Globals");
	knobs_begin({ area.x + 12, area.y + 34, area.width - 24, 0 });
	knob_choice("Theme", THEME_NAMES, &theme);
	knob_choice("Skin", SKIN_NAMES, &skin_mode);
	knob_choice("State", "Normal;Focused;Pressed;Disabled", &globals.state);
	knob_float("Alpha", &globals.alpha, 0, 1);
	knob_int("Text size", &globals.text_size, 8, 40);
	knob_bool("Locked", &globals.locked);
	knob_bool("Tooltips", &globals.tooltips);
	if (rg::button(knob_next(""), "Reset globals"))
	{
		theme = LIGHT;
		skin_mode = AUTO;
		globals = DEFAULT_GLOBALS;
	}

	knob_row.y += 4;
	rg::line({ area.x + 12, knob_row.y, area.width - 24, 20 }, "Props");
	knob_row.y += 26;
	PropsFn props = stories[selected].props;
	if (props)
	{
		props();
	}
	else
	{
		rg::label(knob_row, "This story has no props");
	}
	rg::unlock();
}

fn void draw_log(Rect area)
{
	shell_lock();
	rg::panel(area, "Actions");
	if (rg::button({ area.x + area.width - 64, area.y + 3, 58, 18 }, "Clear")) log_count = 0;
	int rows = (int)((area.height - 30) / 18);
	int shown = min(rows, min(log_count, LOG_CAPACITY));
	for (int i = 0; i < shown; i++)
	{
		int n = log_count - 1 - i;
		rg::label({ area.x + 12, area.y + 28 + (float)(i * 18), area.width - 24, 18 },
			fmt("#%d  %s", n + 1, (ZString)&log_lines[n % LOG_CAPACITY]));
	}
	if (!shown) rg::label({ area.x + 12, area.y + 28, area.width - 24, 16 }, "Interact with the story to see its events here");
	rg::unlock();
}

fn void draw_storybook()
{
	@pool()
	{
		update_input_block();
		update_edit_focus();
		apply_theme();
		rl::clear_background(style_color(BACKGROUND_COLOR));

		if (editing == NONE && !text_input_editing() && !dropdown_open)
		{
			if (rl::is_key_pressed(DOWN)) step_story(1);
			if (rl::is_key_pressed(UP)) step_story(-1);
		}

		float w = screen_width();
		float h = screen_height() - STATUS_H;
		float mid_w = w - SIDEBAR_W - PROPS_W;
		rg::disable_tooltip();
		draw_sidebar({ 0, 0, SIDEBAR_W, h });
		draw_props({ w - PROPS_W, 0, PROPS_W, h });
		draw_log({ SIDEBAR_W, h - LOG_H, mid_w, LOG_H });
		draw_canvas({ SIDEBAR_W, 0, mid_w, h - LOG_H });
		rg::status_bar({ 0, h, w, STATUS_H }, fmt("raygui %s  |  story %d of %d  |  Up/Down: switch story  |  %d FPS",
			rg::RAYGUI_VERSION, selected + 1, (int)stories.len, rl::get_fps()));
	};
}
