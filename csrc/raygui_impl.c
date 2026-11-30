// Builds the patched raygui (see README.md).
#include "raylib.h"

// raygui works in logical pixels, see src/screen.c3.
extern float c3ray_ui_scale(void);
static int UiScreenWidth(void) { return (int)(GetScreenWidth()/c3ray_ui_scale()); }
static int UiScreenHeight(void) { return (int)(GetScreenHeight()/c3ray_ui_scale()); }
#define GetScreenWidth UiScreenWidth
#define GetScreenHeight UiScreenHeight

#define RAYGUI_IMPLEMENTATION
#include "raygui.h"

// Edit state private to raygui, see src/knobs.c3.
bool c3ray_text_input_editing(void) { return textEditMode; }
void c3ray_end_text_input(void) { textEditMode = false; }
// GuiTextBox() clamps the index to the length of the text.
void c3ray_text_cursor_to_end(void) { textBoxCursorIndex = 0x7fffffff; }
