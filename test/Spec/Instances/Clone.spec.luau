--!strict
--!nolint LocalUnused
local task = nil -- Disable usage of Roblox's task scheduler

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Fusion = ReplicatedStorage.Fusion

local FusionModule = require(Fusion)
local Clone = require(Fusion.Instances.CloneInstance)
local doCleanup = require(Fusion.Memory.doCleanup)
local scoped = require(Fusion.Memory.scoped)

return function()
	local it = getfenv().it

	it("should clone an instance and preserve properties and children", function()
		local expect = getfenv().expect

		local template = Instance.new("Folder")
		template.Name = "Template"
		local child = Instance.new("Frame")
		child.Name = "Child"
		child.Parent = template

		local scope = {}
		local cloned = Clone(scope, template)
		expect(cloned).never.to.equal(template)
		expect(cloned:IsA("Folder")).to.be.ok()
		expect(cloned.Name).to.equal("Template")
		expect(cloned:FindFirstChild("Child")).to.be.ok()
		expect(cloned:FindFirstChild("Child")).never.to.equal(child)

		doCleanup(scope)
		template:Destroy()
	end)

	it("should add the clone to the scope and clean it up without destroying the template", function()
		local expect = getfenv().expect

		local container = Instance.new("Folder")
		local template = Instance.new("Folder")
		template.Name = "Original"
		template.Parent = container

		local scope = {}
		local cloned = Clone(scope, template)
		cloned.Parent = container
		expect(#scope).to.equal(1)
		expect(scope[1]).to.equal(cloned)

		doCleanup(scope)
		expect(cloned.Parent).to.equal(nil)
		expect(template.Parent).to.equal(container)

		container:Destroy()
	end)

	it("should work as a scope method and preserve instance types", function()
		local expect = getfenv().expect

		local template = Instance.new("Frame")
		template.Name = "Card"

		local scope = scoped(FusionModule)
		local cloned: Frame = scope:Clone(template)
		expect(cloned).never.to.equal(template)
		expect(cloned:IsA("Frame")).to.be.ok()
		expect(cloned.Name).to.equal("Card")

		doCleanup(scope)
		template:Destroy()
	end)

	it("should still clone instances that have a child named Clone", function()
		local expect = getfenv().expect

		local template = Instance.new("Folder")
		local child = Instance.new("Folder")
		child.Name = "Clone"
		child.Parent = template

		local scope = {}
		local cloned = Clone(scope, template)
		expect(cloned).never.to.equal(template)
		expect(cloned:FindFirstChild("Clone")).to.be.ok()

		doCleanup(scope)
		template:Destroy()
	end)

	it("should throw for non-archivable instances without inserting into scope", function()
		local expect = getfenv().expect

		local template = Instance.new("Folder")
		template.Archivable = false

		local scope = {}
		expect(function()
			Clone(scope, template)
		end).to.throw("cannotCloneInstance")
		expect(#scope).to.equal(0)

		doCleanup(scope)
		template:Destroy()
	end)

	it("should throw for non-instance targets without inserting into scope", function()
		local expect = getfenv().expect

		local scope = {}
		expect(function()
			Clone(scope, {} :: any)
		end).to.throw("cannotCloneInstance")
		expect(#scope).to.equal(0)

		doCleanup(scope)
	end)
end
