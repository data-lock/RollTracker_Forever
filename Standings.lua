local _, RTC = ...

-- Lower tiers take priority. Rows are separate from the recorded rolls so sorting
-- for display never changes the history used by clear and undo.
local function classify(roll, db)
    if roll.Roll == 0 then return 4, "Passed" end
    if db.AnnounceIgnoreDouble ~= false and roll.Count > 1 then return 3, "Duplicate" end
    local normal = roll.Low == 1 and roll.High == 100
    if db.NeedAndGreed then
        if normal then return 1, "Need" end
        if roll.Low == 1 and roll.High == 50 then return 2, "Greed" end
    elseif normal or db.AnnounceRejectOutBounds == false then
        return 1, ""
    end
    return 3, "Invalid range"
end

function RTC.Standings(rolls, db, party)
    local rows, responses, winners = {}, {}, {}
    local counts = {rolled=0, passed=0, waiting=0}
    for index, roll in ipairs(rolls) do
        local tier, label = classify(roll, db)
        rows[index] = {roll=roll, name=roll.Name, tier=tier, label=label, index=index}
        if not responses[roll.Name] or tier < responses[roll.Name] then
            responses[roll.Name] = tier
        end
    end
    table.sort(rows, function(a, b)
        if a.tier ~= b.tier then return a.tier < b.tier end
        if a.roll.Roll ~= b.roll.Roll then return a.roll.Roll > b.roll.Roll end
        return a.index < b.index
    end)
    for _, row in ipairs(rows) do
        if row.tier > 2 or row.tier ~= rows[1].tier or row.roll.Roll ~= rows[1].roll.Roll then break end
        row.leading = true
        winners[#winners+1] = row.name
    end
    for _, tier in pairs(responses) do
        if tier == 4 then counts.passed = counts.passed + 1
        else counts.rolled = counts.rolled + 1 end
    end
    for _, player in ipairs(party or {}) do
        if not responses[player.name] then
            counts.waiting = counts.waiting + 1
            rows[#rows+1] = {name=player.name, tier=5, label="Waiting"}
        end
    end
    return rows, winners, counts
end
