module c3ray;

import raylib6::rl;
import raygui::rg;
import std::math;

bool window_shown = true;

fn void story_window_box(Rect a)
{
	if (!window_shown)
	{
		if (rg::button({ a.x, a.y, 140, 28 }, "Show window")) window_shown = true;
		return;
	}
	if (rg::window_box({ a.x, a.y, 320, 200 }, "#198# Window"))
	{
		window_shown = false;
		log_action("WindowBox: closed");
	}
	rg::label({ a.x + 16, a.y + 40, 280, 20 }, "Content goes here");
}

fn void story_group_box(Rect a)
{
	rg::group_box({ a.x, a.y, 300, 140 }, "Settings");
	rg::label({ a.x + 16, a.y + 20, 260, 20 }, "First row");
	rg::label({ a.x + 16, a.y + 46, 260, 20 }, "Second row");
}

fn void story_line(Rect a)
{
	rg::line({ a.x, a.y, 360, 20 }, "Section");
	rg::line({ a.x, a.y + 40, 360, 20 }, null);
}

fn void story_panel(Rect a)
{
	rg::panel({ a.x, a.y, 210, 160 }, "With header");
	rg::panel({ a.x + 230, a.y, 210, 160 }, null);
}

RLVector2 panel_scroll;
int panel_content_w = 700;
int panel_content_h = 600;

fn void story_scroll_panel(Rect a)
{
	Rect view;
	Rect bounds = { a.x, a.y, min(a.width, 420f), min(a.height, 300f) };
	rg::scroll_panel(bounds, "ScrollPanel", { 0, 0, panel_content_w, panel_content_h }, &panel_scroll, &view);
	// This replaces the canvas scissor; the shell ends it after the story.
	begin_clip(view);
	RLVector2 cell;
	rg::grid({ view.x + panel_scroll[0], view.y + panel_scroll[1], panel_content_w, panel_content_h }, null, 50, 2, &cell);
	for (int i = 0; i * 50 < panel_content_h; i++)
	{
		rg::label({ view.x + panel_scroll[0] + 8, view.y + panel_scroll[1] + (float)(i * 50), 120, 30 }, fmt("Row %d", i + 1));
	}
}

fn void props_scroll_panel()
{
	knob_int("Content W", &panel_content_w, 100, 1500);
	knob_int("Content H", &panel_content_h, 100, 1500);
}

ZString[4] tab_names = { "Home", "Profile", "Settings", "About" };
int tab_count = 4;
int tab_active;
int tab_scroll;
int tab_width = 110;
bool tab_close = true;

fn void story_tab_bar(Rect a)
{
	if (tab_count == 0)
	{
		rg::label({ a.x, a.y, 200, 24 }, "All tabs are closed");
	}
	else
	{
		int focus = -1;
		int result;
		@styled()
		{
			push_style(TABBAR, TAB_ITEMS_WIDTH, tab_width);
			push_style(TABBAR, TAB_CLOSE_BUTTON, (int)tab_close);
			// A close button sits on top of its tab, so closing also activates that tab.
			result = rg::tab_bar_ex({ a.x, a.y, a.width, 26 }, tab_names[:tab_count], &tab_scroll, &tab_active, &focus);
		};
		if (result == RGGuiResult.CHANGED) log_action("TabBar: %s", tab_names[tab_active]);
		if (result == RGGuiResult.TAB_CLOSE)
		{
			log_action("TabBar closed: %s", tab_names[tab_active]);
			for (int i = tab_active; i < tab_count - 1; i++) tab_names[i] = tab_names[i + 1];
			tab_count--;
			if (tab_active >= tab_count) tab_active = max(tab_count - 1, 0);
		}
		if (tab_count) rg::label({ a.x, a.y + 44, 300, 24 }, fmt("Page: %s", tab_names[tab_active]));
	}
	if (rg::button({ a.x, a.y + 90, 120, 26 }, "Restore tabs"))
	{
		tab_names = { "Home", "Profile", "Settings", "About" };
		tab_count = 4;
		tab_active = 0;
	}
}

fn void props_tab_bar()
{
	knob_bool("Close button", &tab_close);
	knob_int("Tab width", &tab_width, 60, 160);
}

fn void story_status_bar(Rect a)
{
	rg::status_bar({ a.x, a.y, 400, 24 }, "Ready");
	rg::status_bar({ a.x, a.y + 40, 400, 24 }, rg::icon_text(RGGuiIconName.FILE_SAVE, "Saved"));
}

fn void story_dummy(Rect a)
{
	rg::dummy_rec({ a.x, a.y, 300, 160 }, "Placeholder 300 x 160");
}

float grid_spacing = 40;
int grid_subdivs = 2;

fn void story_grid(Rect a)
{
	RLVector2 cell;
	rg::grid({ a.x, a.y, min(a.width, 400f), min(a.height - 40, 280f) }, null, grid_spacing, grid_subdivs, &cell);
	rg::label({ a.x, a.y + min(a.height - 40, 280f) + 10, 300, 20 }, fmt("Mouse cell: %d, %d", (int)cell[0], (int)cell[1]));
}

fn void props_grid()
{
	knob_float("Spacing", &grid_spacing, 10, 100);
	knob_int("Subdivisions", &grid_subdivs, 1, 8);
}
