savestate.loadslot(10)

local best = {
    {{A=true, Down=true, Left=true}, 90},
    {{A=true, B=true, Down=true, Left=true, Right=true}, 32},
    {{B=true, Down=true, Right=true, Up=true}, 78},
    {{B=true, Right=true}, 46},
    {{Right=true, Up=true}, 80},
    {{A=true, B=true, Left=true}, 7},
    {{B=true, Down=true, Right=true}, 54},
    {{Right=true, Up=true}, 96},
    {{A=true, B=true, Down=true, Right=true, Up=true}, 90},
    {{Down=true, Left=true}, 100},
    {{A=true, B=true, Right=true, Up=true}, 42},
    {{A=true, Down=true, Right=true}, 31},
    {{A=true, Left=true, Up=true}, 30},
    {{A=true, B=true, Up=true}, 87},
    {{B=true}, 83},
    {{A=true, Right=true, Up=true}, 45},
    {{A=true, Down=true, Right=true}, 63},
    {{Left=true, Right=true}, 9},
    {{A=true, Right=true, Up=true}, 69},
    {{B=true, Left=true, Up=true}, 9},
    {{B=true, Up=true}, 61},
    {{B=true, Right=true, Up=true}, 41},
    {{A=true, Down=true, Up=true}, 80},
    {{Right=true, Up=true}, 73},
    {{A=true, B=true, Left=true, Right=true}, 56},
    {{B=true, Left=true, Right=true, Up=true}, 65},
    {{B=true, Down=true}, 33},
    {{A=true, Down=true, Left=true}, 71},
    {{B=true, Right=true, Up=true}, 81},
    {{Down=true, Right=true}, 13},
    {{A=true, Down=true, Right=true, Up=true}, 82},
    {{A=true, Left=true, Right=true}, 29},
    {{B=true, Down=true, Right=true}, 70},
    {{A=true, Down=true, Left=true, Right=true}, 30},
    {{A=true, B=true, Down=true, Left=true, Up=true}, 79},
    {{A=true, Left=true, Right=true}, 38},
    {{A=true, B=true, Up=true}, 80},
    {{B=true, Right=true}, 95},
    {{A=true, Down=true, Left=true, Up=true}, 69},
    {{Down=true, Right=true}, 22},
    {{B=true}, 67},
    {{B=true, Down=true, Right=true, Up=true}, 24},
    {{}, 1},
    {{B=true, Down=true, Up=true}, 99},
    {{A=true, Right=true}, 53},
    {{B=true, Down=true}, 34},
    {{Left=true}, 53},
    {{A=true, Down=true, Right=true}, 44},
    {{Down=true, Left=true, Up=true}, 7},
    {{A=true, Down=true, Up=true}, 6},
    {{A=true, B=true, Down=true, Right=true, Up=true}, 81},
    {{A=true, B=true, Up=true}, 54},
    {{Left=true, Right=true, Up=true}, 58},
    {{Left=true, Right=true}, 58},
    {{B=true, Down=true, Up=true}, 14},
    {{A=true, Right=true, Up=true}, 41},
    {{Down=true, Right=true}, 93},
    {{A=true, Up=true}, 73},
    {{A=true, Down=true}, 82},
    {{B=true, Left=true, Right=true, Up=true}, 15},
    {{A=true, B=true, Down=true, Left=true, Right=true}, 75},
    {{Down=true, Left=true, Up=true}, 99},
    {{B=true, Down=true, Left=true, Right=true, Up=true}, 64},
    {{A=true, B=true, Down=true, Right=true}, 94},
    {{B=true, Down=true, Left=true}, 56},
    {{A=true, Left=true, Right=true, Up=true}, 33},
    {{Down=true, Left=true}, 45},
    {{A=true, B=true, Left=true, Up=true}, 93},
    {{A=true, B=true, Down=true, Left=true}, 95},
    {{B=true, Down=true, Right=true}, 2},
    {{A=true, B=true, Down=true}, 32},
    {{Down=true, Up=true}, 5},
    {{A=true, B=true, Left=true, Right=true, Up=true}, 70},
    {{B=true, Down=true, Right=true}, 7},
    {{Left=true, Right=true, Up=true}, 74},
    {{Down=true, Right=true}, 73},
    {{A=true, B=true, Left=true, Up=true}, 83},
    {{A=true, B=true, Down=true, Left=true, Up=true}, 98},
    {{A=true, Down=true, Left=true, Right=true, Up=true}, 50},
    {{A=true, Down=true, Up=true}, 25},
    {{A=true, B=true, Down=true, Left=true, Up=true}, 75},
    {{A=true, Left=true, Up=true}, 96},
    {{A=true, B=true, Down=true, Up=true}, 82},
    {{B=true, Left=true, Right=true, Up=true}, 15},
    {{A=true, B=true, Down=true, Left=true, Right=true}, 75},
    {{Down=true, Left=true, Up=true}, 99},
    {{B=true, Down=true, Left=true, Right=true, Up=true}, 64},
    {{B=true, Down=true}, 94},
    {{B=true, Left=true}, 56},
    {{A=true, Left=true, Right=true, Up=true}, 30},
    {{Down=true, Left=true, Up=true}, 48},
    {{A=true, B=true, Left=true, Up=true}, 93},
    {{B=true, Right=true}, 88},
    {{}, 80},
}

local actionIndex = 1
local frameCounter = 0

while true do
    if actionIndex <= #best then
        local currentAction = best[actionIndex]
        local inputs = currentAction[1]
        local duration = currentAction[2]

        joypad.set(inputs, 1)
        frameCounter = frameCounter + 1

        if frameCounter >= duration then
            actionIndex = actionIndex + 1
            frameCounter = 0
        end
    else
        joypad.set({}, 1)
        break
    end

    emu.frameadvance()
end
