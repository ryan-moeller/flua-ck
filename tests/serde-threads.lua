-- Threads that load ck after earlier threads have exited reuse their records.
local pthread = require('pthread')
require('ck')

for _ = 1, 8 do
	local barrier = pthread.barrier.new(2)
	local threads = {}
	for i = 1, 2 do
		threads[i] = assert(pthread.create(function(cookie)
			require('ck')
			local pthread = require('pthread')
			pthread.barrier.retain(cookie):wait()
		end, barrier:cookie()))
	end
	for i = 1, 2 do
		assert(threads[i]:join())
	end
end
