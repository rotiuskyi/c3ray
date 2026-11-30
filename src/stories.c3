// Story registry. To add a story, write a draw function and list it here.
module c3ray;

Story[*] stories = {
	{ "Overview", "Kitchen sink", "Common controls together", &story_sink, null },

	{ "Basic", "Label", "Static text with alignment and wrapping", &story_label, &props_label },
	{ "Basic", "Button", "Push button, optionally with an icon", &story_button, &props_button },
	{ "Basic", "LabelButton", "Text that behaves like a button", &story_label_button, null },
	{ "Basic", "Toggle", "Two-state button", &story_toggle, null },
	{ "Basic", "ToggleGroup", "One of several; newline in the text starts a new row", &story_toggle_group, &props_toggle_group },
	{ "Basic", "ToggleSlider", "Switch with a sliding marker", &story_toggle_slider, null },
	{ "Basic", "CheckBox", "Boolean with a caption", &story_check_box, &props_check_box },
	{ "Basic", "ComboBox", "Click to cycle through the options", &story_combo_box, &props_combo_box },
	{ "Basic", "DropdownBox", "Click to open the list", &story_dropdown, &props_dropdown },

	{ "Input", "TextBox", "Click to edit, Enter or click outside to finish", &story_text_box, &props_text_box },
	{ "Input", "ValueBox", "Integer input clamped to a range", &story_value_box, &props_range },
	{ "Input", "ValueBoxFloat", "Float input", &story_value_box_float, null },
	{ "Input", "Spinner", "Integer input with step buttons", &story_spinner, &props_range },
	{ "Input", "Slider", "Draggable handle", &story_slider, &props_slider },
	{ "Input", "SliderBar", "Filled slider", &story_slider_bar, &props_slider },
	{ "Input", "ProgressBar", "Read-only progress", &story_progress, &props_progress },

	{ "Containers", "WindowBox", "Titled window with a close button", &story_window_box, null },
	{ "Containers", "GroupBox", "Frame with a caption", &story_group_box, null },
	{ "Containers", "Line", "Separator, optionally with text", &story_line, null },
	{ "Containers", "Panel", "Background with and without a header", &story_panel, null },
	{ "Containers", "ScrollPanel", "Viewport over larger content", &story_scroll_panel, &props_scroll_panel },
	{ "Containers", "TabBar", "Tabs with optional close buttons", &story_tab_bar, &props_tab_bar },
	{ "Containers", "StatusBar", "Single-line info bar", &story_status_bar, null },
	{ "Containers", "DummyRec", "Placeholder rectangle", &story_dummy, null },
	{ "Containers", "Grid", "Grid that reports the hovered cell", &story_grid, &props_grid },

	{ "Lists", "ListView", "List from a ';' separated string", &story_list_view, &props_list },
	{ "Lists", "ListViewEx", "List from an array, reports the hovered row", &story_list_view_ex, &props_list },

	{ "Dialogs", "MessageBox", "Message with a row of buttons", &story_message_box, null },
	{ "Dialogs", "TextInputBox", "Prompt with optional secret input", &story_text_input_box, &props_text_input_box },

	{ "Color", "ColorPicker", "Saturation/value panel with a hue bar", &story_color_picker, null },
	{ "Color", "ColorPanel", "Saturation/value panel only", &story_color_panel, null },
	{ "Color", "ColorBarAlpha", "Alpha bar", &story_color_alpha, null },
	{ "Color", "ColorBarHue", "Vertical hue bar", &story_color_hue, null },
	{ "Color", "ColorPickerHSV", "Picker that works in HSV", &story_color_picker_hsv, null },
	{ "Color", "ColorPanelHSV", "Panel that works in HSV", &story_color_panel_hsv, null },

	{ "Misc", "Icons", "Built-in icon set; click one to log its id", &story_icons, &props_icons },
	{ "Misc", "Tooltip", "Hover the buttons (Globals / Tooltips must be on)", &story_tooltip, null },
	{ "Misc", "Cyrillic", "Ukrainian text: labels, input and punctuation", &story_cyrillic, null },
	{ "Misc", "Style colors", "Colors of the current theme by state", &story_style, null },
};
