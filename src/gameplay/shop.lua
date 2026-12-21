local BM = Balatromon

BM.lineage_shop_balance = BM.lineage_shop_balance or {
    Rookie = {
        decay = 0.65,
        minimum = 0.10
    },
    ['In-Training'] = {
        decay = 0.82,
        minimum = 0.30
    },
    Fresh = {
        decay = 0.90,
        minimum = 0.50
    },
    precision = 10
}

local function split_lineage_targets(text)
    local out = {}

    for part in tostring(text or ''):gmatch('[^,]+') do
        local name = part:match('^%s*(.-)%s*$')

        if name ~= '' and name ~= '-' then
            out[#out + 1] = BM.slug(name)
        end
    end

    return out
end

local function add_lineage_edge(graph, source, target)
    if not source
    or not target
    or source == ''
    or target == '' then
        return
    end

    graph.forward[source] =
        graph.forward[source] or {}

    graph.reverse[target] =
        graph.reverse[target] or {}

    graph.forward[source][
        #graph.forward[source] + 1
    ] = target

    graph.reverse[target][
        #graph.reverse[target] + 1
    ] = source
end

local function build_lineage_graph(include_x)
    local graph = {
        forward = {},
        reverse = {}
    }

    for slug, def in pairs(
        BM.joker_defs or {}
    ) do
        for _, target in ipairs(
            split_lineage_targets(
                def.evolves_to
            )
        ) do
            add_lineage_edge(
                graph,
                slug,
                target
            )
        end
    end

    if include_x then
        for source, targets in pairs(
            BM.x_antibody_extra_evolutions
            or {}
        ) do
            for _, target in ipairs(
                targets or {}
            ) do
                add_lineage_edge(
                    graph,
                    BM.slug(source),
                    BM.slug(target)
                )
            end
        end
    end

    return graph
end

local function lineage_sorted_keys(set)
    local out = {}

    for key in pairs(set or {}) do
        out[#out + 1] = key
    end

    table.sort(out)

    return out
end

local function get_rookie_families(
    slug,
    graph,
    cache
)
    slug = BM.slug(slug or '')
    slug = BM.family_variants[slug] or slug

    if slug == '' then
        return {}
    end

    if cache[slug] then
        return cache[slug]
    end

    local def =
        BM.joker_defs
        and BM.joker_defs[slug]

    if not def then
        cache[slug] = {}
        return cache[slug]
    end

    if def.stage == 'Rookie' then
        cache[slug] = {slug}
        return cache[slug]
    end

    local found = {}
    local seen = {}

    local forward =
        def.stage == 'Fresh'
        or def.stage == 'In-Training'

    local function walk(current)
        if seen[current] then
            return
        end

        seen[current] = true

        local current_def =
            BM.joker_defs
            and BM.joker_defs[current]

        if current_def
        and current_def.stage == 'Rookie' then
            found[current] = true
            return
        end

        local next_nodes

        if forward then
            next_nodes =
                graph.forward[current]
        else
            next_nodes =
                graph.reverse[current]
        end

        for _, next_slug in ipairs(
            next_nodes or {}
        ) do
            walk(next_slug)
        end
    end

    walk(slug)

    cache[slug] =
        lineage_sorted_keys(found)

    return cache[slug]
end

local function get_history_rookie(card)
    local e =
        card
        and card.ability
        and card.ability.extra
        or {}

    for i =
        #(e.evolution_history or {}),
        1,
        -1
    do
        local slug =
            BM.slug(
                e.evolution_history[i]
            )

        local def =
            BM.joker_defs
            and BM.joker_defs[slug]

        if def
        and def.stage == 'Rookie' then
            return slug
        end
    end

    return nil
end

local function add_card_lineage_pressure(
    card,
    pressure,
    normal_graph,
    x_graph,
    normal_cache,
    x_cache
)
    if not BM.is_digimon(card) then
        return
    end

    local slug =
        BM.get_card_slug(card)

    if not slug then
        return
    end

    local has_x =
        BM.has_x_antibody
        and BM.has_x_antibody(card)
        or false

    local graph =
        has_x
        and x_graph
        or normal_graph

    local cache =
        has_x
        and x_cache
        or normal_cache

    local families =
        get_rookie_families(
            slug,
            graph,
            cache
        )

    if #families == 1 then
        local rookie =
            families[1]

        pressure[rookie] =
            (pressure[rookie] or 0)
            + 1

        return
    end

    local history_rookie =
        get_history_rookie(card)

    if history_rookie then
        pressure[history_rookie] =
            (pressure[history_rookie] or 0)
            + 1

        return
    end

    if #families > 0 then
        local share =
            1 / #families

        for _, rookie in ipairs(
            families
        ) do
            pressure[rookie] =
                (pressure[rookie] or 0)
                + share
        end
    end
end

local function get_lineage_pressure(
    normal_graph,
    x_graph,
    normal_cache,
    x_cache
)
    local pressure = {}

    for _, card in ipairs(
        G.jokers
        and G.jokers.cards
        or {}
    ) do
        add_card_lineage_pressure(
            card,
            pressure,
            normal_graph,
            x_graph,
            normal_cache,
            x_cache
        )
    end

    BM.current_rookie_lineage_pressure =
        pressure

    return pressure
end

local function get_entry_slug(entry)
    local key =
        tostring(entry.key or '')

    local prefix =
        'j_'
        .. BM.PREFIX
        .. '_'

    if key:sub(1, #prefix)
    == prefix then
        return key:sub(
            #prefix + 1
        )
    end

    return BM.slug(key)
end

local function get_shop_lineage_pressure(
    entry,
    pressure,
    graph,
    cache
)
    if entry.stage ~= 'Rookie'
    and entry.stage ~= 'In-Training'
    and entry.stage ~= 'Fresh' then
        return 0
    end

    local families =
        get_rookie_families(
            get_entry_slug(entry),
            graph,
            cache
        )

    if #families == 0 then
        return 0
    end

    local total = 0

    for _, rookie in ipairs(
        families
    ) do
        total =
            total
            + (pressure[rookie] or 0)
    end

    return total / #families
end

local function get_lineage_multiplier(
    stage,
    pressure
)
    local config =
        BM.lineage_shop_balance[
            stage
        ]

    if not config
    or pressure <= 0 then
        return 1
    end

    return math.max(
        config.minimum,
        config.decay ^ pressure
    )
end

if not BM._shop_pool_patched and get_current_pool then
    BM._shop_pool_patched = true

    local old_get_current_pool = get_current_pool

    get_current_pool = function(
        _type,
        _rarity,
        _legendary,
        _append
    )
        if _type == 'Joker'
        and (_append == 'sho' or _append == 'shop') then

            if BM.mutable_active and BM.mutable_active() then
                local pool = {}

                for slug in pairs(BM.joker_defs or {}) do
                    local key = BM.center_key(slug)
                    local center = G.P_CENTERS[key]

                    if center and center.balatromon == true and center.balatromon_stage ~= 'Digitama' and not BM.is_extinct(key) and BM.kekomon_shop_allowed(slug) then
                        pool[#pool + 1] = key
                    end
                end

                if #pool > 0 then
                    table.sort(pool)
                    return pool, 'BalatromonMutableShop_' .. tostring(_rarity or 'Random')
                end
            end

            local pool = {}

            local normal_graph =
                build_lineage_graph(false)

            local x_graph =
                build_lineage_graph(true)

            local normal_cache = {}
            local x_cache = {}

            local lineage_pressure =
                get_lineage_pressure(
                    normal_graph,
                    x_graph,
                    normal_cache,
                    x_cache
                )

            local precision =
                BM.lineage_shop_balance.precision
                or 10
            
            for _, entry in ipairs(BM.shop_joker_keys) do
                local center = G.P_CENTERS[entry.key]

                if center and not BM.is_extinct(entry.key) then
                    local copy_line = BM.kekomon_line[entry.shop_slug]
                    local allowed = BM.kekomon_shop_allowed(entry.shop_slug)

                    local special_shop_ultimate =
                        entry.stage == 'Ultimate'
                        and (
                            entry.key == BM.center_key('monzaemon')
                            or entry.key == BM.center_key('warumonzaemon')
                            or entry.key == BM.center_key('polarbearmon')
                        )

                    local voucher_ultimate =
                        entry.stage == 'Ultimate'
                        and G.GAME
                        and G.GAME.balatromon_mega_digivolution == true

                    if entry.stage == 'Ultimate'
                    and not copy_line
                    and not special_shop_ultimate
                    and not voucher_ultimate then
                        allowed = false
                    end

                    if allowed
                    and center.in_pool
                    and not special_shop_ultimate
                    and not voucher_ultimate then
                        local ok = center:in_pool({
                            source = _append
                        })

                        allowed = ok ~= false
                    end

                    if allowed then
                        local weight = entry.weight or 1

                        if entry.shop_slug == 'kekomon' then
                            weight = G.GAME and G.GAME.balatromon_digivice_abundance and 3 or 1
                        elseif entry.stage == 'Rookie' then
                            if G.GAME
                            and G.GAME.balatromon_digivice_abundance then
                                weight = 10
                            else
                                weight = 4
                            end

                        elseif entry.stage == 'Champion' then
                            if G.GAME
                            and G.GAME.balatromon_digivice_abundance then
                                weight = 3
                            else
                                weight = 1
                            end
                        end

                        local family_pressure =
                            get_shop_lineage_pressure(
                                entry,
                                lineage_pressure,
                                normal_graph,
                                normal_cache
                            )

                        local multiplier =
                            get_lineage_multiplier(
                                entry.shop_slug == 'kekomon' and 'Champion' or entry.stage,
                                family_pressure
                            )

                        weight =
                            weight
                            * multiplier

                    local copies =
                            math.max(
                                1,
                                math.floor(
                                weight
                                    * precision
                                    + 0.5
                                )
                            )

                        for _ = 1, copies do
                            pool[#pool + 1] =
                                entry.key
                        end
                    end
                end
            end

            if #pool > 0 then
                return pool, 'BalatromonShop'
            end
        end

    local pool, pool_key = old_get_current_pool(
        _type,
        _rarity,
        _legendary,
        _append
    )


    return pool, pool_key
    end
end

assert(SMODS.load_file('src/gameplay/meat_farm.lua'))()

function BM.santa_gift_count(card)
    local id = card and card.ability and card.ability.extra and card.ability.extra.santa_gift_id
    if not id then return 0 end
    local count = 0
    for _, gift in ipairs(G.GAME and G.GAME.bm_santa_gifts or {}) do
        if gift.owner == id then count = count + 1 end
    end
    return count
end

function BM.start_santa_shake(card)
    if card._bm_santa_shaking or BM.santa_gift_count(card) == 0 then return end
    card._bm_santa_shaking = true
    juice_card_until(card, function(c)
        local pending = not c.REMOVED and c.area == G.jokers and BM.get_card_slug(c) == 'santa_agumon' and BM.santa_gift_count(c) > 0
        if not pending then c._bm_santa_shaking = nil end
        return pending
    end, true)
end

function BM.queue_santa_gift(card)
    local game, e = G.GAME, card.ability.extra
    game.bm_santa_gifts = game.bm_santa_gifts or {}
    if not e.santa_gift_id then
        game.bm_santa_gift_id = (game.bm_santa_gift_id or 0) + 1
        e.santa_gift_id = game.bm_santa_gift_id
    end
    local in_shop = G.STATE == G.STATES.SHOP or (G.shop and G.shop_jokers and G.pack_cards and not G.pack_cards.REMOVED)
    game.bm_santa_gifts[#game.bm_santa_gifts + 1] = {owner = e.santa_gift_id, round = (game.round or 0) + (in_shop and 1 or 0)}
    BM.start_santa_shake(card)
    BM.care_animation(card, 'Gift!', G.C.MONEY)
end

local shop_items, shop_area
local function santa_shop_items()
    local items = {}
    for _, name in ipairs({'shop_jokers', 'shop_vouchers', 'shop_booster'}) do
        local area = G[name]
        if not area then return end
        for _, card in ipairs(area.cards) do
            if not card.REMOVED and not card.getting_sliced and type(card.cost) == 'number' then items[#items + 1] = card end
        end
    end
    return items
end

local function same_shop_items(a, b)
    if not a or #a ~= #b then return false end
    for i, item in ipairs(b) do if a[i] ~= item then return false end end
    return true
end

local function santa_gifts()
    local game = G.GAME
    if not game then shop_items = nil; shop_area = nil; return end
    if (game.bm_cookie_rewards or 0) > 0 then
        game.bm_santa_gifts = game.bm_santa_gifts or {}
        local round = (game.round or 0) + (G.STATE == G.STATES.SHOP and 1 or 0)
        for i = 1, game.bm_cookie_rewards do game.bm_santa_gifts[#game.bm_santa_gifts + 1] = {round = round} end
        game.bm_cookie_rewards = nil
    end
    local gifts = game.bm_santa_gifts
    if not gifts or #gifts == 0 then shop_items = nil; shop_area = nil; return end
    for _, card in ipairs(G.jokers and G.jokers.cards or {}) do
        if BM.get_card_slug(card) == 'santa_agumon' then BM.start_santa_shake(card) end
    end
    if G.STATE ~= G.STATES.SHOP or not G.STATE_COMPLETE or G.OVERLAY_MENU then
        shop_items = nil
        shop_area = nil
        return
    end
    local round = game.round or 0
    local ready = false
    for _, gift in ipairs(gifts) do if gift.round <= round then ready = true; break end end
    if not ready then return end
    local items = santa_shop_items()
    if not items or #items == 0 then return end
    if shop_area ~= G.shop_jokers or not same_shop_items(shop_items, items) then
        shop_area, shop_items = G.shop_jokers, items
        return
    end
    local i = 1
    while i <= #gifts do
        local gift = gifts[i]
        if gift.round <= round then
            local pool = {}
            for _, item in ipairs(items) do
                if item.cost > 0 or not (item.edition and item.edition.negative) then pool[#pool + 1] = item end
            end
            if #pool == 0 then gift.round = round + 1; i = i + 1
            else
                local item = BM.random_element(pool, 'santa_agumon_gift')
                local free = item.cost == 0
                item.ability.couponed = true
                item.ability.bm_cookie_free = true
                if free then item:set_edition({negative = true}, true) end
                item:set_cost()
                item.cost = 0
                item:juice_up()
                table.remove(gifts, i)
            end
        else
            i = i + 1
        end
    end
end

local set_cost = Card.set_cost
function Card:set_cost(...)
    local result = set_cost(self, ...)
    if self.ability.bm_cookie_free and self.area and (self.area == G.shop_jokers or self.area == G.shop_vouchers or self.area == G.shop_booster) then self.cost = 0 end
    return result
end

local game_update = Game.update
function Game:update(dt, ...)
    local result = game_update(self, dt, ...)
    santa_gifts()
    return result
end
