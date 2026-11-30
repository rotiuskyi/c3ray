// Themes: a palette (colors) plus a skin (shape). See README.md.
module c3ray;

import raylib6::rl;
import raygui::rg;

// Mirrors GuiSkin in csrc/raygui.h. A zeroed skin is the original raygui look.
struct Skin
{
	float radius;
	float rail_width;
	float knob_radius;
}

extern fn void set_skin(Skin* skin) @cname("GuiSetSkin");

const Skin ORIGINAL = {};
// Shapes of the default iced widgets.
const Skin MODERN = { .radius = 2, .rail_width = 4, .knob_radius = 7 };

// Colors from the extended palette of an iced theme.
struct Palette
{
	uint bg, weakest, weaker, weak, strong, strongest;
	uint text;      // on bg and weakest
	uint text_weak; // on weaker and weak
	uint muted;
	uint primary, primary_hover, primary_weak, on_primary;
}

// Computed by iced_core 0.14: Theme::CatppuccinLatte.extended_palette()
Palette latte = {
	.bg = 0xeff1f5ff, .weakest = 0xe3e7efff, .weaker = 0xd3dae8ff, .weak = 0xc8d0e2ff, .strong = 0xb5c0d8ff, .strongest = 0xa2b1ceff,
	.text = 0x4c4f69ff, .text_weak = 0x303357ff, .muted = 0x8893afff,
	.primary = 0x1e66f5ff, .primary_hover = 0x0178ffff, .primary_weak = 0xa0b0f5ff, .on_primary = 0xf9faffff,
};

// Computed by iced_core 0.14: Theme::CatppuccinMocha.extended_palette()
Palette mocha = {
	.bg = 0x1e1e2eff, .weakest = 0x252539ff, .weaker = 0x2e2e49ff, .weak = 0x353554ff, .strong = 0x414069ff, .strongest = 0x4e4d7eff,
	.text = 0xcdd6f4ff, .text_weak = 0xcdd6f4ff, .muted = 0x777a9fff,
	.primary = 0x89b4faff, .primary_hover = 0x6394e4ff, .primary_weak = 0x6e90c9ff, .on_primary = 0x1d2a3eff,
};

// Colors per state as { border, base, text }, for the original raygui look.
struct FlatColors
{
	uint[3][4] states;
	uint line, background;
}

FlatColors dark = {
	.states = {
		{ 0x5a6270ff, 0x2f3540ff, 0xc8ced8ff }, // normal
		{ 0x5bb2d9ff, 0x36506aff, 0xe4f4ffff }, // focused
		{ 0x7fd0f5ff, 0x1f78a8ff, 0xffffffff }, // pressed
		{ 0x3a404aff, 0x262a32ff, 0x626a78ff }, // disabled
	},
	.line = 0x566070ff,
	.background = 0x1e2128ff,
};

struct Theme
{
	any colors; // Palette* or FlatColors*, null for raygui colors
	Skin skin;
}

enum ThemeId : int
{
	LIGHT,
	DARK,
	LATTE,
	MOCHA,
}
const ZString THEME_NAMES = "Light;Dark;Latte;Mocha";

Theme[ThemeId::len] themes = {
	[ThemeId.LIGHT] = { null, ORIGINAL },
	[ThemeId.DARK] = { &dark, ORIGINAL },
	[ThemeId.LATTE] = { &latte, MODERN },
	[ThemeId.MOCHA] = { &mocha, MODERN },
};

enum SkinMode : int
{
	AUTO, // the skin of the theme
	ORIGINAL,
	MODERN,
}
const ZString SKIN_NAMES = "Auto;Original;Modern";

ThemeId theme;
SkinMode skin_mode;
int applied_theme = -1; // forces the style to be set on the first frame
bool skinned;

fn void apply_theme()
{
	if (theme.ordinal != applied_theme)
	{
		any colors = themes[theme].colors;
		reset_style();
		if (colors.ptr)
		{
			switch (colors.type)
			{
				case Palette: apply_palette((Palette*)colors.ptr);
				case FlatColors: apply_flat((FlatColors*)colors.ptr);
			}
		}
		applied_theme = theme.ordinal;
	}
	Skin skin;
	switch (skin_mode)
	{
		case AUTO: skin = themes[theme].skin;
		case ORIGINAL: skin = ORIGINAL;
		case MODERN: skin = MODERN;
	}
	skinned = skin.radius > 0;
	set_skin(&skin);
}

<* Set border, base and text colors of one control state. *>
fn void set_state_colors(RGGuiControl control, RGGuiState state, uint border, uint base, uint text)
{
	int first = (int)state * 3;
	rg::set_style(control, (RGGuiProperty)(first), (int)border);
	rg::set_style(control, (RGGuiProperty)(first + 1), (int)base);
	rg::set_style(control, (RGGuiProperty)(first + 2), (int)text);
}

fn uint half_alpha(uint color) => (color & 0xffffff00) | 0x80;

fn void apply_palette(Palette* p)
{
	// DEFAULT propagates to every control, so it goes first.
	set_state_colors(DEFAULT, NORMAL, p.strong, p.weak, p.text_weak);
	set_state_colors(DEFAULT, FOCUSED, p.primary_hover, p.weaker, p.text_weak);
	set_state_colors(DEFAULT, PRESSED, p.primary, p.primary, p.on_primary);
	set_state_colors(DEFAULT, DISABLED, p.weak, p.weaker, p.muted);
	rg::set_style(DEFAULT, LINE_COLOR, (int)p.strong);
	rg::set_style(DEFAULT, BACKGROUND_COLOR, (int)p.bg);

	set_state_colors(LABEL, NORMAL, p.strong, p.bg, p.text);
	set_state_colors(LABEL, FOCUSED, p.strong, p.bg, p.text);
	set_state_colors(LABEL, PRESSED, p.strong, p.bg, p.text);

	set_state_colors(BUTTON, NORMAL, p.primary, p.primary, p.on_primary);
	set_state_colors(BUTTON, FOCUSED, p.primary_hover, p.primary_hover, p.on_primary);
	set_state_colors(BUTTON, DISABLED, half_alpha(p.primary), half_alpha(p.primary), half_alpha(p.on_primary));
	rg::set_style(BUTTON, BORDER_WIDTH, 0);

	RGGuiControl[2] inputs = { TEXTBOX, VALUEBOX };
	foreach (input : inputs)
	{
		set_state_colors(input, NORMAL, p.strong, p.bg, p.text);
		set_state_colors(input, FOCUSED, p.text, p.bg, p.text);
		set_state_colors(input, PRESSED, p.primary_hover, p.bg, p.text);
		set_state_colors(input, DISABLED, p.strong, p.weak, p.muted);
	}

	// Checkbox: text is the mark; the modern skin draws its tick in the base color.
	set_state_colors(CHECKBOX, NORMAL, p.strong, p.on_primary, p.primary);
	set_state_colors(CHECKBOX, FOCUSED, p.primary_hover, p.on_primary, p.primary_hover);
	set_state_colors(CHECKBOX, PRESSED, p.primary, p.on_primary, p.primary);
	set_state_colors(CHECKBOX, DISABLED, p.weak, p.bg, p.strong);
	rg::set_style(CHECKBOX, TEXT_PADDING, 8);
	rg::set_style(CHECKBOX, CHECK_PADDING, 2);

	// Slider fill: base of PRESSED when idle, text of FOCUSED on hover, text of PRESSED on drag.
	set_state_colors(SLIDER, NORMAL, p.strongest, p.strong, p.text);
	set_state_colors(SLIDER, FOCUSED, p.primary_hover, p.weaker, p.primary_hover);
	set_state_colors(SLIDER, PRESSED, p.primary, p.primary, p.primary_weak);
	set_state_colors(SLIDER, DISABLED, p.weak, p.weaker, p.strong);
	rg::set_style(SLIDER, BORDER_WIDTH, 0);

	set_state_colors(PROGRESSBAR, NORMAL, p.strong, p.strong, p.text);
	set_state_colors(PROGRESSBAR, PRESSED, p.primary, p.primary, p.text);

	set_state_colors(LISTVIEW, NORMAL, p.strong, p.bg, p.text);
	set_state_colors(LISTVIEW, FOCUSED, p.strong, p.weaker, p.text_weak);

	set_state_colors(STATUSBAR, NORMAL, p.weak, p.weakest, p.text);
	set_state_colors(STATUSBAR, FOCUSED, p.weak, p.weakest, p.text);
	set_state_colors(STATUSBAR, PRESSED, p.weak, p.weakest, p.text);

	// Used by the modern skin only; border is the thumb, base of NORMAL is the track.
	set_state_colors(SCROLLBAR, NORMAL, p.strongest, p.weak, p.text);
}

fn void apply_flat(FlatColors* c)
{
	foreach (i, rgb : c.states) set_state_colors(DEFAULT, (RGGuiState)(int)i, rgb[0], rgb[1], rgb[2]);
	rg::set_style(DEFAULT, LINE_COLOR, (int)c.line);
	rg::set_style(DEFAULT, BACKGROUND_COLOR, (int)c.background);
}
