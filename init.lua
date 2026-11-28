-- vim: set ft=lua:

--- === AppSpecificHotkeys ===
---
--- A Hammerspoon Spoon for hotkeys that only work while a given app is in front.
---
--- Download: https://github.com/hugoh/AppSpecificHotkeys.spoon/releases/latest

local obj = {}
obj.__index = obj

obj.name = "AppSpecificHotkeys"
obj.version = "dev"
obj.author = "Hugo Haas"
obj.license = "MIT"
obj.homepage = "https://github.com/hugoh/AppSpecificHotkeys.spoon"

obj.log = hs.logger.new("AppSpecificHotkeys", "info")

obj._hotkeys = {}

--- AppSpecificHotkeys:init()
--- Method
--- Called automatically by `hs.loadSpoon()`. Logs the loaded version.
function obj:init()
	self.log.f("Loaded %s v%s", self.name, self.version)
	return self
end

local function setEnabled(hotkeys, enabled)
	for _, hotkey in ipairs(hotkeys or {}) do
		if enabled then
			hotkey:enable()
		else
			hotkey:disable()
		end
	end
end

function obj:_activate(app)
	local bundleID = app and app:bundleID()
	local hotkeys = bundleID and self._hotkeys[bundleID]
	if hotkeys ~= self._active then
		setEnabled(self._active, false)
		self._active = hotkeys
	end
	setEnabled(hotkeys, true)
end

--- AppSpecificHotkeys:register(bundleID, mappings) -> AppSpecificHotkeys
--- Method
--- Adds hotkeys that are enabled only while an app is in front.
---
--- Parameters:
---  * bundleID - The app's bundle identifier, such as `com.apple.mail`
---  * mappings - A list of tables with:
---   * mods - A list of modifiers, such as `{ "ctrl", "shift" }`
---   * key - The key
---   * func - The function to call when the hotkey is pressed
---
--- Returns:
---  * The AppSpecificHotkeys object, for method chaining
function obj:register(bundleID, mappings)
	local hotkeys = self._hotkeys[bundleID] or {}
	for _, mapping in ipairs(mappings) do
		table.insert(hotkeys, hs.hotkey.new(mapping.mods, mapping.key, mapping.func))
	end
	self._hotkeys[bundleID] = hotkeys
	if self:isRunning() then self:_activate(hs.application.frontmostApplication()) end
	return self
end

--- AppSpecificHotkeys:isRunning() -> boolean
--- Method
--- Returns whether apps are being watched.
function obj:isRunning() return self._watcher ~= nil end

--- AppSpecificHotkeys:start() -> AppSpecificHotkeys
--- Method
--- Starts enabling hotkeys for the app in front.
---
--- Returns:
---  * The AppSpecificHotkeys object, for method chaining
function obj:start()
	if self:isRunning() then return self end
	self._watcher = hs.application.watcher.new(function(_, event, app)
		if event == hs.application.watcher.activated then self:_activate(app) end
	end)
	self._watcher:start()
	self:_activate(hs.application.frontmostApplication())
	return self
end

--- AppSpecificHotkeys:stop() -> AppSpecificHotkeys
--- Method
--- Disables the hotkeys and stops watching apps.
---
--- Returns:
---  * The AppSpecificHotkeys object, for method chaining
function obj:stop()
	if self._watcher then
		self._watcher:stop()
		self._watcher = nil
	end
	setEnabled(self._active, false)
	self._active = nil
	return self
end

return obj
