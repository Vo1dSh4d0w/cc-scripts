-- CONSTANTS
local MAX_TEMPERATURE = 7800
local MIN_ENERGY_SATURATION = 400000000
local INCREMENT = 1000000

local PANIC_MODE_THRESHOLD = 7980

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

local function shouldIncreaseEnergyOutput(reactor)
    local reactorInfo = reactor.getReactorInfo();

    return reactorInfo.temperature < MAX_TEMPERATURE and reactorInfo.energySaturation > MIN_ENERGY_SATURATION
end

local function change_flow(flow_gate, delta)
    local current = flow_gate.getSignalLowFlow()
    flow_gate.setSignalLowFlow(current + delta)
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

    local reactor = findPeripheralByType(peripherals, "draconic_reactor")
    local flow_gate = findPeripheralByType(peripherals, "flow_gate")
    local chat_box = findPeripheralByType(peripherals, "chat_box")

    while true do
        if should_enable_panic_mode(reactor) then
            panic_mode(flow_gate, chat_box)
        end

        if shouldIncreaseEnergyOutput(reactor) then
            change_flow(flow_gate, INCREMENT)
        end

        os.sleep(1)
    end
end

main()
