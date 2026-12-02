local BM = Balatromon

BM.inherited_defs = BM.inherited_defs or {}

function BM.register_inherited(slug, text)
    local def = BM.inherit_handlers[slug]
    def.text = text
    BM.inherited_defs[slug] = def
end

local function inherit_profile()
    return G.PROFILES and G.SETTINGS and G.PROFILES[G.SETTINGS.profile]
end

function BM.discover_inherited(slug)
    local profile = inherit_profile()
    if not profile or not slug then return end
    profile.balatromon_inherited_discovered = profile.balatromon_inherited_discovered or {}
    if profile.balatromon_inherited_discovered[slug] then return end
    profile.balatromon_inherited_discovered[slug] = true
    G:save_progress()
end

function BM.is_inherited_discovered(slug)
    local profile = inherit_profile()
    return profile and (profile.all_unlocked or (profile.balatromon_inherited_discovered or {})[slug])
end

function BM.install_inherited_localization()
    local other = G.localization.descriptions.Other
    SMODS.process_loc_text(other, BM.PREFIX .. '_inherit_none', {name = 'Inherited Effect', text = {'{C:inactive}None{}'}})
    SMODS.process_loc_text(other, BM.PREFIX .. '_inherit_locked', {name = 'Inherited Effect', text = {'{C:inactive}Digivolve to discover{}'}})
    for slug, def in pairs(BM.inherited_defs) do
        SMODS.process_loc_text(other, BM.PREFIX .. '_inherit_' .. slug, {name = 'Inherited Effect', text = def.text})
    end
end

local function add_inherited_tooltip(info_queue, slug)
    local key = 'none'
    if BM.inherited_defs[slug] then key = BM.is_inherited_discovered(slug) and slug or 'locked' end
    info_queue[#info_queue + 1] = {set = 'Other', key = BM.PREFIX .. '_inherit_' .. key}
end

function BM.get_inherited(card)
    local extra = card and card.ability and card.ability.extra or {}
    local result = {}
    local seen = {}
    for _, slug in ipairs(extra.evolution_history or {}) do
        if BM.inherited_defs[slug] and not seen[slug] then
            result[#result + 1] = slug
            seen[slug] = true
        end
    end
    return result
end

function BM.inherited_shop_cost(card)
    if not G.shop_jokers or card.area ~= G.shop_jokers then return end
    local discount = 0
    for _, joker in ipairs(BM.active_digimon()) do
        for _, slug in ipairs(BM.get_inherited(joker)) do
            local def = BM.inherited_defs[slug]
            if def.shop_cost then
                discount = discount + (def.shop_cost(card, joker) or 0)
            end
        end
    end
    if discount == 0 then return end
    card.cost = math.max(0, card.cost - discount)
    card.sell_cost = math.max(1, math.floor(card.cost / 2)) + (card.ability.extra_value or 0)
    card.sell_cost_label = card.facing == 'back' and '?' or card.sell_cost
end

local function state(card, slug)
    local extra = card.ability.extra
    extra.bm_inherited_state = extra.bm_inherited_state or {}
    extra.bm_inherited_state[slug] = extra.bm_inherited_state[slug] or {}
    return extra.bm_inherited_state[slug]
end


function BM.thrash(card, slug)
    local e = card.ability.extra
    local history = e.evolution_history or {}
    local removed = false
    for i = #history, 1, -1 do
        if history[i] == slug then table.remove(history, i); removed = true end
    end
    if not removed then return false end
    local def = BM.inherited_defs[slug]
    if card._bm_inherited_active and card._bm_inherited_active[slug] then
        if def and def.on_remove then def.on_remove(card, state(card, slug)) end
        card._bm_inherited_active[slug] = nil
    end
    if e.bm_inherited_state then e.bm_inherited_state[slug] = nil end
    if def and def.shop_cost then BM.refresh_planet_shop_costs() end
    return true
end

function BM.inherit_gain(card, amount)
    local times = 1
    for _, slug in ipairs(BM.get_inherited(card)) do
        local def = BM.inherited_defs[slug]
        if def.upgrade then times = times + def.upgrade(card) end
    end
    return amount * times
end

function BM.inherited_care_save(card)
    for _, slug in ipairs(BM.get_inherited(card)) do
        local def = BM.inherited_defs[slug]
        if def.care_save and def.care_save(card) then return true end
    end
    return false
end

function BM.install_inherited_effects()
    if BM._inherited_installed then return end
    BM._inherited_installed = true

    local run_effect = BM.run_effect
    function BM.run_effect(slug, card, context)
        if (context and context.check_enhancement) or (BM.is_tired and BM.is_tired(card)) or (card and card.debuff) or (card and card.ability and card.ability.extra and card.ability.extra.permanently_disabled) then
            return run_effect(slug, card, context)
        end
        local results = {}
        local inherited = BM.get_inherited(card)
        for _, ancestor in ipairs(inherited) do
            local def = BM.inherited_defs[ancestor]
            if def.calculate and def.order ~= 'after' then
                local ret = def.calculate(card, context, state(card, ancestor))
                if ret then results[#results + 1] = ret end
            end
        end

        local main = run_effect(slug, card, context)
        if main then results[#results + 1] = main end

        for _, ancestor in ipairs(inherited) do
            local def = BM.inherited_defs[ancestor]
            if def.calculate and def.order == 'after' then
                local ret = def.calculate(card, context, state(card, ancestor))
                if ret then results[#results + 1] = ret end
            end
        end

        if #results == 0 then return end
        if #results == 1 then return results[1] end
        return SMODS.merge_effects(results)
    end



    local on_add = BM.on_add
    function BM.on_add(card, slug)
        if card._bm_suppress_on_add then return end
        local result = on_add(card, slug)
        card._bm_inherited_active = card._bm_inherited_active or {}
        for _, ancestor in ipairs(BM.get_inherited(card)) do
            local def = BM.inherited_defs[ancestor]
            if def.on_add and not card._bm_inherited_active[ancestor] then
                def.on_add(card, state(card, ancestor))
                card._bm_inherited_active[ancestor] = true
            end
        end
        G.E_MANAGER:add_event(Event({
            func = function()
                BM.refresh_planet_shop_costs()
                return true
            end
        }))
        return result
    end

    local on_remove = BM.on_remove
    function BM.on_remove(card, slug)
        for ancestor in pairs(card._bm_inherited_active or {}) do
            local def = BM.inherited_defs[ancestor]
            if def and def.on_remove then def.on_remove(card, state(card, ancestor)) end
        end
        card._bm_inherited_active = nil
        G.E_MANAGER:add_event(Event({
            func = function()
                BM.refresh_planet_shop_costs()
                return true
            end
        }))
        return on_remove(card, slug)
    end

    BM.install_inherited_suits()
    BM.install_inherited_localization()
    BM.install_inherited_tooltips()
end

local function description(card, key, vars)
    local inherited = BM.get_inherited(card)
    if #inherited == 0 then return end

    local entry = G.localization.descriptions.Joker[key]
    if not entry or not entry.text then return end

    local text = {}
    local care
    if type(entry.text[1]) == 'table' then
        care = entry.text[#entry.text]
        for i = 1, #entry.text - 1 do text[#text + 1] = entry.text[i] end
    else
        text[1] = entry.text
    end

    local values = {}
    for i, value in ipairs(vars or {}) do values[i] = value end
    for k, value in pairs(vars or {}) do
        if type(k) ~= 'number' then values[k] = value end
    end

    for i = #inherited, 1, -1 do
        local slug = inherited[i]
        local def = BM.inherited_defs[slug]
        local extra_vars = def.loc_vars and def.loc_vars(card, state(card, slug)) or {}
        local offset = #values
        for _, value in ipairs(extra_vars) do values[#values + 1] = value end
        local name = BM.joker_defs[slug] and BM.joker_defs[slug].name or slug
        local lines = {'{C:attention}Inherited from ' .. name .. '{}'}
        for _, line in ipairs(def.text or {}) do
            line = line:gsub('#(%d+)#', function(n) return '#' .. offset + tonumber(n) .. '#' end)
            lines[#lines + 1] = line
        end
        text[#text + 1] = lines
    end

    if care then text[#text + 1] = care end
    local parsed = {}
    for i, box in ipairs(text) do
        parsed[i] = {}
        for j, line in ipairs(box) do parsed[i][j] = loc_parse_string(line) end
    end
    return {name = entry.name, name_parsed = entry.name_parsed, text = text, text_parsed = parsed}, values
end

function BM.install_inherited_tooltips()
    for _, center in pairs(SMODS.Centers or {}) do
        if center.balatromon and center.balatromon_stage ~= 'Digitama' then
        local old_loc_vars = center.loc_vars
        center.loc_vars = function(self, info_queue, card)
            local result = old_loc_vars and old_loc_vars(self, info_queue, card) or {}
            if card and card.config and card.config.center.key == self.key then
                if info_queue then add_inherited_tooltip(info_queue, BM.get_card_slug(card)) end
                local key = result.key or self.key
                local loc, values = description(card, key, result.vars)
                if loc then
                    local inherit_key = key .. '_bm_inherited'
                    G.localization.descriptions.Joker[inherit_key] = loc
                    result.key = inherit_key
                    result.vars = values
                end
            end
            return result
        end
        end
    end
end
