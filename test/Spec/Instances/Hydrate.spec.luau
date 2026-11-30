--!strict
--!nolint LocalUnused
local task = nil -- Disable usage of Roblox's task scheduler

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Fusion = ReplicatedStorage.Fusion

local FusionModule = require(Fusion)
local Hydrate = require(Fusion.Instances.Hydrate)
local Value = require(Fusion.State.Value)
local doCleanup = require(Fusion.Memory.doCleanup)
local scoped = require(Fusion.Memory.scoped)

return function()
	local it = getfenv().it

	it("should return the instance it was passed", function()
		local expect = getfenv().expect

		local scope = {}
		local ins = Instance.new("Folder")
		expect(Hydrate(scope, ins) {}).to.equal(ins)
		doCleanup(scope)
		ins:Destroy()
	end)

	it("should apply properties to the instance", function()
		local expect = getfenv().expect

		local scope = {}
		local ins = Instance.new("Folder")
		Hydrate(scope, ins) {
			Name = "Jeremy"
		}
		expect(ins.Name).to.equal("Jeremy")
		doCleanup(scope)
		ins:Destroy()
	end)

	it("should not add the target instance to the scope or destroy it on cleanup", function()
		local expect = getfenv().expect

		local parent = Instance.new("Folder")
		local ins = Instance.new("Folder")
		ins.Parent = parent

		local scope = {}
		Hydrate(scope, ins) {
			Name = "Kept"
		}
		expect(#scope).to.equal(0)

		doCleanup(scope)
		expect(ins.Parent).to.equal(parent)
		expect(ins.Name).to.equal("Kept")

		parent:Destroy()
	end)

	it("should still clean up reactive bindings when the scope is cleaned up", function()
		local expect = getfenv().expect

		local valueScope = {}
		local name = Value(valueScope, "Before")

		local parent = Instance.new("Folder")
		local ins = Instance.new("Folder")
		ins.Parent = parent

		local hydrateScope = {}
		Hydrate(hydrateScope, ins) {
			Name = name
		}
		expect(ins.Name).to.equal("Before")

		name:set("Updated")
		expect(ins.Name).to.equal("Updated")

		doCleanup(hydrateScope)
		expect(ins.Parent).to.equal(parent)

		name:set("AfterCleanup")
		expect(ins.Name).to.equal("Updated")

		doCleanup(valueScope)
		parent:Destroy()
	end)

	it("should preserve concrete instance types with scope:Hydrate and scope:Clone", function()
		local expect = getfenv().expect

		local parent = Instance.new("Folder")
		local template = Instance.new("Frame")
		template.Name = "Template"
		template.Parent = parent

		local scope = scoped(FusionModule)
		local hydrated: Frame = scope:Hydrate(template) {
			Name = "HydratedTemplate"
		}
		expect(hydrated).to.equal(template)

		local cloned: Frame = scope:Hydrate(scope:Clone(template)) {
			Name = "ClonedCard",
			Parent = parent
		}
		expect(cloned).never.to.equal(template)
		expect(cloned.Name).to.equal("ClonedCard")

		doCleanup(scope)
		expect(template.Parent).to.equal(parent)
		expect(cloned.Parent).to.equal(nil)

		parent:Destroy()
	end)
end
