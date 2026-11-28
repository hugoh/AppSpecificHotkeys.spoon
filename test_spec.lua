local hs_mock = require("hs_mock")

local MAIL, EDITOR = "com.example.mail", "com.example.editor"

local hs, ctl, Spoon, pressed

local function app(bundleID)
	return { bundleID = function() return bundleID end }
end

local function activate(bundleID)
	ctl.frontmost = app(bundleID)
	ctl.appEvent(bundleID, hs.application.watcher.activated, ctl.frontmost)
end

local function mapping(key)
	return { mods = { "ctrl" }, key = key, func = function() table.insert(pressed, key) end }
end

local function enabledKeys()
	local keys = {}
	for _, hk in ipairs(ctl.hotkeys) do
		if hk.enabled then table.insert(keys, hk.key) end
	end
	return keys
end

before_each(function()
	hs, ctl = hs_mock.new()
	_G.hs = hs
	pressed = {}
	ctl.frontmost = app("com.example.other")
	Spoon = dofile("init.lua")
	Spoon:register(MAIL, { mapping("a"), mapping("b") }):register(EDITOR, { mapping("c") })
end)

after_each(function() Spoon:stop() end)

describe("register", function()
	it("binds nothing before start", function() assert.are.same({}, enabledKeys()) end)

	it("calls the mapping's function when the hotkey is pressed", function()
		ctl.hotkeys[1].pressed()
		assert.are.same({ "a" }, pressed)
	end)

	it("adds to an app's earlier mappings", function()
		Spoon:register(MAIL, { mapping("d") }):start()
		activate(MAIL)
		assert.are.same({ "a", "b", "d" }, enabledKeys())
	end)

	it("enables right away for the app already in front once started", function()
		Spoon:start()
		activate("com.example.late")
		Spoon:register("com.example.late", { mapping("e") })
		assert.are.same({ "e" }, enabledKeys())
	end)
end)

describe("switching apps", function()
	it("enables the keys of the app already in front at start", function()
		ctl.frontmost = app(MAIL)
		Spoon:start()
		assert.are.same({ "a", "b" }, enabledKeys())
	end)

	it("swaps keys as apps are activated", function()
		Spoon:start()
		activate(MAIL)
		assert.are.same({ "a", "b" }, enabledKeys())
		activate(EDITOR)
		assert.are.same({ "c" }, enabledKeys())
		activate("com.example.other")
		assert.are.same({}, enabledKeys())
	end)

	it("ignores other application events", function()
		Spoon:start()
		activate(MAIL)
		ctl.appEvent(EDITOR, hs.application.watcher.launched, app(EDITOR))
		assert.are.same({ "a", "b" }, enabledKeys())
	end)

	it("copes with an app that has no bundle id", function()
		Spoon:start()
		activate(MAIL)
		activate(nil)
		assert.are.same({}, enabledKeys())
	end)
end)

describe("start/stop", function()
	it("reports whether it is running", function()
		assert.is_false(Spoon:isRunning())
		assert.is_true(Spoon:start():isRunning())
		assert.is_false(Spoon:stop():isRunning())
	end)

	it("start() twice keeps a single watcher", function()
		Spoon:start():start()
		assert.are.equal(1, #ctl.appWatchers)
	end)

	it("stop() disables the keys and stops watching", function()
		Spoon:start()
		activate(MAIL)
		Spoon:stop()
		activate(EDITOR)
		assert.are.same({}, enabledKeys())
	end)

	it("stop() is safe when nothing is active or it never started", function()
		assert.has_no.errors(function() Spoon:stop():start():stop() end)
	end)
end)
