-- CONSTANTS
local MAX_TEMPERATURE = 7800
local MIN_ENERGY_SATURATION = 400000000
local INCREMENT = 1000000

local USE_PANIC_MODE = false
local PANIC_MODE_THRESHOLD = 7980

-- cool or heat
local MODE = "heat"

local function findPeripheralByType(peripherals, type)
    for _, peripheralAddress in ipairs(peripherals) do
        if peripheral.hasType(peripheralAddress, type) then
            return peripheralAddress
        end
    end
    return nil
end

local function should_enable_panic_mode(reactor)
    local reactorInfo = reactor.getReactorInfo();

    return reactorInfo.temperature > PANIC_MODE_THRESHOLD
end

local function shouldChangeEnergyOutput(reactor)
    local reactorInfo = reactor.getReactorInfo();

    return (MODE == "cool" and reactorInfo.temperature > MAX_TEMPERATURE) or (MODE == "heat" and reactorInfo.temperature < MAX_TEMPERATURE) and reactorInfo.energySaturation > MIN_ENERGY_SATURATION
end

local function change_flow(flow_gate, delta)
    local current = flow_gate.getSignalLowFlow()
    flow_gate.setSignalLowFlow(current + delta)
    print("Flow changed: " .. current .. " -> " .. flow_gate.getSignalLowFlow())
end

local function panic_mode(flow_gate, chat_box)
    change_flow(flow_gate, -INCREMENT)
    while true do
        chat_box.sendMessage("§cPANIC: REACTOR TEMPERATURE HIGH - ACT IMMEDIATELY")
        os.sleep(1)
    end
end

local function main()
    local peripherals = peripheral.getNames()

    local reactor_address = findPeripheralByType(peripherals, "draconic_reactor")
    if not reactor_address then
        print("No draconic reactor found")
        return
    end
    local flow_gate_address = findPeripheralByType(peripherals, "flow_gate")
    if not flow_gate_address then
        print("No flow gate found")
        return
    end
    local chat_box_address = findPeripheralByType(peripherals, "chat_box")
    if not chat_box_address then
        print("No chat box found")
        return
    end

    local reactor = peripheral.wrap(reactor_address)
    local flow_gate = peripheral.wrap(flow_gate_address)
    local chat_box = peripheral.wrap(chat_box_address)

    while true do
        if USE_PANIC_MODE and should_enable_panic_mode(reactor) then
            print("PANIC MODE ENABLED")
            panic_mode(flow_gate, chat_box)
        end

        if shouldChangeEnergyOutput(reactor) then
            print("Increasing energy output..")
            local increment = INCREMENT
            if MODE == "cool" then
                increment = -increment
            end
            change_flow(flow_gate, increment)
        end

        os.sleep(1)
    end
end

main()
