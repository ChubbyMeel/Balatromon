local BM = Balatromon

local function selected_appmon()
    for _, card in ipairs(
        G.jokers
        and G.jokers.highlighted
        or {}
    ) do
        if BM.is_appmon
        and BM.is_appmon(card) then
            return card
        end
    end
end

local function appmon_immediately_right_of(left)
    if not left or not G.jokers then
        return nil
    end

    for i, card in ipairs(G.jokers.cards) do
        if card == left then
            local right = G.jokers.cards[i + 1]

            if right
            and BM.is_appmon
            and BM.is_appmon(right) then
                return right
            end

            return nil
        end
    end
end

local function app_link_can_link()
    local left = selected_appmon()
    local right = appmon_immediately_right_of(left)

    if not left or not right then
        return false
    end

    if BM.can_appmon_combine(left, right) then
        return true
    end

    return BM.get_appmon_uses(left)
        < BM.get_appmon_max_uses(left)
end

local function can_swap_jogress(card)
    if not card
    or not BM.is_jogress_card(card) then
        return false
    end

    local current =
        BM.native_card_identity(card)

    local sources =
        card.ability
        and card.ability.extra
        and card.ability.extra.jogress_sources

    local second =
        type(sources) == 'table'
        and sources[2]

    return current ~= nil
        and second ~= nil
        and second.rank ~= nil
        and second.suit ~= nil
end


local function swap_jogress_identities(card)
    if not can_swap_jogress(card) then
        return false
    end

    local old_base =
        BM.native_card_identity(card)

    local sources =
        card.ability.extra.jogress_sources

    local old_second = {
        rank = sources[2].rank,
        suit = sources[2].suit
    }

    local rank_key =
        BM.rank_name(
            old_second.rank
        )

    local changed, err =
        SMODS.change_base(
            card,
            old_second.suit,
            rank_key
        )

    if not changed then
        print(
            '[Balatromon] Failed to swap Jogress: '
            .. tostring(err)
        )

        return false
    end

    card.ability.extra.jogress_sources = {
        {
            rank = old_second.rank,
            suit = old_second.suit
        },

        {
            rank = old_base.rank,
            suit = old_base.suit
        }
    }

    card:juice_up(
        0.5,
        0.5
    )

    return true
end

SMODS.ConsumableType {
    key = 'DigiItem',
    primary_colour = G.C.ORANGE,
    secondary_colour = G.C.YELLOW,
    loc_txt = {
        name = 'Digi Item',
        collection = 'Digi Items',
        undiscovered = {name = 'Unknown Digi Item', text = {'Find this item in a run'}},
    },
    collection_rows = {4, 4},
    shop_rate = 1.0,
}


SMODS.UndiscoveredSprite {
    key = 'DigiItem',
    atlas = 'Undiscovered',
    pos = {x = 0, y = 0},
    no_overlay = true
}


local function selected_digimon(max_count)
    local selected = {}
    for _, c in ipairs(G.jokers and G.jokers.highlighted or {}) do
        if BM.is_digimon(c) then
            selected[#selected + 1] = c
            if max_count and #selected >= max_count then break end
        end
    end
    return selected
end

local function selected_playing_cards(
    max_count
)
    local selected = {}

    for _, playing_card in ipairs(
        G.hand
        and G.hand.highlighted
        or {}
    ) do
        selected[
            #selected + 1
        ] =
            playing_card

        if max_count
        and #selected >= max_count then
            break
        end
    end

    return selected
end

local function can_jogress_source(card)
    return card
        and not BM.is_jogress_card(card)
        and BM.native_card_identity(
            card
        ) ~= nil
end


local function card_is_highlighted(card)
    if not card then return false end
    if card.highlighted then return true end

    local area = card.area
    for _, highlighted in ipairs(area and area.highlighted or {}) do
        if highlighted == card then return true end
    end

    return false
end

local function update_x_antibody_target_hints(card)
    if card_is_highlighted(card) then
        BM._x_antibody_hint_card =
            card

    elseif BM._x_antibody_hint_card
        == card then

        BM._x_antibody_hint_card =
            nil
    end
end


function BM.x_antibody_targeting_active()
    local card =
        BM._x_antibody_hint_card

    if not card
    or card.REMOVED then
        return false
    end

    return card_is_highlighted(
        card
    )
end

local function clear_extra_joker_highlights()
    if not G.jokers then return end

    if G.jokers.unhighlight_all then
        G.jokers:unhighlight_all()
        return
    end

    for i = #(G.jokers.highlighted or {}), 1, -1 do
        local joker = G.jokers.highlighted[i]
        if joker and joker.highlight then joker:highlight(false) end
    end
end

local function stop_multi_joker_targeting(card, clear_highlights)
    if BM._multi_joker_target_card ~= card then return end

    if G.jokers and G.jokers.config then
        G.jokers.config.highlighted_limit = BM._multi_joker_previous_limit or 1
    end

    BM._multi_joker_target_card = nil
    BM._multi_joker_previous_limit = nil
    BM._multi_joker_target_limit = nil

    if clear_highlights then
        clear_extra_joker_highlights()
    end
end

local function update_multi_joker_targeting(card, max_targets)
    if not G.jokers or not G.jokers.config then return end

    if card_is_highlighted(card) then
        if BM._multi_joker_target_card ~= card then
            if BM._multi_joker_target_card then
                local old = BM._multi_joker_target_card
                stop_multi_joker_targeting(old, true)
            end

            BM._multi_joker_target_card = card
            BM._multi_joker_previous_limit = G.jokers.config.highlighted_limit or 1
        end

        BM._multi_joker_target_limit = max_targets
        G.jokers.config.highlighted_limit = max_targets
    elseif BM._multi_joker_target_card == card then
        stop_multi_joker_targeting(card, true)
    end
end

local function change_bond(card, amount)
    if not BM.is_digimon(card) then
        return
    end

    local e = card.ability.extra

    if e.permanently_disabled then
        return
    end

    local max_bond = BM.get_bond_max(card)

    e.bond = math.max(
        0,
        math.min(
            max_bond,
            (e.bond or 0) + (amount or 0)
        )
    )

    if BM.is_bond_full(card) then
        BM.start_bond_shake(card)
    end
end

local function change_care(card, amount)
    if not BM.is_digimon(card) then return end
    local e = card.ability.extra
    BM.set_care_value(card, 'care_mistakes', math.max(0, math.min(3, (e.care_mistakes or 0) + (amount or 0))))
    if e.care_mistakes < 3 then e.care_crisis = nil end
end

local function stage_cards(stage)
    local out = {}
    for slug, def in pairs(BM.joker_defs or {}) do
        if def.stage == stage then
            local key = BM.center_key(slug)
            if G.P_CENTERS[key] and not BM.is_extinct(key) then out[#out + 1] = key end
        end
    end
    return out
end

local function room_for(area, n)
    if not area then return false end
    return #area.cards + (n or 1) <= area.config.card_limit
end

local function create_random_stage(stage, count, seed)
    count = count or 1
    local pool = stage_cards(stage)
    if #pool == 0 then return 0 end
    local made = 0
    for i = 1, count do
        if not BM.has_room(G.jokers) then break end
        local key = BM.random_element(pool, (seed or 'balatromon_stage') .. tostring(i))
        if key then
            SMODS.add_card { set = 'Joker', area = G.jokers, key = key }
            made = made + 1
        end
    end
    return made
end

local function leftmost_stage(stages)
    local wanted = {}
    for _, s in ipairs(stages) do wanted[s] = true end
    for _, c in ipairs(G.jokers and G.jokers.cards or {}) do
        if BM.is_digimon(c) and wanted[c.config.center.balatromon_stage] then return c end
    end
end

local function random_stage_targets(stages, amount, seed)
    local wanted, pool = {}, {}
    for _, s in ipairs(stages) do wanted[s] = true end
    for _, c in ipairs(G.jokers and G.jokers.cards or {}) do
        if BM.is_digimon(c) and wanted[c.config.center.balatromon_stage] then pool[#pool+1] = c end
    end
    local result = {}
    while #pool > 0 and #result < amount do
        local pick = BM.random_element(pool, seed .. tostring(#result + 1))
        if not pick then break end
        result[#result+1] = pick
        for i,c in ipairs(pool) do if c == pick then table.remove(pool,i); break end end
    end
    return result
end


local function has_stage(stages, stage)
    for _, wanted in ipairs(stages) do
        if wanted == stage then return true end
    end
    return false
end

local function eligible_stage_cards(stages, device_key)
    local out = {}
    for _, c in ipairs(G.jokers and G.jokers.cards or {}) do
        if BM.is_digimon(c)
        and has_stage(stages, c.config.center.balatromon_stage)
        and BM.can_digivolve_with(c, device_key) then
            out[#out + 1] = c
        end
    end
    return out
end

local function leftmost_ready_stage(stages, device_key)
    for _, c in ipairs(G.jokers and G.jokers.cards or {}) do
        if BM.is_digimon(c)
        and (has_stage(stages, c.config.center.balatromon_stage) or (device_key == 'golden_digivice' and BM.get_card_slug(c) == 'rapidmon'))
        and BM.can_digivolve_with(c, device_key) then
            return c
        end
    end
end

local function random_ready_stage_targets(stages, amount, seed, device_key)
    local pool = eligible_stage_cards(stages, device_key)
    local result = {}

    while #pool > 0 and #result < amount do
        local pick = BM.random_element(pool, seed .. tostring(#result + 1))
        if not pick then break end
        result[#result + 1] = pick

        for i, c in ipairs(pool) do
            if c == pick then
                table.remove(pool, i)
                break
            end
        end
    end

    return result
end

local function eligible_d3_cards()
    local out = {}

    for _, c in ipairs(
        G.jokers
        and G.jokers.cards
        or {}
    ) do
        if BM.is_digimon(c) then
            local stage =
                c.config
                and c.config.center
                and c.config.center
                    .balatromon_stage

            local slug =
                BM.get_card_slug(c)

            local normal_target =
                stage == 'In-Training'
                or stage == 'Rookie'

            local special_target =
                slug == 'exveemon'

            if (
                normal_target
                or special_target
            )
            and BM.can_digivolve_with(
                c,
                'd3'
            ) then
                out[#out + 1] = c
            end
        end
    end

    return out
end


local function d3_can_use()
    return #eligible_d3_cards() > 0
end


local function d3_use()
    local pool =
        eligible_d3_cards()

    local targets = {}

    while #pool > 0
    and #targets < 2 do
        local pick =
            BM.random_element(
                pool,
                'd3'
                    .. tostring(
                        #targets + 1
                    )
            )

        if not pick then
            break
        end

        targets[#targets + 1] =
            pick

        for i, c in ipairs(pool) do
            if c == pick then
                table.remove(
                    pool,
                    i
                )

                break
            end
        end
    end

    BM.begin_evolution_sequence(
        targets,
        'd3'
    )
end

local function device_can_use(stages, random_count, device_key)
    if random_count then
        return #eligible_stage_cards(stages, device_key) > 0
    end
    return leftmost_ready_stage(stages, device_key) ~= nil
end

local function device_use(stages, random_count, seed, device_key)
    local targets = {}

    if random_count then
        targets = random_ready_stage_targets(stages, random_count, seed, device_key)
    else
        local target = leftmost_ready_stage(stages, device_key)
        if target then targets[1] = target end
    end

    BM.begin_evolution_sequence(targets, device_key)
end

local COMMON_CARD = {
    set = 'DigiItem',
    atlas = 'Joker',
    pos = {x=0,y=0},
    discovered = false,
    unlocked = true,
}
local function selected_clip_target()
    local targets = selected_digimon(2)
    if #targets == 1 then return targets[1] end
end

local function finish_clip_use(target)
    target:juice_up(0.6, 0.5)
    play_sound('tarot1')
    G.jokers:unhighlight_all()
end



SMODS.Consumable {
    set = 'Spectral',
    key = 'gilded_coat',
    atlas = 'Consumable',
    pos = {x = 1, y = 5},
    discovered = false,
    unlocked = true,
    cost = 3,
    loc_txt = {
        name = 'Gilded Coat',
        text = {
            'Upgrade the {C:attention}Attribute Clip{}',
            'on {C:attention}1 selected Digimon{}'
        }
    },
    can_use = function(self, card)
        local target = selected_clip_target()
        return target and BM.has_attribute_clip(target)
    end,
    use = function(self, card, area, copier)
        local target = selected_clip_target()
        BM.upgrade_attribute_clip(target)
        finish_clip_use(target)
    end,
}

local function record_food_spoil()
    if not G
    or not G.GAME
    or G.GAME.seeded
    or G.GAME.challenge then
        return
    end

    local profile = G.PROFILES
        and G.SETTINGS
        and G.PROFILES[G.SETTINGS.profile]

    if not profile then
        return
    end

    profile.career_stats = profile.career_stats or {}
    profile.career_stats.balatromon_foods_spoiled =
        (profile.career_stats.balatromon_foods_spoiled or 0) + 1

    if G.save_progress then
        G:save_progress()
    end

    if check_for_unlock then
        check_for_unlock({
            type = 'balatromon_food_spoiled'
        })
    end
end

local function food_warranty_active()
    return G and G.GAME and (G.GAME.balatromon_food_warranty == true or (G.GAME.used_vouchers and G.GAME.used_vouchers['v_' .. BM.PREFIX .. '_food_warranty'] == true))
end

local function create_food_warranty_replacement(card)
    if not food_warranty_active()
    or not G.consumeables
    or not BM.has_room(G.consumeables) then
        return nil
    end

    local seed = 'balatromon_food_warranty_'
        .. tostring(card and card.sort_id or 0)

    local set = BM.random_element(
        {'Tarot', 'DigiItem'},
        seed .. '_set'
    ) or 'Tarot'

    return SMODS.add_card {
        set = set,
        area = G.consumeables,
        key_append = seed
    }
end

local function spoil_food(card)
    if not card or card.REMOVED or card._bm_spoiling then
        return
    end

    card._bm_spoiling = true

    record_food_spoil()
    create_food_warranty_replacement(card)

    G.E_MANAGER:add_event(Event({
        trigger = 'after',
        delay = 0.35,
        func = function()
            if card and not card.REMOVED then
                card:start_dissolve()
            end

            return true
        end
    }))
end

local function tick_food_spoilage(card, context)
    if not card
    or card.REMOVED
    or card._bm_spoiling
    or not context.after
    or not context.main_eval then
        return
    end

    local extra = card.ability and card.ability.extra
    if not extra then
        return
    end

    extra.spoil_turns = math.max(0, (extra.spoil_turns or 1) - 1)

    if extra.spoil_turns <= 0 then
        spoil_food(card)

        return {
            message = 'Spoiled!',
            colour = G.C.RED
        }
    end
end

local function food_in_pool()
    return true, {allow_duplicates = true}
end


local function maybe_make_tired(source, target, numerator, denominator, seed)
    if not target or target.REMOVED then
        return false
    end

    if SMODS.pseudorandom_probability(
        source,
        seed,
        numerator,
        denominator
    ) then
        return BM.make_tired(
            target,
            2
        )
    end

    return false
end

SMODS.Consumable {
    set = COMMON_CARD.set,
    key = 'food',
    atlas = 'Consumable',
    pos = {x=0,y=0},
    discovered = false,
    unlocked = true,
    cost = 3,
    in_pool = food_in_pool,
    config = {
        extra = {
            spoil_turns = 6
        }
    },

    loc_txt = {
        name = 'Food',
        text = {
            'Reduce {C:attention}Hunger{} by {C:attention}1{}',
            'for up to {C:attention}2{} selected Digimon',
            '{C:inactive}Spoils in {C:attention}#1#{C:inactive} hands{}'
        }
    },

    loc_vars = function(self, info_queue, card)
        local turns = card
            and card.ability
            and card.ability.extra
            and card.ability.extra.spoil_turns
            or 6

        return {
            vars = {turns}
        }
    end,

    update = function(self, card, dt)
        update_multi_joker_targeting(card, 2)
    end,

    calculate = function(self, card, context)
        return tick_food_spoilage(card, context)
    end,

    can_use = function(self, card)
        local t = selected_digimon(3)
        return #t >= 1 and #t <= 2
    end,

    use = function(self, card, area, copier)
        local targets = selected_digimon(2)

        BM.remember_digi_item(card)

        for _, target in ipairs(targets) do
            BM.feed(target, BM.inherit_food(target, 1), true)
        end

        if BM.on_food_used then
            BM.on_food_used()
        end

        stop_multi_joker_targeting(card, true)
    end,
}

SMODS.Consumable {
    set = COMMON_CARD.set,
    key = 'hefty_food',
    atlas = 'Consumable',
    pos = {x=1,y=0},
    discovered = false,
    unlocked = true,
    cost = 4,
    in_pool = food_in_pool,
    config = {
        extra = {
            spoil_turns = 4
        }
    },

    loc_txt = {
        name = 'Hefty Food',
        text = {
            'Reduce {C:attention}Hunger{} by {C:attention}2{}',
            'for {C:attention}1{} selected Digimon',
            '{C:inactive}Spoils in {C:attention}#1#{C:inactive} hands{}'
        }
    },

    loc_vars = function(self, info_queue, card)
        local turns = card
            and card.ability
            and card.ability.extra
            and card.ability.extra.spoil_turns
            or 4

        return {
            vars = {turns}
        }
    end,

    calculate = function(self, card, context)
        return tick_food_spoilage(card, context)
    end,

    can_use = function(self, card)
        return #selected_digimon(2) == 1
    end,

    use = function(self, card, area, copier)
        BM.remember_digi_item(card)

        local t = selected_digimon(1)[1]
        if t then
            BM.feed(t, BM.inherit_food(t, 2), true)
        end

        if BM.on_food_used then
            BM.on_food_used()
        end
    end,
}

SMODS.Consumable {
    set = COMMON_CARD.set,

    key = 'frozen_meal',

    atlas = 'Consumable',

    pos = {
        x = 2,
        y = 4
    },

    discovered = false,
    unlocked = true,

    cost = 3,

    in_pool =
        food_in_pool,

    loc_txt = {
        name =
            'Frozen Meal',

        text = {
            'Reduce {C:attention}Hunger{} by {C:attention}1{}',
            'for up to {C:attention}2{} selected Digimon',
            '{C:green}#1# in #2#{} chance for each',
            'to become {C:attention}Tired{} for {C:attention}2 hands{}',
            '{C:blue}Does not spoil{}'
        }
    },

    loc_vars = function(
        self,
        info_queue,
        card
    )
        local numerator,
        denominator =
            SMODS.get_probability_vars(
                card,
                1,
                2,
                'frozen_meal_tired'
            )

        return {
            vars = {
                numerator,
                denominator
            }
        }
    end,

    update = function(
        self,
        card,
        dt
    )
        update_multi_joker_targeting(
            card,
            2
        )
    end,

    can_use = function(
        self,
        card
    )
        local targets =
            selected_digimon(3)

        return #targets >= 1
            and #targets <= 2
    end,

    use = function(
        self,
        card,
        area,
        copier
    )
        local targets =
            selected_digimon(2)

        BM.remember_digi_item(
            card
        )

        for i, target in ipairs(
            targets
        ) do
            BM.feed(target, BM.inherit_food(target, 1), true)

            maybe_make_tired(
                card,
                target,
                1,
                2,
                'frozen_meal_tired_'
                    .. tostring(i)
                    .. '_'
                    .. tostring(
                        target.sort_id
                        or 0
                    )
            )
        end

        if BM.on_food_used then
            BM.on_food_used()
        end

        stop_multi_joker_targeting(
            card,
            true
        )
    end,
}

SMODS.Consumable {
    set = COMMON_CARD.set,

    key = 'spicy_buffet',

    atlas = 'Consumable',

    pos = {
        x = 3,
        y = 4
    },

    discovered = false,
    unlocked = true,

    cost = 5,

    in_pool =
        food_in_pool,

    config = {
        extra = {
            spoil_turns = 3
        }
    },

    loc_txt = {
        name =
            'Spicy Buffet',

        text = {
            'Reduce {C:attention}Hunger{} by {C:attention}1{}',
            'for up to {C:attention}3{} selected Digimon',
            '{C:green}#2# in #3#{} chance for each',
            'to become {C:attention}Tired{} for {C:attention}2 hands{}',
            '{C:inactive}Spoils in {C:attention}#1#{C:inactive} turns{}'
        }
    },

    loc_vars = function(
        self,
        info_queue,
        card
    )
        local turns =
            card
            and card.ability
            and card.ability.extra
            and card.ability.extra.spoil_turns
            or 3

        local numerator,
        denominator =
            SMODS.get_probability_vars(
                card,
                1,
                15,
                'spicy_buffet_tired'
            )

        return {
            vars = {
                turns,
                numerator,
                denominator
            }
        }
    end,

    update = function(
        self,
        card,
        dt
    )
        update_multi_joker_targeting(
            card,
            3
        )
    end,

    calculate = function(
        self,
        card,
        context
    )
        return tick_food_spoilage(
            card,
            context
        )
    end,

    can_use = function(
        self,
        card
    )
        local targets =
            selected_digimon(4)

        return #targets >= 1
            and #targets <= 3
    end,

    use = function(
        self,
        card,
        area,
        copier
    )
        local targets =
            selected_digimon(3)

        BM.remember_digi_item(
            card
        )

        for i, target in ipairs(
            targets
        ) do
            BM.feed(target, BM.inherit_food(target, 1), true)

            maybe_make_tired(
                card,
                target,
                1,
                15,
                'spicy_buffet_tired_'
                    .. tostring(i)
                    .. '_'
                    .. tostring(
                        target.sort_id
                        or 0
                    )
            )
        end

        if BM.on_food_used then
            BM.on_food_used()
        end

        stop_multi_joker_targeting(
            card,
            true
        )
    end,
}

SMODS.Consumable {
    set = COMMON_CARD.set, key = 'playball', atlas = 'Consumable', pos = {x=2,y=0},
    discovered = false, unlocked = true, cost = 3,
    loc_txt = {name='PlayBall', text={
        'Increase {C:green}Bond{} of',
        '{C:attention}1{} selected Digimon by {C:green}1{}'
    }},
    can_use = function(self, card) return #selected_digimon(2) == 1 end,
    use = function(self, card, area, copier)
        BM.remember_digi_item(card)
        local t = selected_digimon(1)[1]
        if t then change_bond(t, 1) end
    end,
}

SMODS.Consumable {
    set = COMMON_CARD.set, key = 'bandaid', atlas = 'Consumable', pos = {x=3,y=0},
    discovered = false, unlocked = true, cost = 3,
    loc_txt = {name='Bandaid', text={
        'Remove {C:red}1 Care Mistake{}',
        'from {C:attention}1{} selected Digimon'
    }},
    can_use = function(self, card)
        local t = selected_digimon(2)
        return #t == 1 and ((t[1].ability.extra.care_mistakes or 0) > 0)
    end,
    use = function(self, card, area, copier)
        BM.remember_digi_item(card)
        local t = selected_digimon(1)[1]
        if t then change_care(t, -1) end
    end,
}

SMODS.Consumable {
    set = COMMON_CARD.set, key = 'digivice', atlas = 'Consumable', pos = {x=4,y=0},
    discovered = false, unlocked = true, cost = 4,
    loc_txt = {name='Digivice', text={
        'Digivolve the leftmost {C:attention}Fresh{},',
        '{C:attention}In-Training{}, or {C:attention}Rookie{} Digimon',
        '{C:inactive}(Choose a form if it branches){}'
    }},
    loc_vars = function(self, info_queue, card)
        BM.add_digivice_requirement_tooltip(info_queue)
        return {vars = {}}
    end,
    can_use = function(self, card) return device_can_use({'Fresh','In-Training','Rookie'}, nil, 'digivice') end,
    use = function(self, card, area, copier)
        BM.remember_digi_item(card)
        device_use({'Fresh','In-Training','Rookie'}, nil, 'digivice', 'digivice')
    end,
}

SMODS.Consumable {
    set = COMMON_CARD.set, key = 'd_3', atlas = 'Consumable', pos = {x=0,y=1},
    discovered = false, unlocked = true, cost = 5,
    loc_txt = {name='D-3', text={
        'Digivolve {C:attention}2 random{}',
        '{C:attention}In-Training{}, {C:attention}Rookie{} or any possible armor digivolution',
        '{C:inactive}(Choose a form if it branches){}'
    }},
    loc_vars = function(self, info_queue, card)
        BM.add_digivice_requirement_tooltip(info_queue)
        return {vars = {}}
    end,    
    can_use = function(
        self,
        card
    )
        return d3_can_use()
    end,

    use = function(
        self,
        card,
        area,
        copier
    )
        BM.remember_digi_item(
            card
        )

        d3_use()
    end,
}

SMODS.Consumable {
    set = COMMON_CARD.set, key = 'd_ark', atlas = 'Consumable', pos = {x=1,y=1},
    discovered = false, unlocked = true, cost = 5,
    loc_txt = {name='D-Ark', text={
        'Digivolve the leftmost {C:attention}Rookie{}',
        'or {C:attention}Champion{} Digimon',
        '{C:inactive}(Choose a form if it branches){}'
    }},
    loc_vars = function(self, info_queue, card)
        BM.add_digivice_requirement_tooltip(info_queue)
        return {vars = {}}
    end,
    can_use = function(self, card) return device_can_use({'Rookie','Champion','Rare'}, nil, 'd_ark') end,
    use = function(self, card, area, copier)
        BM.remember_digi_item(card)
        device_use({'Rookie','Champion','Rare'}, nil, 'd_ark', 'd_ark')
    end,
}

SMODS.Consumable {
    set = COMMON_CARD.set, key = 'digitama', atlas = 'Consumable', pos = {x=2,y=1},
    discovered = false, unlocked = true, cost = 5,
    loc_txt = {name='Digitama', text={
        'Create up to {C:attention}2 random In-Training{} Digimon',
        '{C:inactive}(Must have room){}'
    }},
    can_use = function(self, card) return BM.has_room(G.jokers) end,
    use = function(self, card, area, copier)
        BM.remember_digi_item(card)
        create_random_stage('In-Training', 2, 'digitama')
    end,
}


SMODS.Consumable {
    set = 'Spectral', key = 'golden_d_ark', atlas = 'Consumable', pos = {x=1,y=2},
    discovered = false, unlocked = true, cost = 4,
    loc_txt = {name='Golden D-Ark', text={
        'Digivolve the leftmost {C:attention}Ultimate{}',
        'or {C:attention}Mega{} Digimon',
        '{C:inactive}(Choose a form if it branches){}'
    }},
    loc_vars = function(self, info_queue, card)
        BM.add_digivice_requirement_tooltip(info_queue)
        return {vars = {}}
    end,
    can_use = function(self, card) return device_can_use({'Ultimate','Mega'}, nil, 'golden_d_ark') end,
    use = function(self, card, area, copier) device_use({'Ultimate','Mega'}, nil, 'golden_d_ark', 'golden_d_ark') end,
}

SMODS.Consumable {
    set = 'Spectral',
    key = 'golden_digivice',

    atlas = 'Consumable',
    pos = {x=0,y=4},

    discovered = false,
    unlocked = true,

    cost = 6,

    hidden = true,
    soul_set = 'Tarot',
    soul_rate = 0.01,

    loc_txt = {
        name = 'Golden Digivice',
        text = {
            'Digivolve the leftmost eligible',
            '{C:attention}Mega{} Digimon or {C:attention}Rapidmon{} into {C:attention}Beyond{}',
            'If no Digimon can Digivolve,',
            'turn all cards in hand into',
            '{C:attention}Glass Cards{}'
        }
    },
    loc_vars = function(self, info_queue, card)
        BM.add_digivice_requirement_tooltip(info_queue)
        return {vars = {}}
    end,
    can_use = function(self, card)
        if leftmost_ready_stage(
            {'Mega'},
            'golden_digivice'
        ) then
            return true
        end

        return G.hand
            and G.hand.cards
            and #G.hand.cards > 0
    end,

    use = function(self, card, area, copier)
        local target =
            leftmost_ready_stage(
                {'Mega'},
                'golden_digivice'
            )

        if target then
            BM.begin_evolution_sequence(
                {target},
                'golden_digivice'
            )

            return
        end

        local changes = {}

        for _, playing_card in ipairs(
            G.hand
            and G.hand.cards
            or {}
        ) do
            changes[#changes + 1] = {
                card = playing_card,
                key = 'm_glass',
                message = 'Glass!',
                colour = G.C.ATTENTION
            }
        end

        if #changes > 0 then
            BM.animate_enhancement_changes(
                changes
            )
        end
    end,
}

SMODS.Consumable {
    set = 'Spectral', key = 'golden_digitama', atlas = 'Consumable', pos = {x=2,y=2},
    discovered = false, unlocked = true, cost = 4,
    loc_txt = {name='Golden Digitama', text={
        'Create {C:attention}1 random Ultimate{} Digimon',
        '{C:inactive}(Must have room){}'
    }},
    can_use = function(self, card) return BM.has_room(G.jokers) end,
    use = function(self, card, area, copier) create_random_stage('Ultimate', 1, 'golden_digitama') end,
}

SMODS.Consumable {
    key = 'shooting_starmon',
    set = 'Spectral',

    discovered = false,
    unlocked = true,


    atlas = 'Consumable', pos = {x=3,y=2},

    cost = 4,

    loc_txt = {
        name = 'Shooting Starmon',
        text = {
            'Add a {C:attention}Silver Medal{}',
            'to {C:attention}1{} selected card'
        }
    },

    loc_vars = function(self, info_queue, card)

    info_queue[#info_queue + 1] = {
        key = 'digimeel_silver_medal_seal',
        set = 'Other'
    }

    return {}
    end,

    can_use = function(self, card)
        return G.hand
            and #G.hand.highlighted == 1
    end,

    use = function(self, card, area, copier)

        local target = G.hand.highlighted[1]

        if not target then
            return
        end

        target:juice_up(0.5, 0.5)

        play_sound('tarot1')

        G.E_MANAGER:add_event(Event({
            trigger = 'after',
            delay = 0.15,

            func = function()

                if target and not target.REMOVED then

                    target:set_seal(
                        'DigiMeel_silver_medal',
                        true,
                        false
                    )

                    target:juice_up(0.9, 0.7)

                    card_eval_status_text(
                        target,
                        'extra',
                        nil,
                        nil,
                        nil,
                        {
                            message = 'Silver Medal!',
                            colour = G.C.ATTENTION
                        }
                    )

                end

                return true
            end
        }))

        G.E_MANAGER:add_event(Event({
            trigger = 'after',
            delay = 0.35,

            func = function()

                if G.hand then
                    G.hand:unhighlight_all()
                end

                return true
            end
        }))

    end,
}



SMODS.Consumable {
    key = 'error404',
    set = 'Spectral',

    discovered = false,
    unlocked = true,

    atlas = 'Consumable', pos = {x=4,y=2},

    cost = 4,

    loc_txt = {
        name = 'Error404',
        text = {
            'Add a {C:attention}Glitch Seal{}',
            'to {C:attention}1{} selected card'
        }
    },

    loc_vars = function(self, info_queue, card)

    info_queue[#info_queue + 1] = {
        key = 'digimeel_glitch_seal',
        set = 'Other'
    }

    return {}
    end,

    can_use = function(self, card)
        return G.hand
            and #G.hand.highlighted == 1
    end,

    use = function(self, card, area, copier)

        local target = G.hand.highlighted[1]

        if not target then
            return
        end

        target:juice_up(0.5, 0.5)

        play_sound('tarot1')

        G.E_MANAGER:add_event(Event({
            trigger = 'after',
            delay = 0.15,

            func = function()

                if target and not target.REMOVED then

                    target:set_seal(
                        'DigiMeel_glitch',
                        true,
                        false
                    )

                    target:juice_up(1.0, 0.8)

                    card_eval_status_text(
                        target,
                        'extra',
                        nil,
                        nil,
                        nil,
                        {
                            message = 'ERROR404',
                            colour = G.C.PURPLE
                        }
                    )

                end

                return true
            end
        }))

        G.E_MANAGER:add_event(Event({
            trigger = 'after',
            delay = 0.35,

            func = function()

                if G.hand then
                    G.hand:unhighlight_all()
                end

                return true
            end
        }))

    end,
}



SMODS.Consumable {
    set = COMMON_CARD.set,
    key = 'digi_senses',

    atlas = 'Consumable', pos = {x=3,y=1},

    discovered = false,
    unlocked = true,

    cost = 4,

    loc_txt = {
        name = 'Digi Senses',
        text = {
            'Enhances up to {C:attention}2{} selected cards',
            'into {C:attention}Calumon Cards{}'
        }
    },

    config = {
        max_highlighted = 2
    },

    can_use = function(self, card)
        if not G.hand then
            return false
        end

        local selected = #G.hand.highlighted

        return selected >= 1
            and selected <= 2
    end,

    use = function(self, card, area, copier)
        BM.remember_digi_item(card)

        local targets = {}
        local changes = {}

        for _, playing_card in ipairs(G.hand.highlighted) do
            targets[#targets + 1] = playing_card
        end

        for _, playing_card in ipairs(targets) do
            changes[#changes + 1] = {
                card = playing_card,
                key = 'm_DigiMeel_calumon',
                message = 'Calumon!',
                colour = G.C.ATTENTION
            }
        end

        BM.animate_enhancement_changes(
            changes,
            {
                on_complete = function()
                    if G.hand then
                        G.hand:unhighlight_all()
                    end
                end
            }
        )
    end,
}


SMODS.Consumable {
    key = 'rosemons_blessing',
    set = 'DigiItem',

    discovered = false,
    unlocked = true,

    atlas = 'Consumable', pos = {x=4,y=1},

    cost = 4,

    loc_txt = {
        name = "Rosemon's Blessing",
        text = {
            'Add a {C:attention}Farm Seal{}',
            'to {C:attention}1{} selected card'
        }
    },

    loc_vars = function(self, info_queue, card)

    info_queue[#info_queue + 1] = {
        key = 'digimeel_farm_seal',
        set = 'Other'
    }

    return {}
    end,

    can_use = function(self, card)
        return G.hand
            and #G.hand.highlighted == 1
    end,

    use = function(self, card, area, copier)
        BM.remember_digi_item(card)

        local target = G.hand.highlighted[1]

        if not target then
            return
        end

        target:juice_up(0.5, 0.5)

        G.E_MANAGER:add_event(Event({
            trigger = 'after',
            delay = 0.15,

            func = function()
                if target and not target.REMOVED then

                    target:set_seal(
                        'DigiMeel_farm',
                        true,
                        false
                    )

                    target:juice_up(0.8, 0.6)

                    card_eval_status_text(
                        target,
                        'extra',
                        nil,
                        nil,
                        nil,
                        {
                            message = 'Farm Seal!',
                            colour = G.C.GREEN
                        }
                    )
                end

                return true
            end
        }))

        G.E_MANAGER:add_event(Event({
            trigger = 'after',
            delay = 0.35,

            func = function()
                if G.hand then
                    G.hand:unhighlight_all()
                end

                return true
            end
        }))
    end,
}



SMODS.Consumable {
    key = 'digital_armor',
    set = 'DigiItem',

    discovered = false,
    unlocked = true,

    atlas = 'Consumable', pos = {x=0,y=2},

    cost = 4,

    loc_txt = {
        name = 'Digital Armor',
        text = {
            'Add a {C:attention}Digital Seal{}',
            'to {C:attention}1{} selected card'
        }
    },

    loc_vars = function(self, info_queue, card)

    info_queue[#info_queue + 1] = {
        key = 'digimeel_digital_seal',
        set = 'Other'
    }

    return {}
    end,

    can_use = function(self, card)
        return G.hand
            and #G.hand.highlighted == 1
    end,

    use = function(self, card, area, copier)
        BM.remember_digi_item(card)

        local target = G.hand.highlighted[1]

        if not target then
            return
        end

        target:juice_up(0.5, 0.5)

        G.E_MANAGER:add_event(Event({
            trigger = 'after',
            delay = 0.15,

            func = function()
                if target and not target.REMOVED then

                    target:set_seal(
                        'DigiMeel_digital',
                        true,
                        false
                    )

                    target:juice_up(0.8, 0.6)

                    card_eval_status_text(
                        target,
                        'extra',
                        nil,
                        nil,
                        nil,
                        {
                            message = 'Digital Seal!',
                            colour = G.C.BLUE
                        }
                    )
                end

                return true
            end
        }))

        G.E_MANAGER:add_event(Event({
            trigger = 'after',
            delay = 0.35,

            func = function()
                if G.hand then
                    G.hand:unhighlight_all()
                end

                return true
            end
        }))
    end,
}

local function revivable(card)
    local e = card.ability and card.ability.extra
    return BM.is_digimon(card) and BM.get_card_slug(card) ~= 'recovery_digitama'
        and e and e.permanently_disabled
end

local function needs_revival()
    for _, card in ipairs(G.jokers and G.jokers.cards or {}) do
        if revivable(card) then return true end
    end
    return false
end

local function graveyard_bonus(card)
    if not card.seal and pseudorandom(pseudoseed('bm_graveyard_seal')) < 1 / 8 then
        card:set_seal(SMODS.poll_seal{key = 'bm_graveyard_seal_type', guaranteed = true}, true)
    end
    if not card.edition and pseudorandom(pseudoseed('bm_graveyard_edition')) < 1 / 10 then
        card:set_edition(SMODS.poll_edition{key = 'bm_graveyard_edition_type', guaranteed = true, no_negative = true}, true)
    end
end

SMODS.Consumable {
    key = 'graveyard',
    set = 'Spectral',
    discovered = false,
    unlocked = true,
    atlas = 'Consumable', pos = {x = 0, y = 3},
    cost = 4,
    loc_txt = {
        name = 'Graveyard',
        text = {
            'Revive {C:attention}1 selected {C:red}disabled{} Digimon',
            'as a {C:attention}Digitama{} for {C:attention}2{} rounds',
            '{C:inactive}If none need revival, turn all cards',
            '{C:inactive}in hand into {C:attention}Stone Cards{}',
            '{C:inactive}Each has a {C:green}1 in 8{} chance for a {C:attention}Seal{}',
            '{C:inactive}and {C:green}1 in 10{} chance for an {C:dark_edition}Edition{}'
        }
    },
    loc_vars = function(self, info_queue, card)
        BM.add_digimon_tooltip(info_queue, 'recovery_digitama')
        return {}
    end,
    can_use = function(self, card)
        local targets = selected_digimon(2)
        if #targets == 1 and revivable(targets[1]) then return true end
        return not needs_revival() and G.hand and #G.hand.cards > 0
    end,
    use = function(self, card, area, copier)
        local target = selected_digimon(1)[1]
        if target and revivable(target) then
            BM.make_recovery_digitama(target)
            G.jokers:unhighlight_all()
            return
        end

        local changes = {}
        for _, playing in ipairs(G.hand.cards) do
            changes[#changes + 1] = {
                card = playing,
                key = 'm_stone',
                message = 'Stone!',
                after_set = graveyard_bonus
            }
        end
        BM.animate_enhancement_changes(changes)
    end,
}

SMODS.Consumable {
    key = 'digivice_ic',
    set = 'Spectral',

    discovered = false,
    unlocked = true,

    atlas = 'Consumable',
    pos = {x=1,y=3},

    cost = 4,

    loc_txt = {
        name = 'Digivice iC',
        text = {
            'De-Digivolve {C:attention}1 selected',
            'Digimon evolved by you',
            'by {C:attention}1 stage'
        }
    },

    can_use = function(self, card)
        local targets =
            selected_digimon(2)

        return #targets == 1
            and BM.can_dedigivolve_one_stage(
                targets[1]
            )
    end,

    use = function(
        self,
        card,
        area,
        copier
    )
        local target =
            selected_digimon(1)[1]

        if not target then
            return
        end

        BM.dedigivolve_one_stage(
            target
        )

        if G.jokers
        and G.jokers.unhighlight_all then
            G.jokers:unhighlight_all()
        end
    end,
}

SMODS.Consumable {
    set = 'DigiItem',

    key = 'x_antibody',

    atlas = 'Consumable',

    pos = {
        x = 2,
        y = 3
    },

    discovered = false,
    unlocked = true,

    cost = 5,

    update = function(self, card, dt)
        update_x_antibody_target_hints(
            card
        )
    end,

    loc_txt = {
        name =
            'X-Antibody',

        text = {
            'Give {C:attention}1 selected{} viable',
            'Digimon the {C:attention}X-Antibody{}',
            'for {C:attention}5 rounds{}'
        }
    },

    can_use = function(
        self,
        card
    )
        local targets =
            selected_digimon(2)

        return #targets == 1
            and BM.is_x_antibody_viable(
                targets[1]
            )
    end,

    use = function(
        self,
        card,
        area,
        copier
    )
        BM.remember_digi_item(
            card
        )

        local target =
            selected_digimon(1)[1]

        if not target then
            return
        end

        BM.apply_x_antibody(
            target
        )

        BM._x_antibody_hint_card = nil

        if G.jokers
        and G.jokers.unhighlight_all then
            G.jokers:
                unhighlight_all()
        end
    end
}

SMODS.Consumable {
    set = 'DigiItem',
    key = 'dna_strand',
    atlas = 'Consumable',
    pos = {x = 3, y = 3},

    discovered = false,
    unlocked = true,
    cost = 5,

    loc_txt = {
        name = 'DNA Strand',
        text = {
            'Combine exactly {C:attention}2{} selected cards',
            'into a {C:attention}Jogress Card{}',
            '{C:inactive}The leftmost selected card remains{}'
        }
    },

    loc_vars = function(
        self,
        info_queue,
        card
    )
        local center =
            G.P_CENTERS[
                'm_'
                .. BM.PREFIX
                .. '_jogress'
            ]

        if center then
            info_queue[
                #info_queue + 1
            ] =
                center
        end

        return {}
    end,

    config = {
        max_highlighted = 2
    },

    can_use = function(
        self,
        card
    )
        if not G.hand then
            return false
        end

        local selected =
            G.hand.highlighted or {}

        if #selected == 1 then
            return can_swap_jogress(
                selected[1]
            )
        end

        if #selected == 2 then
            return can_jogress_source(
                selected[1]
            )
            and can_jogress_source(
                selected[2]
            )
        end

        return false
    end,

    use = function(
        self,
        card,
        area,
        copier
    )
        BM.remember_digi_item(
            card
        )

        local targets =
            selected_playing_cards(2)

        if #targets == 1
        and can_swap_jogress(
            targets[1]
        ) then
            local target =
                targets[1]

            if swap_jogress_identities(
                target
            ) then
                card_eval_status_text(
                    target,
                    'extra',
                    nil,
                    nil,
                    nil,
                    {
                        message = 'Swap!',
                        colour = G.C.PURPLE
                    }
                )
            end

            if G.hand then
                G.hand:unhighlight_all()
            end

            return
        end

        if #targets ~= 2 then
            return
        end

        table.sort(
            targets,
            function(a, b)
                local ax =
                    a.T
                    and a.T.x
                    or 0

                local bx =
                    b.T
                    and b.T.x
                    or 0

                return ax < bx
            end
        )

        local survivor =
            targets[1]

        local consumed =
            targets[2]

        local first =
            BM.native_card_identity(
                survivor
            )

        local second =
            BM.native_card_identity(
                consumed
            )

        if not first
        or not second then
            return
        end

        local jogress_key =
            'm_'
            .. BM.PREFIX
            .. '_jogress'

        BM.animate_enhancement_changes(
            {
                {
                    card = survivor,
                    key = jogress_key,
                    message = 'Jogress!',
                    colour = G.C.PURPLE,
                    after_set = function(target)
                        target.ability.extra =
                            target.ability.extra
                            or {}

                        target.ability.extra
                            .jogress_sources = {
                                {
                                    rank = first.rank,
                                    suit = first.suit
                                },

                                {
                                    rank = second.rank,
                                    suit = second.suit
                                }
                            }
                    end
                },
                {
                    card = consumed
                }
            },
            {
                on_complete = function()
                    if consumed
                    and not consumed.REMOVED then
                        SMODS.destroy_cards(
                            consumed,
                            {
                                delay = 0.15
                            }
                        )
                    end

                    if G.hand then
                        G.hand:unhighlight_all()
                    end
                end
            }
        )
    end,
}


SMODS.Consumable {
    set = 'DigiItem',
    key = 'digimap',
    atlas = 'Consumable',
    pos = {x = 4, y = 3},

    discovered = false,
    unlocked = true,
    cost = 4,

    loc_txt = {
        name = 'DigiMap',
        text = {
            'Enhance up to {C:attention}2{} selected cards',
            'into {C:attention}Signal Cards{}'
        }
    },

    loc_vars = function(
        self,
        info_queue,
        card
    )
        local center =
            G.P_CENTERS[
                'm_'
                .. BM.PREFIX
                .. '_signal'
            ]

        if center then
            info_queue[
                #info_queue + 1
            ] =
                center
        end

        return {}
    end,

    config = {
        max_highlighted = 2
    },

    can_use = function(
        self,
        card
    )
        if not G.hand then
            return false
        end

        local selected =
            #G.hand.highlighted

        return selected >= 1
            and selected <= 2
    end,

    use = function(
        self,
        card,
        area,
        copier
    )
        BM.remember_digi_item(
            card
        )

        local targets =
            selected_playing_cards(2)

        local changes = {}

        for _, playing_card in ipairs(targets) do
            changes[#changes + 1] = {
                card = playing_card,
                key =
                    'm_'
                    .. BM.PREFIX
                    .. '_signal',
                message = 'Signal!',
                colour = G.C.BLUE
            }
        end

        BM.animate_enhancement_changes(
            changes,
            {
                on_complete = function()
                    if G.hand then
                        G.hand:unhighlight_all()
                    end
                end
            }
        )
    end,
}

SMODS.Consumable {
    set = 'DigiItem',

    key = 'leomon_essence',

    atlas = 'Consumable',
    pos = {
        x = 1,
        y = 4
    },

    discovered = false,
    unlocked = true,

    cost = 0,

    loc_txt = {
        name = 'Leomon Essence',

        text = {
            'When you own {C:attention}10{} copies',
            'and have an empty {C:attention}Joker slot{},',
            'consume {C:attention}10{} to create',
            '{C:attention}BanchoLeomon{}',
            '{C:dark_edition}Always Negative{}',
            '{C:inactive}(Currently #1#/10){}'
        }
    },

    loc_vars = function(
        self,
        info_queue,
        card
    )
        if G.P_CENTERS
        and G.P_CENTERS.e_negative then
            info_queue[
                #info_queue + 1
            ] =
                G.P_CENTERS.e_negative
        end

        return {
            vars = {
                BM.count_leomon_essence()
            }
        }
    end,

    in_pool = function(
        self,
        args
    )
        return false
    end,

    can_use = function(
        self,
        card
    )
        return false
    end,

    use = function()
    end,

    add_to_deck = function(self, card)
        if not (card.edition and card.edition.negative) then
            card:set_edition(
                {
                    negative = true
                },
                true,
                true
            )
        end

        BM.try_summon_bancholeomon()
    end,

    update = function(self, card, dt)
        if not card or card.REMOVED or not G.consumeables or card.area ~= G.consumeables then
            return
        end

        if not (card.edition and card.edition.negative) and not card._bm_restoring_negative then

            card._bm_restoring_negative = true

            G.E_MANAGER:add_event(
                Event({
                    trigger = 'after',
                    delay = 0,

                    func = function()
                        if card
                        and not card.REMOVED then
                            card:set_edition(
                                {
                                    negative =
                                        true
                                },
                                true,
                                true
                            )

                            card
                                ._bm_restoring_negative =
                                nil
                        end

                        return true
                    end
                })
            )
        end

        BM.try_summon_bancholeomon()
    end,
}

SMODS.Consumable {
    set = 'DigiItem',
    key = 'app_link',

    atlas = 'Consumable',
    pos = {x = 4, y = 4},

    discovered = false,
    unlocked = true,
    cost = 4,

    loc_txt = {
        name = 'App Link',
        text = {
            'Link the Appmon immediately',
            'to the {C:attention}right{} of the selected Appmon',
            'or turn up to {C:attention}3{} selected cards',
            'into {C:attention}Gold{} or {C:attention}Steel Cards{}'
        }
    },

    loc_vars = function(self, info_queue, card)
        if BM.add_linked_tooltip then
            BM.add_linked_tooltip(info_queue)
        end

        return {}
    end,

    can_use = function(self, card)
        local playing = selected_playing_cards(4)

        if #playing >= 1 and #playing <= 3 then
            return true
        end

        return BM.is_appmon
            and app_link_can_link()
    end,

    use = function(self, card, area, copier)
        BM.remember_digi_item(card)

        local playing = selected_playing_cards(3)

        if #playing > 0 then
            for i, target in ipairs(playing) do
                local enhancement =
                    BM.random_element(
                        {'m_gold', 'm_steel'},
                        'app_link_'
                            .. tostring(target.playing_card or i)
                    )

                target:set_ability(
                    G.P_CENTERS[enhancement],
                    nil,
                    true
                )

                target:juice_up(0.5, 0.5)
            end

            return
        end

        local left = selected_appmon()
        local right = appmon_immediately_right_of(left)

        if not left or not right then
            return
        end

        if BM.can_appmon_combine(left, right) then
            BM.combine_appmon(left, right)
            return
        end

        BM.refill_appmon_uses(left)

        G.jokers:remove_card(right)
        right:start_dissolve()

        BM.rebalance_appmon_loader()
    end
}

SMODS.Consumable {
    set = COMMON_CARD.set,
    key = 'attribute_clipping',
    atlas = 'Consumable',
    pos = {x = 0, y = 5},
    discovered = false,
    unlocked = true,
    cost = 4,
    loc_txt = {
        name = 'Attribute Clipping',
        text = {
            'Give {C:attention}1 selected Digimon{}',
            'an {C:attention}Attribute Clip{} or upgrade it',
            'up to {C:attention}Silver{}'
        }
    },
    can_use = function(self, card)
        local target = selected_clip_target()
        return target and BM.can_upgrade_attribute_clip(target, 3)
    end,
    use = function(self, card, area, copier)
        BM.remember_digi_item(card)
        local target = selected_clip_target()
        BM.upgrade_attribute_clip(target, 3)
        finish_clip_use(target)
    end,
}