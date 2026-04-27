local BASE_DIR       = "c:\\Users\\josep\\AppData\\Local\\Temp\\Rar$EXa32060.43925.rartemp\\Lua\\851 Scripts\\"          -- folder shared by both scripts
local POPULATION_LUA = BASE_DIR .. "population.lua"
local READY_FLAG     = BASE_DIR .. "ready.flag"
local FITNESS_FILE   = BASE_DIR .. "fitness.txt"
local DONE_FLAG      = BASE_DIR .. "done.flag"

local POLL_FRAMES    = 30   

local RETURN_TO_MAP  = 0x0014
local LIVES          = 0x0736
local X_ADDR         = 0x0090

print(io.popen("cd"):read("*l"))

local function file_exists(path)
    local f = io.open(path, "r")
    if f then 
        f:close() 
        return true 
    end
    return false
end

local function delete_file(path)
    os.remove(path)
end

local function write_file(path, content)
    local f = io.open(path, "w")
    if f then
        f:write(content)
        f:close()
    end
end

local function evaluate_individual(actions)
    savestate.loadslot(1)

    local lastLives   = memory.readbyte(LIVES)
    local lastX       = memory.readbyte(X_ADDR)
    local globalX     = 0
    local maxGlobalX = 0

    local PAGE_ADDR   = 0x0075
    local PIPE_TIMER  = 0x0545
    local lastPage    = memory.readbyte(PAGE_ADDR)

    local gottenToPipe = false
    local enteredPipe = false
    local beatLevel   = false

    local actionIndex  = 1
    local frameCounter = 0
    local done         = false
    local fitnessValue = 0

    while not done do
        local returnFlag  = memory.readbyte(RETURN_TO_MAP)
        local lives       = memory.readbyte(LIVES)
        local currentX    = memory.readbyte(X_ADDR)
        local currentPage = memory.readbyte(PAGE_ADDR)
        local pipeTimer   = memory.readbyte(PIPE_TIMER)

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

        if globalX > maxGlobalX then
            maxGlobalX = globalX
        end

        if globalX >= 2600 then
            gottenToPipe = true
        end

        if gottenToPipe then
            if globalX < 2300 then
                enteredPipe = true
            end
        end

        if returnFlag ~= 0 then
            local died = false
            for i = 1, 20 do
                emu.frameadvance()
                if memory.readbyte(LIVES) < lastLives then
                    died = true
                    break
                end
            end
            if died then
                print("[BizHawk] Player died. globalX = " .. maxGlobalX)
                fitnessValue = maxGlobalX
            else
                beatLevel = true
                print("[BizHawk] Level complete! globalX = " .. maxGlobalX)
                fitnessValue = maxGlobalX
            end
            done = true
        end

        lastLives = lives

        if not done then
            if actionIndex <= #actions then
                local currentAction = actions[actionIndex]
                local inputs        = currentAction[1]
                local duration      = currentAction[2]

                joypad.set(inputs, 1)
                frameCounter = frameCounter + 1

                if frameCounter >= duration then
                    actionIndex  = actionIndex + 1
                    frameCounter = 0
                end
            else
                print("[BizHawk] Ran out of moves, globalX = " .. maxGlobalX)
                done = true
                fitnessValue = maxGlobalX
            end

            emu.frameadvance()
        end
    end

    if enteredPipe then
        fitnessValue = fitnessValue + 2000
    end
    if beatLevel then
        fitnessValue = fitnessValue + 2000
    end
    return fitnessValue
end

print("[BizHawk] Runner started. Waiting for Python GP...")

while true do

    local waited = 0
    while not file_exists(READY_FLAG) do
        emu.frameadvance()
        waited = waited + 1
        if waited % 60 == 0 then
            print("[BizHawk] Still waiting for ready.flag ...")
        end
    end

    print("[BizHawk] Detected ready.flag — loading population...")

    local ok, population = pcall(dofile, POPULATION_LUA)
    if not ok then
        print("[BizHawk] ERROR loading population.lua: " .. tostring(population))
        delete_file(READY_FLAG)
    else
        local fitness = {}
        for i = 1, #population do
            print(string.format("[BizHawk] Evaluating individual %d / %d ...", i, #population))
            fitness[i] = evaluate_individual(population[i])
            print(string.format("[BizHawk]   -> fitness = %d", fitness[i]))
        end

        write_file(FITNESS_FILE, table.concat(fitness, ","))
        print("[BizHawk] Wrote fitness.txt: " .. table.concat(fitness, ","))

        delete_file(READY_FLAG)
        write_file(DONE_FLAG, "done\n")
        print("[BizHawk] Wrote done.flag — signalling Python GP.")
    end
end