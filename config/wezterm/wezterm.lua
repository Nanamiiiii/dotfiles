-- Nanamiiiii's wezterm config
local wezterm = require("wezterm")
local mux = wezterm.mux
local config = {}

if wezterm.config_builder then
    config = wezterm.config_builder()
end

-- TERM
config.term = "xterm-256color"

-- IME
config.use_ime = true
config.macos_forward_to_ime_modifier_mask = "SHIFT|CTRL"

-- Detect OS
local is_macos = wezterm.target_triple:find("darwin") -- macos
local is_windows = wezterm.target_triple:find("windows") -- windows
local is_linux = wezterm.target_triple:find("linux") -- linux

-- Default Shell
if is_windows then
    config.default_prog = { "C:\\Program Files\\PowerShell\\7\\pwsh.exe", "-nologo" }
end

-- Hostname
local hostname = ""
if is_linux then
    local handle = io.popen("uname -n")
    if handle ~= nil then
        hostname = string.gsub(handle:read("a"), "[\n\r]", "")
        handle:close()
    end
end

-- Graphics
config.enable_wayland = true
config.front_end = "OpenGL"

-- Detect desktop environment
local de_name = ""
local wm_name = ""
if is_linux then
    de_name = os.getenv("XDG_CURRENT_DESKTOP") or ""
elseif is_macos then
    de_name = "aqua"
    local handle = io.popen('/bin/ps -e | grep -o -e "[y]abai" | uniq')
    if handle ~= nil then
        local result = string.gsub(handle:read("a"), "[\n\r]", "")
        handle:close()
        if result == "yabai" then
            wm_name = "yabai"
        else
            wm_name = "quartz"
        end
    end
end

-- Size
config.initial_cols = 120
config.initial_rows = 50
config.cell_width = 1.0
config.line_height = 1.0

-- Font
config.font = wezterm.font_with_fallback({
    "PlemolJP Console",
    "Symbols Nerd Font",
    "PlemolJP Console NF",
    "Noto Sans Symbols",
    "Noto Sans Symbols 2",
    "SF Pro",
})

-- Font Size
if is_macos then
    config.font_size = 16.0
else
    config.font_size = 12.0
end

-- Color Scheme
local appearance = wezterm.gui.get_appearance()
local dim = nil
local highlight = nil
local overlay = nil
if appearance:find("Dark") then
    config.color_scheme = "tokyonight"
    dim = wezterm.color.get_builtin_schemes()["tokyonight"]["selection_bg"]
    highlight = wezterm.color.get_builtin_schemes()["tokyonight"]["brights"][5]
    overlay = "#0f172a"
else
    config.color_scheme = "tokyonight-day"
    dim = wezterm.color.get_builtin_schemes()["tokyonight-day"]["selection_bg"]
    highlight = wezterm.color.get_builtin_schemes()["tokyonight-day"]["brights"][5]
    overlay = "#cbd5e1"
end

-- Opacity
if is_macos then
    config.macos_window_background_blur = 25
    config.window_background_opacity = 0.90
else
    config.window_background_opacity = 0.90
    config.text_background_opacity = 0.90
    if is_windows then
        config.window_background_opacity = 0
        config.win32_system_backdrop = "Tabbed"
    end
end

-- background
config.window_background_image_hsb = {
    brightness = 0.005,
    hue = 1.0,
    saturation = 1.0,
}

-- Tab Settings
config.tab_max_width = 50
config.use_fancy_tab_bar = true
config.tab_bar_at_bottom = true
config.hide_tab_bar_if_only_one_tab = true
config.show_tabs_in_tab_bar = true
config.show_close_tab_button_in_tabs = false
config.colors = {
    tab_bar = {
        inactive_tab_edge = "none",
    },
}

config.colors = {
    tab_bar = {
        background = "none",
        new_tab = { bg_color = "none", fg_color = dim },
        new_tab_hover = { bg_color = "none", fg_color = highlight },
        inactive_tab = { bg_color = "none", fg_color = dim },
        inactive_tab_hover = {
            bg_color = "none",
            fg_color = wezterm.color
                .parse(wezterm.color.get_builtin_schemes()[config.color_scheme]["selection_bg"])
                :lighten(0.3),
        },
        active_tab = { bg_color = "none", fg_color = highlight, intensity = "Bold" },
        inactive_tab_edge = "none",
    },
}

-- Tab style
config.window_frame = {
    font = config.font,
    active_titlebar_bg = "none",
    inactive_titlebar_bg = "none",
    font_size = config.font_size,
}

-- Title table
local title_map = {}
title_map["zsh"] = {
    symbol = "󰞷 ",
}
title_map["bash"] = {
    symbol = "󰞷 ",
}
title_map["ssh"] = {
    symbol = " ",
}
title_map["nu"] = {
    symbol = "󰞷 ",
}
title_map["pwsh"] = {
    symbol = "󰨊 ",
}
title_map["vim"] = {
    symbol = " ",
}
title_map["nvim"] = {
    symbol = " ",
}
title_map["wslhost"] = {
    symbol = "󰣇 ",
}
title_map["wsl"] = {
    symbol = "󰣇 ",
}
title_map["tmux"] = {
    symbol = " ",
}
title_map["zellij"] = {
    symbol = " ",
}
title_map["git"] = {
    symbol = "󰊢 ",
}
title_map["claude"] = { symbol = "✳ " }
title_map["codex"] = { symbol = " " }
title_map["opencode"] = { symbol = "󰅩 " }
title_map["gemini"] = { symbol = "✦ " }
-- add new mappings here

local function command_name(process)
    local name = (process or ""):match("([^/\\]+)$") or ""
    name = name:lower():gsub("%.exe$", "")
    return name:match("^%.(.+)%-wrapped$") or name
end

local function tab_title(tab)
    local pane = tab.active_pane
    local command, title = pane.title:match("^tmux:v1:([^:]*):(.*)$")
    if title == nil then
        command = pane.foreground_process_name
        title = pane.title
        if is_windows and title:lower():match("^%a:[/\\].*%.exe$") then
            title = command_name(title)
        end
    end
    if tab.tab_title and tab.tab_title ~= "" then
        title = tab.tab_title
    elseif title == "" then
        title = command_name(command)
    end
    return title, command_name(command)
end

wezterm.on("format-tab-title", function(tab, tabs, panes, config, hover, max_width)
    local title, command = tab_title(tab)
    local mapping = title_map[command]
    if mapping then
        title = mapping.symbol .. title
    elseif title:match("^.*@.*:.*$") then
        title = "󰞷 " .. title
    else
        mapping = title_map[command_name(title)]
        title = (mapping and mapping.symbol or " ") .. title
    end
    return {
        { Text = " " .. title .. " " },
    }
end)

-- Window title
wezterm.on("format-window-title", function(tab, pane, tabs, panes, config)
    local prefix = "Wezterm"
    local zoomed = ""
    if tab.active_pane.is_zoomed then
        zoomed = "[Z] "
    end

    local index = ""
    if #tabs > 1 then
        index = string.format("[%d/%d] ", tab.tab_index + 1, #tabs)
    end

    local title = tab_title(tab)

    return prefix .. " - " .. zoomed .. index .. title
end)

-- Maximize
wezterm.on("gui-startup", function(cmd)
    local tab, pane, window = mux.spawn_window(cmd or {})
    window:gui_window():restore()
end)

-- Window setting
if is_macos then
    local success, stdout = wezterm.run_child_process({
        "pgrep",
        "-x",
        "AeroSpace",
    })
    if success then
        config.window_decorations = "RESIZE | MACOS_FORCE_DISABLE_SHADOW"
    else
        config.window_decorations = "TITLE | RESIZE | MACOS_FORCE_ENABLE_SHADOW"
    end
elseif is_linux then
    if de_name == "i3" or de_name == "sway" or de_name == "Hyprland" then
        config.window_decorations = "NONE"
    else
        config.window_decorations = "TITLE | RESIZE"
    end
else -- Windows
    config.window_decorations = "TITLE | RESIZE"
end

-- Key bindings
local act = wezterm.action
config.leader = {
    key = "s",
    mods = "CTRL",
    timeout_milliseconds = 1000,
}

config.keys = {
    {
        key = "s",
        mods = "LEADER",
        action = act.SendKey({
            key = "s",
            mods = "CTRL",
        }),
    },
    {
        key = "c",
        mods = "LEADER",
        action = act.SpawnTab("CurrentPaneDomain"),
    },
    {
        key = "C",
        mods = "LEADER",
        action = act.SpawnWindow,
    },
    {
        key = "m",
        mods = "LEADER",
        action = act.ShowLauncherArgs({ flags = "FUZZY | LAUNCH_MENU_ITEMS | DOMAINS", title = "Launcher" }),
    },
    {
        key = "W",
        mods = "LEADER",
        action = act.ShowLauncherArgs({ flags = "FUZZY | WORKSPACES", title = "Workspaces Switcher" }),
    },
    {
        key = "N",
        mods = "LEADER",
        action = act.PromptInputLine({
            description = "New workspace:",
            action = wezterm.action_callback(function(window, pane, line)
                if line then
                    window:perform_action(
                        act.SwitchToWorkspace({
                            name = line,
                        }),
                        pane
                    )
                end
            end),
        }),
    },
    {
        key = "q",
        mods = "LEADER",
        action = act.CloseCurrentTab({ confirm = true }),
    },
    {
        key = "d",
        mods = "LEADER",
        action = act.DetachDomain("CurrentPaneDomain"),
    },
    {
        key = "n",
        mods = "LEADER",
        action = act.ActivateTabRelative(1),
    },
    {
        key = "p",
        mods = "LEADER",
        action = act.ActivateTabRelative(-1),
    },
    {
        key = "w",
        mods = "LEADER",
        action = act.ShowTabNavigator,
    },
    {
        key = "b",
        mods = "LEADER",
        action = act.SplitHorizontal({ domain = "CurrentPaneDomain" }),
    },
    {
        key = "v",
        mods = "LEADER",
        action = act.SplitVertical({ domain = "CurrentPaneDomain" }),
    },
    {
        key = "x",
        mods = "LEADER",
        action = act.CloseCurrentPane({ confirm = true }),
    },
    {
        key = "z",
        mods = "LEADER",
        action = act.TogglePaneZoomState,
    },

    {
        key = "h",
        mods = "LEADER",
        action = act.ActivatePaneDirection("Left"),
    },
    {
        key = "l",
        mods = "LEADER",
        action = act.ActivatePaneDirection("Right"),
    },
    {
        key = "k",
        mods = "LEADER",
        action = act.ActivatePaneDirection("Up"),
    },
    {
        key = "j",
        mods = "LEADER",
        action = act.ActivatePaneDirection("Down"),
    },
    {
        key = "H",
        mods = "LEADER",
        action = act.AdjustPaneSize({ "Left", 10 }),
    },
    {
        key = "L",
        mods = "LEADER",
        action = act.AdjustPaneSize({ "Right", 10 }),
    },
    {
        key = "K",
        mods = "LEADER",
        action = act.AdjustPaneSize({ "Up", 5 }),
    },
    {
        key = "J",
        mods = "LEADER",
        action = act.AdjustPaneSize({ "Down", 5 }),
    },

    {
        key = "[",
        mods = "LEADER",
        action = act.ActivateCopyMode,
    },
    {
        key = "v",
        mods = "CTRL|SHIFT",
        action = act.PasteFrom("Clipboard"),
    },
    {
        key = "Enter",
        mods = "ALT",
        action = "DisableDefaultAssignment",
    },
    {
        key = "P",
        mods = "LEADER",
        action = act.ActivateCommandPalette,
    },
    {
        key = "r",
        mods = "CMD|SHIFT",
        action = wezterm.action.ReloadConfiguration,
    },
    {
        key = "f",
        mods = "LEADER",
        action = wezterm.action.ToggleFullScreen,
    },
}

-- WSL
if is_windows then
    local wsl_dist = wezterm.default_wsl_domains()
    for idx, dom in ipairs(wsl_dist) do
        dom.default_cwd = "~"
    end
    config.wsl_domains = wsl_dist
else
    config.unix_domains = {
        {
            name = "wezmux",
        },
    }
end

-- Load external launch menu config if exists
local status, launcher = pcall(require, "launcher")
if status then
    config.launch_menu = launcher.menu
else
    -- Linux Launch Menu
    if is_linux then
        config.launch_menu = {
            {
                label = "zsh",
                args = { "zsh", "-l" },
            },
            {
                label = "bash",
                args = { "bash", "-l" },
            },
            {
                label = "zellij",
                args = { "zellij", "a", "--create", "main" },
            },
            {
                label = "neovim",
                args = { "nvim" },
                cwd = "~/",
            },
            {
                label = "ranger",
                args = { "ranger" },
                cwd = "~/",
            },
            {
                label = "btop",
                args = { "btop" },
            },
            {
                label = "spotify",
                args = { "spotify_player" },
            },
        }

        config.serial_ports = {
            {
                name = "USB Serial 1",
                port = "/dev/ttyUSB0",
                baud = 115200,
            },
            {
                name = "USB Serial 2",
                port = "/dev/ttyUSB1",
                baud = 115200,
            },
        }
    end

    -- macOS Launch Menu
    if is_macos then
        config.launch_menu = {
            {
                label = "zsh",
                args = { "zsh", "-l" },
            },
            {
                label = "zellij",
                args = { "zellij", "a", "--create", "main" },
            },
            {
                label = "neovim",
                args = { "nvim" },
                cwd = "~/",
            },
            {
                label = "ranger",
                args = { "ranger" },
                cwd = "~/",
            },
            {
                label = "btop",
                args = { "btop" },
            },
            {
                label = "spotify",
                args = { "spotify_player" },
            },
        }
    end

    -- Windows Launch Menu
    if is_windows then
        config.launch_menu = {
            {
                label = "PowerShell",
                domain = { DomainName = "local" },
                args = { "C:\\Program Files\\PowerShell\\7\\pwsh.exe", "-nologo" },
            },
            {
                label = "Command Prompt",
                domain = { DomainName = "local" },
                args = { "C:\\Windows\\System32\\cmd.exe" },
            },
        }
    end
end

-- SSH Agent
if is_macos then
    local SSH_AUTH_SOCK = os.getenv("SSH_AUTH_SOCK")
    local gpg_ssh_sock = string.format("%s/gnupg/S.gpg-agent.ssh", os.getenv("XDG_RUNTIME_DIR"))
    local gpg_ssh_sock_alt = string.format("%s/.gnupg/S.gpg-agent.ssh", os.getenv("HOME"))
    if SSH_AUTH_SOCK ~= gpg_ssh_sock and SSH_AUTH_SOCK ~= gpg_ssh_sock_alt then
        if #wezterm.glob(gpg_ssh_sock) == 1 then
            config.default_ssh_auth_sock = gpg_ssh_sock
        elseif #wezterm.glob(gpg_ssh_sock_alt) == 1 then
            config.default_ssh_auth_sock = gpg_ssh_sock_alt
        end
    end
end

local function mise_which(bin)
    local success, stdout, stderr = wezterm.run_child_process({
        "mise",
        "which",
        bin,
    })

    if not success then
        wezterm.log_error("mise which " .. bin .. " failed: " .. stderr)
        return nil
    end

    return stdout:gsub("%s+$", "")
end

-- Run afunix-agent
if is_windows then
    local agent = "afunix-agent.exe"
    local success, stdout, stderr = wezterm.run_child_process({
        agent,
        "socket",
    })
    if not success then
        local started, _, start_stderr = wezterm.run_child_process({
            agent,
            "start",
        })
        success, stdout, stderr = wezterm.run_child_process({
            agent,
            "socket",
        })
        if not started and not success then
            wezterm.log_error("afunix-agent start failed: " .. start_stderr)
        end
    end

    if success then
        local socket = stdout:gsub("%s+$", "")
        if socket ~= "" then
            local domains = config.ssh_domains or wezterm.default_ssh_domains()
            for _, domain in ipairs(domains) do
                domain.ssh_option = domain.ssh_option or {}
                domain.ssh_option.identityagent = socket
            end
            config.ssh_domains = domains
        else
            wezterm.log_error("afunix-agent socket returned an empty path")
        end
    else
        wezterm.log_error("afunix-agent socket failed: " .. stderr)
    end
end

return config
