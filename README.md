# c3ray

## Getting started

```sh
c3c run c3ray     # macOS
c3c run linux     # Linux x64, see below
c3c build web     # browser, needs Emscripten
python3 -m http.server -d build/web
```

Browser page: `web/shell.html`.

### Linux

Build on Linux itself. Requires x64, glibc 2.38+ and X11 or XWayland. Packages for Ubuntu 24.04:

```sh
sudo apt install gcc libc6-dev libx11-dev libxrandr-dev libxinerama-dev \
                 libxi-dev libxcursor-dev libgl1 libgl1-mesa-dri
```

ARM64 needs its own `libraylib.a` and `libraygui.a`: the package has none.

## UI examples

raygui is immediate mode: a control is drawn every frame and you keep its state. `a` is the story area.

### Button, toggles, slider

```c3
bool sound = true;
int quality;
float volume = 50;

fn void example_basic(Rect a)
{
	if (rg::button({ a.x, a.y, 140, 30 }, rg::icon_text(FILE_SAVE, "Save"))) log_action("Saved");
	rg::check_box({ a.x, a.y + 44, 18, 18 }, "Sound", &sound);
	rg::toggle_group({ a.x, a.y + 76, 100, 28 }, "Low;Medium;High", &quality);
	rg::slider_bar({ a.x, a.y + 118, 200, 18 }, "", fmt("%d%%", (int)volume), &volume, 0, 100);
}
```

### Text box

Add your own value to `Edit` (`src/knobs.c3`), `NAME` here. `edit_box` returns `true` when editing has ended.

```c3
char[64] user_name = "Olena";

fn void example_text(Rect a)
{
	if (edit_box({ a.x, a.y, 240, 30 }, &user_name, NAME)) log_action("Name: %s", (ZString)&user_name);
}
```

### Dropdown

Draw it last: the open list covers other controls.

```c3
int city;

fn void example_dropdown(Rect a)
{
	if (input_blocked) rg::lock();
	rg::button({ a.x, a.y + 40, 200, 30 }, "Below the list");
	if (!globals.locked) rg::unlock();

	if (rg::dropdown_box({ a.x, a.y, 200, 30 }, "Kyiv;Lviv;Odesa", &city, dropdown_open)) dropdown_open = !dropdown_open;
}
```

### Dialog

```c3
bool confirm_open;

fn void example_dialog(Rect a)
{
	if (!confirm_open)
	{
		if (rg::button({ a.x, a.y, 140, 30 }, "Delete")) confirm_open = true;
		return;
	}
	int choice; // 0 is the close button, then the number of the button
	if (rg::message_box({ a.x, a.y, 320, 140 }, "Delete", "Delete the file?", "Yes;No", &choice))
	{
		confirm_open = false;
		if (choice == 1) log_action("Deleted");
	}
}
```

### Scrolling

```c3
RLVector2 rows_scroll;

fn void example_scroll(Rect a)
{
	Rect view;
	rg::scroll_panel({ a.x, a.y, 240, 200 }, "Rows", { 0, 0, 220, 600 }, &rows_scroll, &view);
	begin_clip(view); // the storybook shell ends it
	for (int i = 0; i < 25; i++)
	{
		rg::label({ view.x + 8, view.y + rows_scroll[1] + (float)(i * 24), 200, 24 }, fmt("Row %d", i + 1));
	}
}
```

### Style for some of the controls

All styles are restored at the end of `@styled`.

```c3
fn void example_style(Rect a)
{
	@styled()
	{
		push_style(BUTTON, BASE_COLOR_NORMAL, (int)0xd20f39ff); // 0xRRGGBBAA
		push_style(BUTTON, TEXT_COLOR_NORMAL, (int)0xffffffff);
		rg::button({ a.x, a.y, 140, 30 }, "Dangerous");
	};
	rg::button({ a.x, a.y + 40, 140, 30 }, "Regular");
}
```

### Custom story with props

```c3
int box_size = 80;

fn void story_box(Rect a)
{
	rl::draw_rectangle_rec({ a.x, a.y, box_size, box_size }, style_color(BASE_COLOR_PRESSED));
}

fn void props_box()
{
	knob_int("Size", &box_size, 10, 200);
}
```

Row in `stories` (`src/stories.c3`):

```c3
{ "Misc", "Box", "Square of a given size", &story_box, &props_box },
```

## Themes

A theme is a **palette** (colors) plus a **skin** (shape). Both can be switched at run time: Globals → Theme / Skin.

| File | Purpose |
|---|---|
| `src/theme.c3` | palettes, skins, list of themes |
| `csrc/raygui.h` | raygui 5.0 (30e3034) + `GuiSetSkin`; changes are marked `[skin]` |
| `csrc/raygui-skin.patch` | the same changes as a patch |
| `csrc/raylib.h` | raylib 6.0 header, same version as in `lib/raylib6.c3l` |

The zeroed skin (`ORIGINAL`) draws like unmodified raygui.

### Add a theme

1. Describe a `Palette` (colors from the `extended_palette()` of iced).
2. Add a value to `ThemeId`, a name to `THEME_NAMES` (in the same order) and a row to `themes`.

### Update raygui

1. Replace `csrc/raygui.h` with the new version.
2. `patch csrc/raygui.h csrc/raygui-skin.patch`

The `Skin` (C3) and `GuiSkin` (C) structs must match.

### Update the raylib package

`lib/raylib6.c3l` is an unpacked `c3c vendor-fetch raylib6` (raylib 6.0). Two lines are changed for c3c 0.8.2, which does not know `@feat`:

```sh
sed -i '' 's/@feat(ARCH_32_BIT, WIN32, DARWIN & AARCH64)/@if(env::ARCH_32_BIT || env::WIN32 || (env::DARWIN \&\& env::AARCH64))/' lib/raylib6.c3l/raylib.c3i
```

If the raylib version has changed, take the matching `csrc/raylib.h`.

### Go back to the original raygui

1. Remove `c-sources`, `c-include-dirs` and `cflags` from `project.json`.
2. Remove `set_skin` from `src/theme.c3`.
3. Remove the `c3ray_*` functions declared in `src/knobs.c3` and their calls, including the one in `src/storybook.c3`. Arrow keys will then switch stories while typing in TextInputBox.

### Limitations

- The `c3ray` target is for macOS only.
- raylib 6.0 has no HiDPI in the browser, so `src/screen.c3` handles scaling: take the screen size and clipping from there, not from `rl`.
- A palette with the `ORIGINAL` skin: the scrollbar takes the color of the button (this is how raygui works).
