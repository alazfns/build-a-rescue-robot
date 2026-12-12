-- RunUnitTest: ServerStorage.UnitTest.Cases altındaki test modüllerini çalıştırır.
-- Kaynak: Roblox Studio MCP "rbx-unit-test" skill'indeki hazır koşucu; Lua 5.1 sözdizimine çevrildi (+= yok).
-- Her test modülü function(t) döndürür; t.test(ad, fn) ve t.expect kullanır.
-- Kullanım (Play sırasında, sunucuda):
--   require(game.ServerStorage.UnitTest.RunUnitTest)(filtre, zamanAsimi)
local ServerStorage = game:GetService("ServerStorage")

local function fmt(v)
	if type(v) == "string" then
		return string.format("%q", v)
	end
	return tostring(v)
end

local expect = {}
function expect.equal(actual, expected)
	if actual ~= expected then
		error(string.format("expected %s, got %s", fmt(expected), fmt(actual)), 2)
	end
end
function expect.truthy(value, msg)
	if not value then
		error(msg or string.format("expected truthy, got %s", fmt(value)), 2)
	end
end
function expect.falsy(value)
	if value then
		error(string.format("expected falsy, got %s", fmt(value)), 2)
	end
end
function expect.near(actual, expected, tolerance)
	tolerance = tolerance or 1e-6
	if type(actual) ~= "number" or math.abs(actual - expected) > tolerance then
		error(string.format("expected %s within %s of %s", fmt(actual), fmt(tolerance), fmt(expected)), 2)
	end
end
function expect.throws(fn)
	local ok, err = pcall(fn)
	if ok then
		error("expected the function to throw, but it returned normally", 2)
	end
	return err
end
-- Liste boş olmalı; değilse içindekileri yazar (veri bütünlüğü testleri için).
function expect.empty(list, what)
	if #list > 0 then
		error(string.format("%s (%d): %s", what or "expected empty list", #list, table.concat(list, ", ")), 2)
	end
end

local function runOne(fn, timeout)
	local done, ok, err = false, false, nil
	local cpuStart = os.clock()
	task.spawn(function()
		ok, err = pcall(fn)
		done = true
	end)
	local waited = 0
	while not done and waited < timeout do
		waited = waited + task.wait()
	end
	local elapsed = waited > 0 and waited or (os.clock() - cpuStart)
	if not done then
		return "timeout", elapsed, string.format("exceeded %.1fs", timeout)
	elseif ok then
		return "pass", elapsed, nil
	else
		return "fail", elapsed, tostring(err)
	end
end

return function(filter, timeout)
	timeout = timeout or 5
	local totals = { run = 0, passed = 0, failed = 0, failures = {} }
	local sessionStart = os.clock()

	for _, module in ipairs(ServerStorage.UnitTest.Cases:GetDescendants()) do
		if module:IsA("ModuleScript") and (filter == nil or string.find(module.Name, filter, 1, true)) then
			local okRequire, caseFn = pcall(require, module)
			if not okRequire or type(caseFn) ~= "function" then
				totals.run = totals.run + 1
				totals.failed = totals.failed + 1
				warn(string.format("[FAIL] %s | case did not return a function: %s", module.Name, tostring(caseFn)))
			else
				local t = { expect = expect }
				function t.test(name, fn)
					totals.run = totals.run + 1
					local status, elapsed, message = runOne(fn, timeout)
					if status == "pass" then
						totals.passed = totals.passed + 1
						print(string.format("[PASS] %s > %s (%.3fs)", module.Name, name, elapsed))
					else
						totals.failed = totals.failed + 1
						table.insert(totals.failures, module.Name .. " > " .. name .. " | " .. tostring(message))
						warn(string.format("[%s] %s > %s (%.3fs) | %s", string.upper(status), module.Name, name, elapsed, message))
					end
				end
				local okRun, runErr = pcall(caseFn, t)
				if not okRun then
					totals.run = totals.run + 1
					totals.failed = totals.failed + 1
					warn(string.format("[FAIL] %s | error while building cases: %s", module.Name, tostring(runErr)))
				end
			end
		end
	end

	print(string.format("[SUMMARY] %d run, %d passed, %d failed, %.3fs", totals.run, totals.passed, totals.failed, os.clock() - sessionStart))
	return totals
end
