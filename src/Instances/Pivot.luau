--!strict
--!nolint LocalUnused
--!nolint LocalShadow
local task = nil -- Disable usage of Roblox's task scheduler

--[[
	A special key for property tables, which sets or reactively binds the
	world pivot of a PVInstance via :PivotTo().
]]

local Package = script.Parent.Parent
local Types = require(Package.Types)
local External = require(Package.External)
-- Logging
local parseError = require(Package.Logging.parseError)
-- Memory
local checkLifetime = require(Package.Memory.checkLifetime)
-- Graph
local Observer = require(Package.Graph.Observer)
-- State
local castToState = require(Package.State.castToState)
local peek = require(Package.State.peek)

local function applyPivot_unsafe(
	instance: PVInstance,
	cframe: CFrame
): ()
	instance:PivotTo(cframe)
end

local function setPivot(
	instance: PVInstance,
	value: unknown
): ()
	if typeof(value) ~= "CFrame" then
		External.logErrorNonFatal("invalidPropertyType", nil, instance.ClassName, "[Pivot]", "CFrame", typeof(value))
		return
	end

	local ok, err = xpcall(applyPivot_unsafe :: any, parseError, instance, value)
	if not ok then
		External.logErrorNonFatal("pivotSetError", err)
	end
end

local Pivot: Types.SpecialKey = {
	type = "SpecialKey",
	kind = "Pivot",
	stage = "self",
	apply = function(
		self: Types.SpecialKey,
		scope: Types.Scope<unknown>,
		value: unknown,
		applyTo: Instance
	): ()
		if not applyTo:IsA("PVInstance") then
			External.logError("cannotPivotInstance", nil, applyTo.ClassName)
		end
		local target = applyTo :: PVInstance

		if castToState(value) then
			local value = value :: Types.StateObject<unknown>
			checkLifetime.bOutlivesA(
				scope,
				target,
				value.scope,
				value.oldestChore,
				checkLifetime.formatters.boundPivot
			)
			Observer(scope, value :: any):onBind(function()
				setPivot(target, peek(value))
			end)
		else
			setPivot(target, value)
		end
	end
}

table.freeze(Pivot)
return Pivot
