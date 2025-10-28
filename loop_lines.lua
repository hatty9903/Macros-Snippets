--[[
    Aegisub Automation 4 Lua Script
    Duplicates selected lines and loop them.
]]

script_name = "Loop lines"
script_description = "Duplicates selected lines and loop them"
script_author = "hat"
script_version = "1.0"

local haveDepCtrl,DependencyControl,depRec=pcall(require,"l0.DependencyControl")

function shift_signs(subs, sel)
    local ADD = aegisub.dialog.display

    if #sel == 0 then
        ADD({{class="label", label="No lines selected!"}}, {"OK"})
        return
    end

    local GUI = {
        {x=0, y=0, width=3, class="label", label="Enter how many duplicates to create for each line:"},
        {x=0, y=1, width=3, class="intedit", name="count", value=0},

        {x=0, y=2, width=3, class="label", label="Optional extra delay (in frames):"},
        {x=0, y=3, width=3, class="intedit", name="delay", value=0},
    }

    local pressed, res = ADD(GUI, {"OK", "Cancel"}, {ok="OK", close="Cancel"})
    if pressed ~= "OK" then return end

    local count = tonumber(res.count)
    local delay_frames = tonumber(res.delay) or 0
    if not count or count <= 0 then
        ADD({{class="label", label="Please enter a valid positive number for duplicates."}}, {"OK"})
        return
    end
    if delay_frames < 0 then delay_frames = 0 end

    -- Calculate total duration in frames across selected lines
    local total_duration_frames = 0
    for _, i in ipairs(sel) do
        local line = subs[i]
        local start_frame = aegisub.frame_from_ms(line.start_time)
        local end_frame   = aegisub.frame_from_ms(line.end_time)
        total_duration_frames = total_duration_frames + (end_frame - start_frame)
    end

    local spacing_frames = total_duration_frames + delay_frames

    local added = 0
    local total_new = 0
    local new_selection = {}

    for _, i in ipairs(sel) do
        local line = subs[i + added]
        local start_frame = aegisub.frame_from_ms(line.start_time)
        local end_frame   = aegisub.frame_from_ms(line.end_time)
        local duration_frames = end_frame - start_frame

        -- Always include original line in new selection
        table.insert(new_selection, i + added)

        for n = 1, count do
            local new_start = start_frame + (spacing_frames * n)
            local new_end   = new_start + duration_frames

            local newline = {}
            for k, v in pairs(line) do newline[k] = v end
            newline.start_time = aegisub.ms_from_frame(new_start)
            newline.end_time   = aegisub.ms_from_frame(new_end)

            subs.insert(i + added + 1, newline)
            added = added + 1
            total_new = total_new + 1

            -- Include each inserted line in selection
            table.insert(new_selection, i + added)
        end
    end

    aegisub.set_undo_point(script_name)
    return new_selection
end

aegisub.register_macro(script_name, script_description, shift_signs)
