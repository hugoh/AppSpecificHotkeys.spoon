# AppSpecificHotkeys Spoon

> [!IMPORTANT]
> [Hammerspoon 2](https://github.com/Hammerspoon/Hammerspoon2) has been released.
> This Spoon is for Hammerspoon 1 and is no longer maintained.
> Use [AppSpecificHotkeys.spoon2](https://github.com/hugoh/AppSpecificHotkeys.spoon2) instead.

[![MIT License](https://img.shields.io/badge/License-MIT-blue.svg)](https://opensource.org/licenses/MIT)
[![Hammerspoon Spoon](https://img.shields.io/badge/Hammerspoon-Spoon-FFA500.svg)](https://appspecifichotkeys-spoon.larve.net/)

A Hammerspoon Spoon for hotkeys that only work while a given app is in front. In other apps the keys keep their usual meaning.

**Repository**: [https://github.com/hugoh/AppSpecificHotkeys.spoon](https://github.com/hugoh/AppSpecificHotkeys.spoon)

## Installation

Download `AppSpecificHotkeys.spoon.zip` from the [latest release](https://github.com/hugoh/AppSpecificHotkeys.spoon/releases/latest), unzip it, move `AppSpecificHotkeys.spoon` to `~/.hammerspoon/Spoons/`, and reload Hammerspoon.

## Usage

```lua
hs.loadSpoon("AppSpecificHotkeys")
spoon.AppSpecificHotkeys
  :register("com.apple.mail", {
    { mods = { "ctrl", "shift" }, key = "space", func = function() hs.alert.show("Mail") end },
  })
  :start()
```

## API documentation

Full [API reference](https://appspecifichotkeys-spoon.larve.net/) is generated from the docstrings in `init.lua` (`mise run docs`).
