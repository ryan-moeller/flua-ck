-- A deadline is a point in time, not a length of time to wait.
local ck = require('ck')
local pthread = require('pthread')

local mode = ck.ec.mp

for _, size in ipairs({'ec32', 'ec64'}) do
	if ck.ec[size] then
		local ec = ck.ec[size].new(0)
		-- Wakes the waiter after 3 s in case the deadline is ignored.
		local safety = assert(pthread.create(function(cookie, size)
			local ck = require('ck')
			local pthread = require('pthread')
			os.execute('sleep 3')
			ck.ec[size].retain(cookie):inc(ck.ec.mp)
		end, ec:cookie(), size))
		local start = os.time()
		assert(not ec:wait(mode, 0, ck.ec.deadline(mode, 0, 50000000)))
		assert(os.time() - start <= 1)
		assert(ec:value() == 0)
		assert(safety:join())
	end
end
