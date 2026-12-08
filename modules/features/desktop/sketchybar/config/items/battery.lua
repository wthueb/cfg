local sbar = require("sketchybar")
local icons = require("icons")
local colors = require("colors")

local battery = sbar.add("item", "battery", {
    position = "right",
    update_freq = 30,
    icon = {
        padding_right = 3,
        y_offset = -1,
    },
    popup = { align = "right" },
})

local battery_popup = sbar.add("item", "battery.info", {
    position = "popup.battery",
})

local pmset = "/usr/bin/pmset -g batt"
local ioreg = "/usr/sbin/ioreg -r -d 1 -c AppleSmartBattery -w0"
local battery_icons = { icons.battery_0, icons.battery_25, icons.battery_50, icons.battery_75, icons.battery_100 }
local hovering = false
local update_id = 0

local function battery_reading(output, key)
    return math.tointeger(output:match('\n[ |]*"' .. key .. '" = (%-?%d+)'))
end

local function charging_watts(output)
    local voltage = battery_reading(output, "Voltage")
    local amperage = battery_reading(output, "Amperage")
    if not amperage or amperage <= 0 then
        amperage = battery_reading(output, "InstantAmperage")
    end

    if voltage and voltage > 0 and amperage and amperage > 0 then
        return voltage / 1e6 * amperage
    end
end

local function charging_eta(output, hours, minutes)
    local estimate = hours and (tonumber(hours) * 60 + tonumber(minutes))
    if not estimate then
        estimate = battery_reading(output, "AvgTimeToFull")
        if not estimate or estimate <= 0 or estimate >= 0xffff then
            return
        end
    end

    if estimate == 0 then
        return "<1 min"
    elseif estimate < 60 then
        return string.format("%d min", estimate)
    end
    return string.format("%d h %d min", estimate // 60, estimate % 60)
end

local function popup_label(output, status, on_ac)
    local hours, minutes = output:match("(%d+):(%d+) remaining")
    if status == "charging" then
        local watts = charging_watts(output)
        local rate = watts and string.format("Charging at %.1f W", watts) or "Charging"
        local eta = charging_eta(output, hours, minutes)
        return eta and (rate .. " · " .. eta .. " to full") or rate
    elseif status == "charged" then
        return "Fully charged"
    elseif on_ac then
        return "Not charging"
    end
    return hours and string.format("%s:%s:00 remaining", hours, minutes) or "No time estimate"
end

local function update_battery()
    update_id = update_id + 1
    local request_id = update_id
    local command = hovering and (pmset .. "; " .. ioreg) or pmset

    sbar.exec(command, function(output)
        if request_id ~= update_id then
            return
        end

        local percentage, status = output:match("(%d+)%%;%s*([^;\n]-)%s*;")
        percentage = tonumber(percentage)
        if not percentage then
            return
        end

        local on_ac = output:find("AC Power", 1, true) ~= nil
        if hovering then
            battery_popup:set({ label = { string = popup_label(output, status, on_ac) } })
        end

        local level = math.min(percentage // 20 + 1, #battery_icons)
        battery:set({
            icon = {
                string = on_ac and icons.battery_charging or battery_icons[level],
                color = percentage <= 20 and colors.danger or percentage <= 30 and colors.warn or colors.icon,
            },
            label = { string = percentage .. "%" },
            popup = hovering and { drawing = true } or nil,
        })
    end)
end

battery:subscribe({ "routine", "power_source_change", "system_woke" }, update_battery)

battery:subscribe("mouse.entered", function()
    hovering = true
    update_battery()
end)

battery:subscribe("mouse.exited", function()
    hovering = false
    battery:set({ popup = { drawing = false } })
end)
