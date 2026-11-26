"""Custom kitty tab titles: render the OSC 7501 program-status icon.

kitty loads this module from the config directory and exposes draw_title() as
the {custom} field of tab_title_template. It returns only the colored status
icon; the template appends the session name. If this file is missing or throws,
{custom} is empty and the tab falls back to a plain session name.

opencode.nvim reports these states through the Program Status Protocol:
  blocked on the user (permission/question), failed, finished, working.

kitty's combined status string contains its own built-in glyphs, so we detect
those and swap in the icons below, preserving any count/progress suffix.
"""

# kitty's own OSC 7501 glyphs, used only for detection.
KITTY_BLOCKED = "\uf071"
KITTY_ERROR = "\ue654"
KITTY_DONE = "\uf00c"
KITTY_WORKING = "\uf110"

# Icons rendered in the tab title.
BLOCKED = "\U000f0d70"
ERROR = "\uea87"
DONE = "\uf00c"
WORKING = "\uf110"


def draw_title(data):
    status = data["tab"].program_status
    if not status:
        return ""

    fmt = data["fmt"]
    if KITTY_BLOCKED in status:
        color = fmt.fg.color6  # cyan
        status = status.replace(KITTY_BLOCKED, BLOCKED)
    elif KITTY_ERROR in status:
        color = fmt.fg.color1  # red
        status = status.replace(KITTY_ERROR, ERROR)
    elif KITTY_DONE in status:
        color = fmt.fg.color2  # green
        status = status.replace(KITTY_DONE, DONE)
    else:
        color = fmt.fg.color6  # cyan
        status = status.replace(KITTY_WORKING, WORKING)

    # status already includes its trailing spacing; reset to the tab foreground
    # before the template appends the session name.
    return f"{color}{status}{fmt.fg.tab}"
