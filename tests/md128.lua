local ck = require('ck')
local pr = ck.shared.pr

-- neg_is_zero reports whether the result is zero.
assert(pr.new(0):neg_is_zero() == true)
assert(pr.new(5):neg_is_zero() == false)

-- Typed view components: v[i] is element i of the 128-bit value, 1-based.
local views = {u8 = 16, u16 = 8, u32 = 4, u64 = 2, c = 16, i = 4, u = 4}
for name, n in pairs(views) do
	local V = function(x) return x end
	if name == 'c' then V = string.char end
	for k = 1, n do
		local v = pr.md128.new()[name]
		for j = 1, n do v[j]:store(V(1)) end
		v[k]:store(V(0))
		for j = 1, n do
			assert(v[j]:load() == V(j == k and 0 or 1), name .. '[' .. j .. ']')
		end
		assert(v[k]:neg_is_zero() == true, name)
		v[k]:store(V(5))
		assert(v[k]:neg_is_zero() == false, name)
		assert(v[k]:load() ~= V(5), name)
	end
	for _, k in ipairs({0, n + 1}) do
		assert(not pcall(function() return pr.md128.new()[name][k]:load() end), name .. '[' .. k .. ']')
	end
end
