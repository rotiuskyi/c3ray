// UI font: Noto Sans (SIL OFL, see resources/fonts) with Latin and Cyrillic glyphs.
module c3ray;

import raylib6::rl;
import raygui::rg;

const int UI_TEXT_SIZE = 14;
// Natively one font is rasterized larger than it is drawn and mipmaps smooth the smaller
// sizes. On the web each font is rasterized at the exact size in physical pixels.
const int FONT_RASTER_SIZE = 40;

char[*] font_data = $embed("../resources/fonts/NotoSans-Regular.ttf");

struct CodepointRange
{
	int first;
	int last;
}

CodepointRange[*] font_ranges = {
	{ 0x0020, 0x007E }, // Basic Latin
	{ 0x00A0, 0x00FF }, // Latin-1: « » ° ± etc.
	{ 0x0400, 0x052F }, // Cyrillic, including the Ukrainian letters
	{ 0x2010, 0x2026 }, // dashes, quotes, ellipsis
	{ 0x20AC, 0x20AC }, // €
	{ 0x20B4, 0x20B4 }, // ₴
	{ 0x2116, 0x2116 }, // №
};

RLFont ui_font;
RLFont sized_font; // web only: for stories with another text size

fn RLFont load_font(int size)
{
	int[1024] codepoints;
	int count;
	foreach (range : font_ranges)
	{
		for (int c = range.first; c <= range.last; c++) codepoints[count++] = c;
	}
	return rl::load_font_from_memory(".ttf", &font_data, font_data.len, size, &codepoints, count);
}

<* Must be called after the window is created. *>
fn void load_ui_font()
{
	$if WEB:
		update_fonts();
	$else
		ui_font = load_font(FONT_RASTER_SIZE);
		rl::gen_texture_mipmaps(&ui_font.texture);
		ui_font.texture.set_filter(TRILINEAR);
	$endif
}

fn void unload_ui_font()
{
	rg::set_font(rl::get_font_default());
	rl::unload_font(ui_font);
	if (sized_font.base_size) rl::unload_font(sized_font);
}

fn RLFont story_font()
{
	return WEB && globals.text_size != UI_TEXT_SIZE ? sized_font : ui_font;
}

<* Rasterize the fonts anew when the text size or the pixel density has changed. *>
fn void update_fonts() @if(WEB)
{
	resize_font(&ui_font, UI_TEXT_SIZE);
	if (globals.text_size != UI_TEXT_SIZE) resize_font(&sized_font, globals.text_size);
	rg::set_font(ui_font);
}

fn void resize_font(RLFont* font, int size) @if(WEB)
{
	int pixels = (int)(size * ui_scale + 0.5f);
	if (font.base_size == pixels) return;
	if (font.base_size) rl::unload_font(*font);
	*font = load_font(pixels);
	font.texture.set_filter(BILINEAR);
}

<* Reset raygui to its default style, keeping the UI font. *>
fn void reset_style()
{
	// load_style_default() frees whatever custom font is set, so detach ours first.
	rg::set_font(rl::get_font_default());
	rg::load_style_default();
	rg::set_font(ui_font);
	rg::set_style(DEFAULT, TEXT_SIZE, UI_TEXT_SIZE);
	rg::set_style(DEFAULT, TEXT_SPACING, 0);
	rg::set_style(DEFAULT, TEXT_LINE_SPACING, 4);
}
