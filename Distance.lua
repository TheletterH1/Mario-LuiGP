local PAGE_ADDR   = 0x0075
local globalX     = 0
local X_ADDR      = 0x0090
local lastPage    = memory.readbyte(PAGE_ADDR)
local lastX       = memory.readbyte(X_ADDR)
i = 0

while true do
	local currentX    = memory.readbyte(X_ADDR)
	local currentPage = memory.readbyte(PAGE_ADDR)

	-- Absolute X position across pages
	local pageDelta = currentPage - lastPage
	if pageDelta >  128 then pageDelta = pageDelta - 256 end
	if pageDelta < -128 then pageDelta = pageDelta + 256 end
	globalX = globalX + pageDelta * 256

	local delta = currentX - lastX
	if delta >  128 then delta = delta - 256 end
	if delta < -128 then delta = delta + 256 end
	globalX = globalX + delta

	lastX    = currentX
	lastPage = currentPage
	if i % 100 == 0 then
		print(globalX)
	end
	emu.frameadvance()
	i = i + 1
end
