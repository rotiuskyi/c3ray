// Frame and screen in logical pixels. Natively raylib handles HiDPI itself. On the web it
// cannot, so the canvas is sized in physical pixels and the frame is drawn scaled.
module c3ray;

import raylib6::rl;
import raygui::rg;
import std::math;

const bool WEB = env::EMSCRIPTEN;

// Physical pixels per logical one, as seen by raylib; always 1 natively.
float ui_scale = 1;

fn float screen_width() => rl::get_screen_width() / ui_scale;
fn float screen_height() => rl::get_screen_height() / ui_scale;

// raygui asks for the screen size too, see raygui_impl.c.
fn float get_ui_scale() @export("c3ray_ui_scale") => ui_scale;

fn void begin_clip(Rect r)
{
	// Scissor ignores the camera, so it takes physical pixels.
	int x = (int)(r.x * ui_scale);
	int y = (int)(r.y * ui_scale);
	rl::begin_scissor_mode(x, y, (int)((r.x + r.width) * ui_scale) - x, (int)((r.y + r.height) * ui_scale) - y);
}

fn void begin_frame()
{
	$if WEB:
		fit_canvas();
		update_fonts();
	$endif
	rl::begin_drawing();
	if (ui_scale != 1) rl::begin_mode2d({ .zoom = ui_scale });
}

fn void end_frame()
{
	if (ui_scale != 1) rl::end_mode2d();
	rl::end_drawing();
}

extern fn double emscripten_get_device_pixel_ratio() @if(WEB);
extern fn int emscripten_get_element_css_size(ZString target, double* width, double* height) @if(WEB);
extern fn int emscripten_set_element_css_size(ZString target, double width, double height) @if(WEB);

<* Match the canvas to the page and to the pixel density of the display. *>
fn void fit_canvas() @if(WEB)
{
	double page_w;
	double page_h;
	emscripten_get_element_css_size("html", &page_w, &page_h);
	double scale = emscripten_get_device_pixel_ratio();
	// Whole physical pixels, otherwise the browser resamples the canvas.
	int w = (int)(max(page_w, (double)MIN_WIDTH) * scale + 0.5);
	int h = (int)(max(page_h, (double)MIN_HEIGHT) * scale + 0.5);
	if (w == rl::get_screen_width() && h == rl::get_screen_height() && (float)scale == ui_scale) return;

	ui_scale = (float)scale;
	rl::set_window_size(w, h);
	emscripten_set_element_css_size("#canvas", w / scale, h / scale);
	rl::set_mouse_scale(1 / ui_scale, 1 / ui_scale);
}
