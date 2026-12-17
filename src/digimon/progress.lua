local BM = Balatromon

local scale = {chips = 1, mult = 10, xmult = 250, xchips = 250, emult = 5000, echips = 5000}

local normal = {
    gabumon = {{'chips', 'chips'}}, garurumon = {{'chips', 'chips'}},
    leomon = {{'chips', 'chips'}}, weregarurumon = {{'chips', 'chips'}},
    loaderleomon = {{'chips', 'chips'}}, elecmon = {{'stored_chips', 'chips'}},
    grapleomon = {{'stored_chips', 'chips'}},
    gabumon_naked = {{'xchips', 'xchips'}}, metalgarurumon = {{'xchips', 'xchips'}},
    heavyleomon = {{'xchips', 'xchips'}},
    skullgreymon = {{'xmult', 'xmult'}}, wargreymon = {{'xmult', 'xmult'}},
    machinedramon = {{'xmult', 'xmult'}}, blackwargreymon = {{'xmult', 'xmult'}},
    magnaangemon = {{'xmult', 'xmult'}}, seraphimon = {{'xmult', 'xmult'}},
    angewomon = {{'xmult', 'xmult'}}, magnadramon = {{'xmult', 'xmult'}},
    piedmon = {{'xmult', 'xmult'}}, hiandromon = {{'xmult', 'xmult'}},
    darkdramon = {{'xmult', 'xmult'}}, amphimon = {{'xmult', 'xmult'}},
    meramon = {{'xmult', 'xmult'}},
    deathmeramon = {{'emult', 'emult'}}, gankoomon = {{'emult', 'emult'}},
    bluemeramon = {{'xmult', 'xmult'}}, puppetmon = {{'xmult', 'xmult', 4}},
    wargrowlmon = {{'mult', 'mult', 20}}, knightmon = {{'mult', 'mult'}},
    turuiemon = {{'mult', 'mult'}}, wendigomon = {{'mult', 'mult'}},
    antylamon = {{'good_xmult', 'xmult'}, {'evil_xmult', 'xmult'}},
    ginryumon = {{'mult', 'mult'}}, hisyaryumon = {{'xmult', 'xmult'}},
    ouryumon = {{'emult', 'emult'}},
    fusamon = {{'mult', 'mult'}}, bowmon = {{'mult', 'mult'}},
    loogamon = {{'mult', 'mult'}}, loogarmon = {{'mult', 'mult'}},
    soloogarmon = {{'solo_xmult', 'xmult'}},
    helloogarmon = {{'hello_xmult', 'xmult'}},
    fenrirloogamon = {{'solo_xmult', 'xmult'}, {'hello_xmult', 'xmult'}},
    bibimon = {{'chips', 'chips'}},
    runnermon = {{'chips', 'chips'}}, pistmon = {{'chips', 'chips'}},
    exermon = {{'chips', 'chips'}}, namakemon = {{'chips', 'chips'}},
    footmon = {{'xchips', 'xchips'}},
    archillesmon = {{'chips', 'chips'}, {'xchips', 'xchips'}},
    climbmon = {{'xmult', 'xmult'}}, shivamon = {{'xmult', 'xmult'}},
    fenrirloogamon_takemikazuchi = {{'emult', 'emult'}, {'echips', 'echips'}},
    sunmon = {{'mult', 'mult'}}, moonmon = {{'chips', 'chips'}},
    coronamon = {{'mult', 'mult'}}, lunamon = {{'chips', 'chips'}},
    firamon = {{'xmult', 'xmult'}}, lekismon = {{'chips', 'chips'}},
    flaremon = {{'xmult', 'xmult'}}, crescemon = {{'chips', 'chips'}},
    apollomon = {{'xmult', 'xmult'}}, dianamon = {{'xchips', 'xchips'}},
    gracenovamon = {{'emult', 'emult'}, {'xchips', 'xchips'}}
}

local xforms = {
    gabumon = {{'x_gabumon_chips', 'xchips'}},
    garurumon = {{'x_garurumon_chips', 'xchips'}},
    leomon = {{'x_leomon_chips', 'xchips'}},
    weregarurumon = {{'x_weregarurumon_chips', 'xchips'}},
    metalgarurumon = {{'x_metalgarurumon_echips', 'echips'}},
    wargreymon = {{'x_wargreymon_emult', 'emult'}},
    blackwargreymon = {{'x_blackwargreymon_emult', 'emult'}},
    wargrowlmon = {{'x_antibody_wargrowl_xmult', 'xmult'}},
    numemon = {{'x_numemon_discards', 'xmult', 0, 0.01}}
}

local function base(entry, card)
    local field, kind = entry[1], entry[2]
    local center = card.config.center
    local extra = center and center.config and center.config.extra or {}
    local initial = entry[3] or extra[field] or ((kind == 'chips' or kind == 'mult') and 0 or 1)
    for _, slug in ipairs(BM.get_inherited(card)) do
        local def = BM.inherited_defs[slug]
        if def.base then initial = def.base(card, field, initial) end
    end
    return initial
end

local function gain(extra, entry, card)
    local initial = base(entry, card)
    return math.max(0, ((extra[entry[1]] or initial) - initial) * (entry[4] or 1))
end

local function convert(value, from, to)
    if from == to then return value end
    return value * scale[from] / scale[to] * 0.25
end

local function record(card, fields, mode)
    local extra = card.ability.extra
    local progress = extra.bm_progress
    local bank = progress.bank
    local applied = progress[mode] or {}
    for _, entry in ipairs(fields or {}) do
        local field, kind = entry[1], entry[2]
        local current = gain(extra, entry, card)
        local old = bank[field] and bank[field].gain or 0
        local change = applied[field] and current - applied[field] or current
        bank[field] = {kind = kind, gain = math.max(0, old + change)}
        applied[field] = current
    end
    progress[mode] = applied
end

local function apply(card, fields, mode)
    local extra = card.ability.extra
    local progress = extra.bm_progress
    local bank = progress.bank
    local applied = {}
    local main = 1
    local most = -1
    if fields and #fields > 1 then
        for i, entry in ipairs(fields) do
            local amount = bank[entry[1]] and bank[entry[1]].gain or 0
            if amount > most then main, most = i, amount end
        end
    end
    for i, entry in ipairs(fields or {}) do
        local field, kind = entry[1], entry[2]
        local total = bank[field] and bank[field].gain or 0
        if i == main then
            for key, value in pairs(bank) do
                local direct = false
                for _, target in ipairs(fields) do
                    if target[1] == key then direct = true end
                end
                if not direct then total = total + convert(value.gain, value.kind, kind) end
            end
        end
        local initial = base(entry, card)
        local native = gain(extra, entry, card)
        total = math.max(total, native)
        extra[field] = initial + total / (entry[4] or 1)
        applied[field] = total
    end
    progress[mode] = applied
end

local function copy_bank(bank)
    local out = {}
    for field, value in pairs(bank) do
        out[field] = {kind = value.kind, gain = value.gain}
    end
    return out
end

local function x_defaults(card, slug)
    local e = card.ability.extra
    if slug == 'wargreymon' then
        e.x_wargreymon_emult = e.x_wargreymon_emult or 1 + math.max(0, (e.xmult or 1) - 1) / 10
    elseif slug == 'blackwargreymon' then
        e.x_blackwargreymon_emult = e.x_blackwargreymon_emult or 1 + math.max(0, (e.xmult or 1) - 1) / 10
    elseif slug == 'metalgarurumon' then
        e.x_metalgarurumon_echips = e.x_metalgarurumon_echips or 1 + math.max(0, (e.xchips or 1) - 1) / 10
    elseif slug == 'wargrowlmon' then
        e.x_antibody_wargrowl_xmult = e.x_antibody_wargrowl_xmult or math.max(1, (e.mult or 0) / 10)
    end
end

function BM.capture_digimon_progress(card, slug)
    local extra = card.ability.extra
    local progress = extra.bm_progress
    local is_x = BM.has_x_antibody(card) and not BM.is_natural_x(card)
    if not progress then
        progress = {bank = {}}
        extra.bm_progress = progress
        record(card, normal[slug], 'normal')
        if is_x then record(card, xforms[slug], 'x') end
    else
        record(card, is_x and xforms[slug] or normal[slug], is_x and 'x' or 'normal')
    end
    return copy_bank(progress.bank)
end

function BM.restore_digimon_progress(card, slug, bank, has_x)
    card.ability.extra.bm_progress = {bank = copy_bank(bank)}
    apply(card, normal[slug], 'normal')
    if has_x then
        x_defaults(card, slug)
        apply(card, xforms[slug], 'x')
    end
end

function BM.start_x_progress(card)
    local slug = BM.get_card_slug(card)
    local bank = BM.capture_digimon_progress(card, slug)
    card.ability.extra.bm_progress = {bank = bank}
    apply(card, normal[slug], 'normal')
    x_defaults(card, slug)
    apply(card, xforms[slug], 'x')
end

function BM.end_x_progress(card)
    local slug = BM.get_card_slug(card)
    local extra = card.ability.extra
    local progress = extra.bm_progress
    if not progress then return end
    record(card, xforms[slug], 'x')
    apply(card, normal[slug], 'normal')
end
