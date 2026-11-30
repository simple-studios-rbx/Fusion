--!strict
--!nolint LocalUnused
local task = nil -- Disable usage of Roblox's task scheduler

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Fusion = ReplicatedStorage.Fusion

local External = require(Fusion.External)
local Hydrate = require(Fusion.Instances.Hydrate)
local New = require(Fusion.Instances.New)
local Pivot = require(Fusion.Instances.Pivot)
local Value = require(Fusion.State.Value)
local doCleanup = require(Fusion.Memory.doCleanup)

return function()
	local it = getfenv().it

	it("should pivot a Part to a constant CFrame", function()
		local expect = getfenv().expect

		local targetCF = CFrame.new(10, 20, 30)
		local scope = {}
		local part = New(scope, "Part") {
			[Pivot] = targetCF
		} :: BasePart

		expect(part:GetPivot()).to.equal(targetCF)
		doCleanup(scope)
	end)

	it("should pivot a Model to a constant CFrame", function()
		local expect = getfenv().expect

		local targetCF = CFrame.new(-5, 12, 8)
		local scope = {}
		local model = New(scope, "Model") {
			[Pivot] = targetCF
		} :: Model

		expect(model:GetPivot()).to.equal(targetCF)
		doCleanup(scope)
	end)

	it("should bind and update pivot from a state object and stop after cleanup", function()
		local expect = getfenv().expect

		local stateScope = {}
		local cf = Value(stateScope, CFrame.new(1, 2, 3))

		local part = Instance.new("Part")
		local hydrateScope = {}
		Hydrate(hydrateScope, part) {
			[Pivot] = cf
		}
		expect(part:GetPivot()).to.equal(CFrame.new(1, 2, 3))

		cf:set(CFrame.new(4, 5, 6))
		expect(part:GetPivot()).to.equal(CFrame.new(4, 5, 6))

		doCleanup(hydrateScope)

		cf:set(CFrame.new(7, 8, 9))
		expect(part:GetPivot()).to.equal(CFrame.new(4, 5, 6))

		doCleanup(stateScope)
		part:Destroy()
	end)

	it("should throw when applied to a non-PVInstance", function()
		local expect = getfenv().expect

		local scope = {}
		expect(function()
			New(scope, "Folder") {
				[Pivot] = CFrame.new(1, 2, 3)
			}
		end).to.throw("cannotPivotInstance")
		doCleanup(scope)
	end)

	it("should throw useAfterDestroy when bound to a destroyed state object", function()
		local expect = getfenv().expect

		local deadScope = {}
		local deadCF = Value(deadScope, CFrame.new(1, 2, 3))
		doCleanup(deadScope)

		local scope = {}
		expect(function()
			New(scope, "Part") {
				[Pivot] = deadCF
			}
		end).to.throw("useAfterDestroy")
		doCleanup(scope)
	end)

	it("should log a non-fatal error for non-CFrame values", function()
		local expect = getfenv().expect

		local loggedErrors: {string} = {}
		local oldProvider = External.setExternalProvider({
			policies = { allowWebLinks = false },
			logErrorNonFatal = function(errorString: string)
				table.insert(loggedErrors, errorString)
			end,
			logWarn = function() end,
			doChoreImmediate = function(resume, ...)
				resume(...)
			end,
			doChoreDeferred = function(resume, ...)
				resume(...)
			end,
			startScheduler = function() end,
			stopScheduler = function() end,
		})

		local scope = {}
		local initialCF = CFrame.new(2, 3, 4)
		local cf: any = Value(scope, initialCF)
		local part = New(scope, "Part") {
			[Pivot] = cf
		} :: BasePart
		expect(part:GetPivot()).to.equal(initialCF)

		cf:set("not a cframe")
		expect(#loggedErrors).to.equal(1)
		expect(string.find(loggedErrors[1], "invalidPropertyType")).to.be.ok()
		expect(part:GetPivot()).to.equal(initialCF)

		doCleanup(scope)
		External.setExternalProvider(oldProvider)
	end)
end
