return function(t)
	local security = require(game.ServerScriptService.Server.Services.Security)
	local expect = t.expect

	t.test("base visit accepts live user IDs and self visit only", function()
		expect.truthy(security.IsValidVisitUserId(nil, false))
		expect.truthy(security.IsValidVisitUserId(1, false))
		expect.truthy(security.IsValidVisitUserId(2 ^ 53, false))
		expect.falsy(security.IsValidVisitUserId(-1, false))
		expect.falsy(security.IsValidVisitUserId(0, false))
	end)

	t.test("base visit permits bounded negative Studio player IDs only in Studio", function()
		expect.truthy(security.IsValidVisitUserId(-1, true))
		expect.truthy(security.IsValidVisitUserId(-1000, true))
		expect.falsy(security.IsValidVisitUserId(-1001, true))
		expect.falsy(security.IsValidVisitUserId(0, true))
		expect.falsy(security.IsValidVisitUserId(-1, false))
	end)

	t.test("base visit rejects malformed identity values", function()
		expect.falsy(security.IsValidVisitUserId("-1", true))
		expect.falsy(security.IsValidVisitUserId(1.5, false))
		expect.falsy(security.IsValidVisitUserId(math.huge, false))
		expect.falsy(security.IsValidVisitUserId(0 / 0, true))
	end)
end
