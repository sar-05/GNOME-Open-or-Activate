# GNOME Open or Activate

Simple script to either launch a specific app or, if it exists, activate a
specific window in the current workspace (based on its Wayland app ID).

It heavily relies on [this GNOME extension](https://github.com/ickyicky/window-calls)
(it's basically just a wrapper of it).


## Usage

```bash
./gnome-open-or-activate.sh <wm_class> <command>
```
