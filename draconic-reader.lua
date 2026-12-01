local help = [[
USAGE: draconic-reader

Draconic Reader by Vo1dS4hd0w

Reads FE from a connected Draconic Evolution Pylon and sends it on channel 1337.
]]

local function findPeripheralByType(peripherals, type)
    for _, peripheralAddress in ipairs(peripherals) do
        if peripheral.hasType(peripheralAddress, type) then
            return peripheralAddress
        end
    end
    return nil
end

local channel = 1337

local function sendRF(modem, rf)
    modem.transmit(channel, channel, tostring(rf))
end

local function main()
    if arg[1] == "--help" or arg[1] == "-h" or arg[1] == "help" then
        print(help)
        return
    end

    local peripherals = peripheral.getNames()
    local pylonAddress = findPeripheralByType(peripherals, "draconic_rf_storage")
    local modemAddress = findPeripheralByType(peripherals, "modem")

    if pylonAddress == nil then
        print("No Draconic Evolution Pylon found.")
        return
    end

    if modemAddress == nil then
        print("No modem found.")
        return
    end

    local pylon = peripheral.wrap(pylonAddress)
    local modem = peripheral.wrap(modemAddress)

    while true do
        local rf = pylon.getEnergyStored()
        sendRF(modem, rf)
        sleep(1)
    end
end

main()
