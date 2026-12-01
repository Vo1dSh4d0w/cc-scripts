local help = [[
USAGE: draconic-display

Draconic Display by Vo1dS4hd0w

Displays RF sent from draconic-reader.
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

local function receiveRF()
    local event, side, msgChannel, replyChannel, message, distance
    repeat
        event, side, msgChannel, replyChannel, message, distance = os.pullEvent("modem_message")
    until msgChannel == channel

    return message
end

local function main()
    if arg[1] == "--help" or arg[1] == "-h" or arg[1] == "help" then
        print(help)
        return
    end

    local peripherals = peripheral.getNames()
    local monitorAddress = findPeripheralByType(peripherals, "monitor")
    local modemAddress = findPeripheralByType(peripherals, "modem")

    if monitorAddress == nil then
        print("No monitor found.")
        return
    end

    if modemAddress == nil then
        print("No modem found.")
        return
    end

    local monitor = peripheral.wrap(monitorAddress)
    local modem = peripheral.wrap(modemAddress)

    modem.open(channel)

    monitor.setTextScale(2.5)

    while true do
        local rf = receiveRF()
        if rf ~= nil then
            monitor.clear()
            monitor.setCursorPos(1, 1)
            monitor.write(rf)
        end
        sleep(1)
    end
end

main()
