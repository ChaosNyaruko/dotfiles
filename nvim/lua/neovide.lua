if not vim.g.neovide then return end -- only inside Neovide

-- Appearance
vim.g.neovide_theme = "light"
vim.g.neovide_opacity = 0.95
vim.g.neovide_window_blurred = true
vim.g.neovide_padding_top = 8
vim.g.neovide_padding_bottom = 8
vim.g.neovide_padding_left = 8
vim.g.neovide_padding_right = 8
vim.g.neovide_floating_corner_radius = 0.3
vim.g.neovide_floating_shadow = true

-- Animations (lower the lengths, or set to 0, to tone them down)
vim.g.neovide_cursor_animation_length = 0.08
vim.g.neovide_cursor_trail_size = 0.5
vim.g.neovide_cursor_vfx_mode = "" -- no cursor particles
vim.g.neovide_scroll_animation_length = 0.2
vim.g.neovide_position_animation_length = 0.15

-- Behaviour
vim.g.neovide_remember_window_size = true
vim.g.neovide_hide_mouse_when_typing = true
vim.g.neovide_confirm_quit = true
vim.g.neovide_input_macos_option_key_is_meta = "only_left" -- left Option = Alt
vim.g.neovide_input_ime = true

-- macOS-style shortcuts
local map = vim.keymap.set
map({ "n", "v" }, "<D-c>", '"+y')
map({ "n", "v" }, "<D-v>", '"+p')
map({ "i", "c" }, "<D-v>", "<C-r>+")
map("t", "<D-v>", [[<C-\><C-n>"+pi]])
map({ "n", "i" }, "<D-s>", "<Cmd>w<CR>")
map("n", "<D-a>", "ggVG")

-- Cmd+= / Cmd+- / Cmd+0 zoom
vim.g.neovide_scale_factor = 1.0
local function zoom(d)
  vim.g.neovide_scale_factor = d and vim.g.neovide_scale_factor * d or 1.0
end
map({ "n", "i", "v" }, "<D-=>", function() zoom(1.1) end)
map({ "n", "i", "v" }, "<D-->", function() zoom(1 / 1.1) end)
map({ "n", "i", "v" }, "<D-0>", function() zoom() end)
