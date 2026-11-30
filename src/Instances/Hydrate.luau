--!strict
--!nolint LocalUnused
--!nolint LocalShadow
local task = nil -- Disable usage of Roblox's task scheduler

--[[
	Processes and returns an existing instance, with options for setting
	properties, event handlers and other attributes on the instance.

	Does not add the target instance itself to the scope for cleanup; only
	bindings, connections, and other chores created by applying properties are
	cleaned up with the scope.
]]

local Package = script.Parent.Parent
local Types = require(Package.Types)
local applyInstanceProps = require(Package.Instances.applyInstanceProps)

local function Hydrate<T>(
	scope: Types.Scope<unknown>,
	target: T & Instance
): (propertyTable: Types.PropertyTable) -> T
	return function(
		props: Types.PropertyTable
	): T
		applyInstanceProps(scope, props, target)
		return target
	end
end

return Hydrate :: Types.HydrateConstructor
