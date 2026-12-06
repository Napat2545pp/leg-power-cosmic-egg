-- Run in Studio (Edit mode) after:  python tools/sync/build_bundle.py
-- and while:  python -m http.server 8123 --bind 127.0.0.1 --directory tools/sync/out
-- Creates or updates every script from Game/. It does not delete scripts removed from disk.
local HttpService = game:GetService("HttpService")
local entries = HttpService:JSONDecode(HttpService:GetAsync("http://127.0.0.1:8123/bundle.json", true))
local log = {}
for _, e in entries do
	local parent = game:GetService(e.path[1])
	for i = 2, #e.path - 1 do
		local child = parent:FindFirstChild(e.path[i])
		if not child then
			child = Instance.new("Folder")
			child.Name = e.path[i]
			child.Parent = parent
		end
		parent = child
	end
	local name = e.path[#e.path]
	local s = parent:FindFirstChild(name)
	if s and s.ClassName ~= e.className then
		s:Destroy()
		s = nil
	end
	local state = if s then (if s.Source == e.source then "same" else "updated") else "created"
	if not s then
		s = Instance.new(e.className)
		s.Name = name
	end
	if state ~= "same" then
		s.Source = e.source
	end
	s.Parent = parent
	if state ~= "same" then
		table.insert(log, state .. " " .. s:GetFullName())
	end
end
return #entries .. " scripts checked\n" .. table.concat(log, "\n")
