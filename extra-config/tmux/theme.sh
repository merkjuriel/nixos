# Force true colour
set-option -sa terminal-overrides ',xterm*:Tc'

# Powerline symbols
#       

# Set colours
accent="fg=colour0 bg=colour2"
accent_inv="fg=colour2 bg=colour0"
accent_alt="fg=colour0 bg=colour3"
accent_alt_inv="fg=colour3 bg=colour0"

faded="fg=colour0 bg=colour8"
faded_alt="fg=colour8 bg=colour0"
faded_alt_accent="fg=colour8 bg=colour2"
faded_alt_accent_alt="fg=colour8 bg=colour3"

active="fg=colour0 bg=colour1"
active_inv="fg=colour1 bg=colour0"

# Statusbar
set -g status-position bottom
set -g status-justify left
set -g status-style "$accent_inv"
set -g status-left-style "#{?client_prefix,$accent_alt,$accent}"
set -g status-left " #{session_name} #{?client_prefix,* #[$accent_alt_inv],#[$accent_inv]}"
set -g status-right-style "#{?client_prefix,$accent_alt,$accent}"
set -g status-right "#[$faded] #{pane_current_path}/ #{?client_prefix,#[$faded_alt_accent_alt],#[$faded_alt_accent]}#[default] %Y-%m-%d %H:%M "
set -g status-right-length 50
set -g status-left-length 10

setw -g window-status-current-style "$active"
setw -g window-status-current-format " #I #W #F #[$active_inv]"

setw -g window-status-style "$faded"
setw -g window-status-format " #I #W #F #[$faded_alt]"

setw -g window-status-separator "" 

setw -g window-status-bell-style "fg=colour2 bg=colour1"
