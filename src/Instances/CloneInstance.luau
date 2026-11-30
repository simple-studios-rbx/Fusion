--!strict
--!nolint LocalUnused
--!nolint LocalShadow
local task = nil -- Disable usage of Roblox's task scheduler

--[[
	Clones an existing instance, adds the clone to the given scope for cleanup,
	and returns it.
]]

local Package = script.Parent.Parent
local Types = require(Package.Types)
local External = require(Package.External)

local function cloneInstance(
	target: Instance
): Instance?
	return target:Clone()
end

local function Clone<T>(
	scope: Types.Scope<unknown>,
	target: T & Instance
): T
	if typeof(target) ~= "Instance" then
		External.logError("cannotCloneInstance", nil, tostring(target), typeof(target))
	end

	if not target.Archivable then
		External.logError("cannotCloneInstance", nil, target.Name, target.ClassName)
	end

	local ok, clone = pcall(cloneInstance, target)
	if not ok or clone == nil then
		External.logError("cannotCloneInstance", nil, target.Name, target.ClassName)
	end

	table.insert(scope, clone :: Instance)

	return clone :: any
end

return Clone :: Types.CloneConstructor
