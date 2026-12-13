-- Cursor environment variables
hl.env("XCURSOR_THEME", "Adwaita")
hl.env("XCURSOR_SIZE", "24")

-- Qt6 application theme
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")

-- Cursor settings
hl.config({
	cursor = {
		hide_on_touch = false,
		no_hardware_cursors = 1,
	},
})
