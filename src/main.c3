module c3ray;

import raylib6::rl;

const int WINDOW_WIDTH = 1200;
const int WINDOW_HEIGHT = 760;
const int MIN_WIDTH = 1040;
const int MIN_HEIGHT = 700;
const int TARGET_FPS = 60;

alias FrameFn = fn void();
extern fn void emscripten_set_main_loop(FrameFn frame, int fps, int infinite) @if(WEB);

fn int main(String[] args)
{
	RLConfigFlag flags = MSAA_4X_HINT;
	// On the web size and density are up to fit_canvas().
	if (!WEB) flags |= WINDOW_RESIZABLE | WINDOW_HIGHDPI;
	rl::set_config_flags(flags);
	rl::init_window(WINDOW_WIDTH, WINDOW_HEIGHT, "c3ray - raygui storybook");
	if (!rl::is_window_ready()) return 1; // e.g. no display available
	defer rl::close_window();
	load_ui_font();
	defer unload_ui_font();

	rl::set_window_min_size(MIN_WIDTH, MIN_HEIGHT);
	// In the browser requestAnimationFrame sets the pace.
	if (!WEB) rl::set_target_fps(TARGET_FPS);
	// Esc leaves text editing, so it must not close the window.
	rl::set_exit_key(NONE);

	$if WEB:
		// The browser owns the loop; this call does not return.
		emscripten_set_main_loop(&draw_frame, 0, 1);
	$else
		while (!rl::window_should_close()) draw_frame();
	$endif
	return 0;
}

fn void draw_frame()
{
	begin_frame();
	draw_storybook();
	end_frame();
}
