const ReplicatedStorage = game:GetService("ReplicatedStorage")

const JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
const formatDuration = require(ReplicatedStorage.shared.platform.util.formatDuration)

const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

describe("formatDuration", function()
	it("shows zero as seconds", function()
		expect(formatDuration(0)).toBe("0s")
	end)

	it("skips units that are zero", function()
		expect(formatDuration(3605)).toBe("1h 5s")
	end)

	it("never goes negative", function()
		expect(formatDuration(-10)).toBe("0s")
	end)
end)
