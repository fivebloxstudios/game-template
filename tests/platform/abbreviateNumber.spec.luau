const ReplicatedStorage = game:GetService("ReplicatedStorage")

const JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
const abbreviateNumber = require(ReplicatedStorage.shared.platform.util.abbreviateNumber)

const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

describe("abbreviateNumber", function()
	it("leaves numbers under a thousand alone", function()
		expect(abbreviateNumber(950)).toBe("950")
	end)

	it("keeps one decimal and drops it when it's zero", function()
		expect(abbreviateNumber(1500)).toBe("1.5K")
		expect(abbreviateNumber(150000000000)).toBe("150B")
	end)

	it("keeps the sign of negative numbers", function()
		expect(abbreviateNumber(-2500)).toBe("-2.5K")
	end)
end)
