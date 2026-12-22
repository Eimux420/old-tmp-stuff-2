return function(pathPattern, namePattern)
	local Tests = game:GetService("ServerScriptService").Tests
	local root = Tests.Specs
	local started = os.clock()
	local status, result = require(Tests.Packages.Jest).runCLI(root, {
		ci = false,
		verbose = false,
		testPathPattern = pathPattern,
		testNamePattern = namePattern,
	}, { root }):awaitStatus()
	if status == "Rejected" then
		return "RUNNER ERROR " .. tostring(result)
	end
	local results = result.results
	local out = {
		`success {results.success} passed {results.numPassedTests} failed {results.numFailedTests} not loaded {results.numRuntimeErrorTestSuites} files {results.numTotalTestSuites} in {math.round((os.clock() - started) * 10) / 10} s`,
	}
	for _, file in results.testResults do
		if file.testExecError ~= nil then
			table.insert(out, `LOAD ERROR {file.testFilePath}: {string.sub(tostring(file.failureMessage), 1, 900)}`)
		end
		for _, case in file.testResults do
			if case.status == "failed" then
				table.insert(out, `FAILED {case.fullName}\n{string.sub(table.concat(case.failureMessages or {}, "\n"), 1, 700)}`)
			end
		end
	end
	return table.concat(out, "\n")
end
