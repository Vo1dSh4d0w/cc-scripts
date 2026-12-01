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

local SI_UNITS = { "FE", "kFE", "MFE", "GFE", "TFE", "PFE", "EFE", "ZFE", "YFE", "RFE", "QFE" }

local function format_si(number)
    local unit = 1
    while number >= 1024 do
        number = number / 1024
        unit = unit + 1
    end
    return number, SI_UNITS[unit]
end

local function format_int(number, decimals)
    local i, j, minus, int, fraction = tostring(number):find('([-]?)(%d+)([.]?%d*)')

    -- reverse the int-string and append a comma to all blocks of 3 digits
    int = int:reverse():gsub("(%d%d%d)", "%1,")

    -- reverse the int-string back remove an optional comma and put the
    -- optional minus and fractional part back
    return minus .. int:reverse():gsub("^,", "") .. fraction:sub(1, decimals)
end

local function writeWithColor(monitor, color, text)
    monitor.setTextColor(color)
    monitor.write(text)
    monitor.setTextColor(colors.white)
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
        local rf = tonumber(tostring(receiveRF()))
        if rf ~= nil then
            monitor.clear()
            monitor.setCursorPos(1, 1)
            local number, unit = format_si(rf)
            writeWithColor(monitor, colors.purple, format_int(number, 3) .. " ")
            writeWithColor(monitor, colors.green, unit)
        end
        sleep(1)
    end
end

main()
