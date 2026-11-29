-- Runs every spec in ServerScriptService.tests with Jest. scripts/test.ps1 sends this to a Roblox server through
-- Open Cloud Luau Execution, so it is not part of the game. The returned table is what the pipeline reads.

const ReplicatedStorage = game:GetService("ReplicatedStorage")
const ServerScriptService = game:GetService("ServerScriptService")

const Jest = require(ReplicatedStorage.DevPackages.Jest)

const tests = ServerScriptService.tests

const status, result = Jest.runCLI(tests, { ci = true, verbose = true }, { tests }):awaitStatus()
if status == "Rejected" then
	error(tostring(result))
end

return {
	success = result.results.success,
	passed = result.results.numPassedTests,
	failed = result.results.numFailedTests,
	total = result.results.numTotalTests,
}
