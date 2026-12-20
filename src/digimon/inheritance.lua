local BM = Balatromon

BM.inherited_defs = BM.inherited_defs or {}
local empty = {}
local inherited_cache = setmetatable({}, {__mode = 'k'})
local description_cache = setmetatable({}, {__mode = 'k'})

function BM.register_inherited(slug, text)
    local def = BM.inherit_handlers[slug]
    def.text = text
    BM.inherited_defs[slug] = def
    inherited_cache = setmetatable({}, {__mode = 'k'})
    description_cache = setmetatable({}, {__mode = 'k'})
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
        SMODS.process_loc_text(other, BM.PREFIX .. '_inherit_' .. slug, {name = 'Inherited Effect', text = def.preview_text or def.text})
    end
end

local function add_inherited_tooltip(info_queue, slug, card)
    local key = 'none'
    local def = BM.inherited_defs[slug]
    local history = card.ability.extra.evolution_history or empty
    if def and (not def.available or def.available(history, #history + 1)) then key = BM.is_inherited_discovered(slug) and slug or 'locked' end
    info_queue[#info_queue + 1] = {set = 'Other', key = BM.PREFIX .. '_inherit_' .. key}
end

local function same_list(a, b)
    if #a ~= #b then return false end
    for i = 1, #a do if a[i] ~= b[i] then return false end end
    return true
end

function BM.get_inherited(card)
    local extra = card and card.ability and card.ability.extra
    if type(extra) ~= 'table' then return empty end
    local history, granted = extra.evolution_history or empty, extra.bm_granted_inherited or empty
    if #history == 0 and #granted == 0 then return empty end
    local cached = inherited_cache[extra]
    if cached and same_list(cached.history, history) and same_list(cached.granted, granted) then return cached.result end
    local result, seen, snapshot, grants = {}, {}, {}, {}
    for i, slug in ipairs(history) do
        snapshot[i] = slug
        local def = BM.inherited_defs[slug]
        if def and not seen[slug] and (not def.available or def.available(history, i)) and (not def.earned or def.earned(card, history, i)) then
            result[#result + 1] = slug
            seen[slug] = true
        end
    end
    for i, slug in ipairs(granted) do
        grants[i] = slug
        if BM.inherited_defs[slug] and not seen[slug] then
            result[#result + 1] = slug
            seen[slug] = true
        end
    end
    inherited_cache[extra] = {history = snapshot, granted = grants, result = result}
    return result
end

function BM.inherited_shop_cost(card)
    if not card.area or (card.area ~= G.shop_jokers and card.area ~= G.shop_booster) then return end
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
    local def = BM.inherited_defs[slug]
    local progress = def and def.base and BM.capture_digimon_progress(card, BM.get_card_slug(card))
    local removed = false
    for i = #history, 1, -1 do
        if history[i] == slug then table.remove(history, i); removed = true end
    end
    local granted = e.bm_granted_inherited or {}
    for i = #granted, 1, -1 do
        if granted[i] == slug then table.remove(granted, i); removed = true end
    end
    if not removed then return false end
    if slug == 'poromon' and e._bm_inherited_poromon_applied then
        SMODS.change_discard_limit(-1)
        e._bm_inherited_poromon_applied = nil
    end
    if slug == 'poromon' and e._bm_passive_slug == 'poromon' and BM.get_card_slug(card) ~= 'poromon' then BM.remove_passive_deck_effect(card, BM.get_card_slug(card)) end
    if card._bm_inherited_active and card._bm_inherited_active[slug] then
        if def and def.on_remove then def.on_remove(card, state(card, slug)) end
        card._bm_inherited_active[slug] = nil
    end
    if e.bm_inherited_state then e.bm_inherited_state[slug] = nil end
    if progress then BM.restore_digimon_progress(card, BM.get_card_slug(card), progress, BM.has_x_antibody(card) and not BM.is_natural_x(card)) end
    if def and def.shop_cost then BM.refresh_planet_shop_costs() end
    BM.invalidate_optimiser('jokers')
    return true
end

function BM.can_grant_inherited(card, slug, donor)
    local def = BM.inherited_defs[slug]
    if not def or def.armor_only or not BM.is_digimon(card) or BM.get_stage(card) == 'Digitama' or BM.get_card_slug(card) == slug then return false end
    for _, ancestor in ipairs(BM.get_inherited(card)) do if ancestor == slug then return false end end
    if def.available then
        if not donor then return false end
        local history = donor.ability.extra.evolution_history or empty
        if not def.available(history, #history + 1) then return false end
    end
    return true
end

function BM.grant_inherited(card, slug, donor)
    if not BM.can_grant_inherited(card, slug, donor) then return false end
    local e = card.ability.extra
    local def = BM.inherited_defs[slug]
    local center = G.P_CENTERS[BM.center_key(slug)]
    local progress = def.base and BM.capture_digimon_progress(card, BM.get_card_slug(card))
    local old = donor and donor.ability.extra or center.config.extra
    e.bm_granted_inherited = e.bm_granted_inherited or {}
    e.bm_granted_inherited[#e.bm_granted_inherited + 1] = slug
    e.bm_inherited_state = e.bm_inherited_state or {}
    e.bm_inherited_state[slug] = {granted = true}
    local s = e.bm_inherited_state[slug]
    if slug == 'antylamon' then
        s.alignment = BM.antylamon_route(old.evolution_history)
        s.xmult = old[s.alignment .. '_xmult'] or 1
    elseif slug == 'taomon' then
        local inherited = old.bm_inherited_state or {}
        local ranks = BM.deck_ranks()
        s.rank = inherited.renamon and inherited.renamon.rank or BM.random_element(#ranks > 0 and ranks or BM.RANKS, 'grant_taomon')
    elseif def.on_evolve then
        def.on_evolve(card, s, old)
    end
    if slug == 'renamon' and not s.rank then
        local ranks = BM.deck_ranks()
        s.rank = BM.random_element(#ranks > 0 and ranks or BM.RANKS, 'grant_renamon')
    elseif slug == 'magnaangemon' or slug == 'angewomon' then
        s.xmult = old.xmult or 1
    end
    if not BM.is_tired(card) and not e.permanently_disabled then
        if slug == 'poromon' then BM.apply_passive_deck_effect(card, BM.get_card_slug(card)) end
        if def.on_add then
            card._bm_inherited_active = card._bm_inherited_active or {}
            def.on_add(card, s)
            card._bm_inherited_active[slug] = true
        end
    elseif slug == 'poromon' and BM.is_tired(card) then
        e._tired_passive_suspended = true
    end
    if progress then BM.restore_digimon_progress(card, BM.get_card_slug(card), progress, BM.has_x_antibody(card) and not BM.is_natural_x(card)) end
    if def.shop_cost then BM.refresh_planet_shop_costs() end
    BM.discover_inherited(slug)
    BM.invalidate_optimiser('jokers')
    return true
end

function BM.finish_inherited_evolution(card, old_slug, old_extra, new_slug, dedigivolution)
    if dedigivolution then
        local def = BM.inherited_defs[new_slug]
        local saved = card.ability.extra.bm_inherited_state
        if def and def.on_return and saved and saved[new_slug] and not saved[new_slug].granted then def.on_return(card, saved[new_slug]) end
    else
        local def = BM.inherited_defs[old_slug]
        if def and def.on_evolve and not state(card, old_slug).granted then def.on_evolve(card, state(card, old_slug), old_extra) end
    end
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

local function inherited_probability(run_effect, slug, card, context, inherited)
    local ctx = {}
    for k, v in pairs(context) do ctx[k] = v end
    local result
    local function apply(ret)
        if not ret then return end
        if ret.numerator ~= nil or ret.denominator ~= nil then
            result = result or {}
            if ret.numerator ~= nil then ctx.numerator = ret.numerator; result.numerator = ret.numerator end
            if ret.denominator ~= nil then ctx.denominator = ret.denominator; result.denominator = ret.denominator end
        end
    end
    for _, ancestor in ipairs(inherited) do
        local def = BM.inherited_defs[ancestor]
        if def.calculate and def.order ~= 'after' then apply(def.calculate(card, ctx, state(card, ancestor))) end
    end
    apply(run_effect(slug, card, ctx))
    for _, ancestor in ipairs(inherited) do
        local def = BM.inherited_defs[ancestor]
        if def.calculate and def.order == 'after' then apply(def.calculate(card, ctx, state(card, ancestor))) end
    end
    return result
end

function BM.install_inherited_effects()
    if BM._inherited_installed then return end
    BM._inherited_installed = true

    local run_effect = BM.run_effect
    function BM.run_effect(slug, card, context)
        if (context and context.check_enhancement) or (BM.is_tired and BM.is_tired(card)) or (card and card.debuff) or (card and card.ability and card.ability.extra and card.ability.extra.permanently_disabled) then
            return run_effect(slug, card, context)
        end
        local inherited = BM.get_inherited(card)
        if #inherited == 0 then return run_effect(slug, card, context) end
        if context.mod_probability then
            for _, ancestor in ipairs(inherited) do
                if ancestor == 'patamon' or ancestor == 'pegasusmon' or ancestor == 'nefertimon' then return inherited_probability(run_effect, slug, card, context, inherited) end
            end
        end
        local results = {}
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
        local result = #results == 1 and results[1] or SMODS.merge_effects(results)
        if context.repetition then
            local multiplier = 1
            for _, ancestor in ipairs(inherited) do multiplier = multiplier * (BM.inherited_defs[ancestor].retrigger_multiplier or 1) end
            if multiplier ~= 1 then
                local effect = result
                while type(effect) == 'table' do
                    if effect.repetitions then effect.repetitions = effect.repetitions * multiplier end
                    effect = effect.extra
                end
            end
        end
        return result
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
    BM.install_inherited_glass()
    BM.install_inherited_localization()
    BM.install_inherited_tooltips()
end

local function description(card, key, vars)
    local inherited = BM.get_inherited(card)
    if #inherited == 0 then return end

    local entry = G.localization.descriptions.Joker[key]
    if not entry or not entry.text then return end

    local values = {}
    for i, value in ipairs(vars or empty) do values[i] = value end
    for k, value in pairs(vars or empty) do
        if type(k) ~= 'number' then values[k] = value end
    end
    local offsets = {}
    local cached = description_cache[card]
    local same = cached and cached.entry == entry and cached.text == entry.text and cached.inherited == inherited and cached.name_parsed == entry.name_parsed
    for i = #inherited, 1, -1 do
        local slug = inherited[i]
        local def = BM.inherited_defs[slug]
        offsets[i] = #values
        if same and offsets[i] ~= cached.offsets[i] then same = false end
        if def.loc_vars then
            for _, value in ipairs(def.loc_vars(card, state(card, slug)) or empty) do values[#values + 1] = value end
        end
    end
    if same then return cached.loc, values end

    local text = {}
    local care
    if type(entry.text[1]) == 'table' then
        care = entry.text[#entry.text]
        for i = 1, #entry.text - 1 do text[#text + 1] = entry.text[i] end
    else
        text[1] = entry.text
    end

    for i = #inherited, 1, -1 do
        local slug = inherited[i]
        local def = BM.inherited_defs[slug]
        local offset = offsets[i]
        local source = def.source or slug
        local name = BM.joker_defs[source] and BM.joker_defs[source].name or source
        local lines = {'{C:attention}Inherited from ' .. name .. '{}'}
        for _, line in ipairs(def.text or empty) do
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
    local loc = {name = entry.name, name_parsed = entry.name_parsed, text = text, text_parsed = parsed}
    description_cache[card] = {entry = entry, text = entry.text, inherited = inherited, name_parsed = entry.name_parsed, offsets = offsets, loc = loc}
    return loc, values
end

function BM.install_inherited_tooltips()
    for _, center in pairs(SMODS.Centers or {}) do
        if center.balatromon and center.balatromon_stage ~= 'Digitama' then
        local old_payout = center.calc_dollar_bonus
        center.calc_dollar_bonus = function(self, card)
            local dollars = old_payout and old_payout(self, card) or 0
            if not card.debuff and not card.ability.extra.permanently_disabled and not BM.is_tired(card) then
                for _, slug in ipairs(BM.get_inherited(card)) do
                    local def = BM.inherited_defs[slug]
                    if def.payout then dollars = dollars + (def.payout(card, state(card, slug)) or 0) end
                end
            end
            if dollars ~= 0 then return dollars end
        end
        local old_loc_vars = center.loc_vars
        center.loc_vars = function(self, info_queue, card)
            local result = old_loc_vars and old_loc_vars(self, info_queue, card) or {}
            if card and card.config and card.config.center.key == self.key then
                if info_queue then add_inherited_tooltip(info_queue, BM.get_card_slug(card), card) end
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
