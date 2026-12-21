local BM = Balatromon


function BM.mutable_active()
    local back = G.GAME
        and G.GAME.selected_back
        and G.GAME.selected_back.effect
        and G.GAME.selected_back.effect.config

    if back and back.balatromon_mutable then return true end

    local sleeve = G.GAME
        and G.GAME.selected_sleeve
        and G.P_CENTERS
        and G.P_CENTERS[G.GAME.selected_sleeve]

    return sleeve
        and sleeve.config
        and sleeve.config.balatromon_mutable
        or false
end

function BM.mutable_x_count()
    local used = G.GAME and G.GAME.balatromon_mutable_x or {}
    local count = 0

    for _ in pairs(used) do count = count + 1 end

    return count
end

function BM.track_mutable_x(card)
    if not G.GAME or G.GAME.seeded or G.GAME.challenge then return end

    local slug = BM.get_card_slug(card)
    if not slug then return end

    G.GAME.balatromon_mutable_x = G.GAME.balatromon_mutable_x or {}
    if G.GAME.balatromon_mutable_x[slug] then return end

    G.GAME.balatromon_mutable_x[slug] = true

    if check_for_unlock then
        check_for_unlock({type = 'balatromon_mutable_x'})
    end
end

local function mutable_unlock(self, args)
    return args
        and args.type == 'balatromon_mutable_x'
        and BM.mutable_x_count() >= 8
end

local function mutable_locked(self, info_queue, card)
    return {vars = {BM.mutable_x_count(), 8}}
end

local lineage_cache = {}

local function split_targets(value)
    local out = {}

    if type(value) == 'table' then
        for _, target in ipairs(value) do
            local slug = BM.slug(target)

            if slug
            and slug ~= ''
            and slug ~= '-' then
                out[#out + 1] = slug
            end
        end

        return out
    end

    for part in tostring(value or ''):gmatch('[^,]+') do
        local target =
            part:match('^%s*(.-)%s*$')

        local slug =
            BM.slug(target)

        if slug
        and slug ~= ''
        and slug ~= '-' then
            out[#out + 1] = slug
        end
    end

    return out
end

local function get_lineage(root)
    root = BM.slug(root)

    if lineage_cache[root] then
        return lineage_cache[root]
    end

    local found = {}
    local visiting = {}

    local function walk(slug)
        slug = BM.slug(slug)

        if not slug
        or visiting[slug] then
            return
        end

        visiting[slug] = true
        found[slug] = true

        local def =
            BM.joker_defs
            and BM.joker_defs[slug]

        if def then
            for _, target in ipairs(
                split_targets(
                    def.evolves_to
                )
            ) do
                walk(target)
            end
        end
    end

    walk(root)
    for variant, original in pairs(BM.family_variants) do
        if found[original] then found[variant] = true end
    end

    lineage_cache[root] =
        found

    return found
end

local function lineage_progress(root)
    local discovered = 0
    local total = 0

    for slug in pairs(
        get_lineage(root)
    ) do
        local center =
            G.P_CENTERS
            and G.P_CENTERS[
                BM.center_key(slug)
            ]

        if center then
            total = total + 1

            if center.discovered then
                discovered =
                    discovered + 1
            end
        end
    end

    return discovered, total
end

local function half_line_discovered(root)
    local discovered,
        total =
        lineage_progress(root)

    return total > 0
        and discovered
        >= math.ceil(total / 2)
end

local function owned_mega_count()
    local count = 0

    for _, card in ipairs(
        G.jokers
        and G.jokers.cards
        or {}
    ) do
        if BM.is_digimon(card) then
            local slug =
                BM.get_card_slug(card)

            local def =
                slug
                and BM.joker_defs
                and BM.joker_defs[slug]

            if def
            and def.stage == 'Mega' then
                count = count + 1
            end
        end
    end

    return count
end

local function queue_starting_loadout(entries)
    G.E_MANAGER:add_event(
        Event({
            func = function()
                if not G.jokers
                or not G.consumeables then
                    return false
                end

                for _, entry in ipairs(
                    entries
                ) do
                    local args = {}

                    for key, value in pairs(
                        entry
                    ) do
                        if key ~= 'target_area' then
                            args[key] =
                                value
                        end
                    end

                    if entry.target_area
                        == 'jokers' then
                        args.area =
                            G.jokers
                    else
                        args.area =
                            G.consumeables
                    end

                    SMODS.add_card(args)
                end

                return true
            end
        })
    )
end

local function line_locked_loc_vars(root)
    return function(
        self,
        info_queue,
        card
    )
        local discovered,
            total =
            lineage_progress(root)

        return {
            vars = {
                discovered,
                total
            }
        }
    end
end

local function line_check_for_unlock(root)
    return function(
        self,
        args
    )
        return
            half_line_discovered(root)
    end
end

SMODS.Back {
    key = 'digidestined',

    atlas = 'Deck',
    pos = {
        x = 0,
        y = 0
    },

    unlocked = false,
    discovered = true,

    config = {
        hand_size = -1
    },

    loc_txt = {
        name = 'Digidestined Deck',

        text = {
            'Start with a {C:spectral}Golden Digitama{}',
            'and {C:attention}2{} {C:dark_edition}Negative{} {C:attention}Hefty Food{}',
            '{C:red}-1{} hand size'
        },

        unlock = {
            'Own {C:attention}2 Mega{} Digimon',
            'at the same time during a run'
        }
    },

    check_for_unlock =
    function(self, args)
        return
            owned_mega_count()
            >= 2
    end,

    apply =
    function(self, back)
        queue_starting_loadout({
            {
                set = 'DigiItem',

                key =
                    'c_'
                    .. BM.PREFIX
                    .. '_hefty_food',

                edition =
                    'e_negative',

                key_append =
                    'balatromon_digidestined_hefty_1',

                target_area =
                    'consumeables'
            },

            {
                set = 'DigiItem',

                key =
                    'c_'
                    .. BM.PREFIX
                    .. '_hefty_food',

                edition =
                    'e_negative',

                key_append =
                    'balatromon_digidestined_hefty_2',

                target_area =
                    'consumeables'
            },

            {
                set = 'Spectral',

                key =
                    'c_'
                    .. BM.PREFIX
                    .. '_golden_digitama',

                key_append =
                    'balatromon_digidestined_golden_digitama',

                target_area =
                    'consumeables'
            }
        })
    end
}

SMODS.Back {
    key = 'courage',

    atlas = 'Deck',
    pos = {
        x = 1,
        y = 0
    },

    unlocked = false,
    discovered = true,

    config = {
        balatromon_ante_8_boss =
            'cowardice'
    },

    loc_txt = {
        name = 'Courage Deck',

        text = {
            'Start with {C:attention}Tai{} and {C:attention}Koromon{}',
            'Face {C:attention}Cowardice{} on {C:attention}Ante 8{}'
        },

        unlock = {
            'Discover {C:attention}50%{} of the',
            '{C:attention}Botamon Line{}',
            '{C:inactive}(#1#/#2# discovered){}'
        }
    },

    locked_loc_vars =
        line_locked_loc_vars(
            'botamon'
        ),

    check_for_unlock =
        line_check_for_unlock(
            'botamon'
        ),

    apply =
    function(self, back)
        queue_starting_loadout({
            {
                set = 'Tamer',

                key =
                    'c_'
                    .. BM.PREFIX
                    .. '_tai',

                force_stickers  = {'eternal'},

                key_append =
                    'balatromon_courage_tai',

                target_area =
                    'consumeables'
            },

            {
                set = 'Joker',

                key =
                    BM.center_key(
                        'koromon'
                    ),

                key_append =
                    'balatromon_courage_koromon',

                target_area =
                    'jokers'
            }
        })
    end
}

SMODS.Back {
    key = 'friendship',

    atlas = 'Deck',
    pos = {
        x = 2,
        y = 0
    },

    unlocked = false,
    discovered = true,

    config = {
        balatromon_ante_8_boss =
            'hostility'
    },

    loc_txt = {
        name = 'Friendship Deck',

        text = {
            'Start with {C:attention}Matt{} and {C:attention}Tsunomon{}',
            'Face {C:attention}Hostility{} on {C:attention}Ante 8{}'
        },

        unlock = {
            'Discover {C:attention}50%{} of the',
            '{C:attention}Punimon Line{}',
            '{C:inactive}(#1#/#2# discovered){}'
        }
    },

    locked_loc_vars =
        line_locked_loc_vars(
            'punimon'
        ),

    check_for_unlock =
        line_check_for_unlock(
            'punimon'
        ),

    apply =
    function(self, back)
        queue_starting_loadout({
            {
                set = 'Tamer',

                key =
                    'c_'
                    .. BM.PREFIX
                    .. '_matt',

                force_stickers  = {'eternal'},

                key_append =
                    'balatromon_friendship_matt',

                target_area =
                    'consumeables'
            },

            {
                set = 'Joker',

                key =
                    BM.center_key(
                        'tsunomon'
                    ),

                key_append =
                    'balatromon_friendship_tsunomon',

                target_area =
                    'jokers'
            }
        })
    end
}

SMODS.Back {
    key = 'sincerity',

    atlas = 'Deck',
    pos = {
        x = 3,
        y = 0
    },

    unlocked = false,
    discovered = true,

    config = {
        balatromon_ante_8_boss =
            'two_faced'
    },

    loc_txt = {
        name = 'Sincerity Deck',

        text = {
            'Start with {C:attention}Mimi{} and {C:attention}Tanemon{}',
            'Face {C:attention}Two-Faced{} on {C:attention}Ante 8{}'
        },

        unlock = {
            'Discover {C:attention}50%{} of the',
            '{C:attention}Yuramon Line{}',
            '{C:inactive}(#1#/#2# discovered){}'
        }
    },

    locked_loc_vars =
        line_locked_loc_vars(
            'yuramon'
        ),

    check_for_unlock =
        line_check_for_unlock(
            'yuramon'
        ),

    apply =
    function(self, back)
        queue_starting_loadout({
            {
                set = 'Tamer',

                key =
                    'c_'
                    .. BM.PREFIX
                    .. '_mimi',

                force_stickers  = {'eternal'},

                key_append =
                    'balatromon_sincerity_mimi',

                target_area =
                    'consumeables'
            },

            {
                set = 'Joker',

                key =
                    BM.center_key(
                        'tanemon'
                    ),

                key_append =
                    'balatromon_sincerity_tanemon',

                target_area =
                    'jokers'
            }
        })
    end
}


local base_rna = {
    b_red = true,
    b_blue = true,
    b_green = true,
    b_yellow = true,
    b_challenge = true
}

local function rna_name(center)
    if not center then return 'Random Deck' end
    return localize({type = 'name_text', set = 'Back', key = center.key}) or center.name or center.key
end

local function rna_pool()
    local pool = {}
    local rna = 'b_' .. BM.PREFIX .. '_rna'
    for _, center in ipairs(G.P_CENTER_POOLS.Back or {}) do
        if center.key and center.key ~= rna and not base_rna[center.key] then
            pool[#pool + 1] = center
        end
    end
    table.sort(pool, function(a, b) return a.key < b.key end)
    return pool
end

local function rna_center()
    local key = G.GAME and G.GAME.balatromon_rna_back
    return key and G.P_CENTERS[key] or nil
end

local function rna_pick()
    local center = rna_center()
    if center then return center end

    local pool = rna_pool()
    if #pool == 0 then return nil end

    center = pseudorandom_element(pool, pseudoseed('balatromon_rna_deck', BM.rna_seed))
    G.GAME.balatromon_rna_back = center.key
    return center
end

local function rna_back()
    local center = rna_center()
    return center and Back(center) or nil
end

local function rna_apply()
    local center = rna_pick()
    if not center then return end

    Back(center):apply_to_run()

    G.E_MANAGER:add_event(Event({
        trigger = 'after',
        delay = 0.6,
        blockable = false,
        func = function()
            if not G.deck then return false end
            attention_text({
                text = 'RNA: Black + ' .. rna_name(center),
                scale = 0.7,
                hold = 1.5,
                align = 'cm',
                major = G.deck,
                offset = {x = 0, y = -1.2}
            })
            return true
        end
    }))
end

local function rna_unlock(self, args)
    return args and args.type == 'win_stake' and get_deck_win_stake('b_black') >= 6
end

local function rna_loc_vars(self, info_queue, card)
    local center = G.STAGE == G.STAGES.RUN and rna_center() or nil
    return {vars = {rna_name(center)}}
end


SMODS.Back {
    key = 'mutable',

    atlas = 'Deck',
    pos = {
        x = 4,
        y = 0
    },

    unlocked = false,
    discovered = true,

    config = {
        balatromon_mutable = true,
        vouchers = {
            'v_overstock_norm',
            'v_magic_trick'
        }
    },

    loc_txt = {
        name = 'Mutable Deck',

        text = {
            'Booster Packs can contain ',
            '{C:attention}any type{} of card',
            'All Digimon can appear in the shop',
            'regardless of {C:attention}stage{} or {C:attention}rarity{}',
            'Start with {C:attention}Overstock{} and {C:attention}Magic Trick{}'
        },

        unlock = {
            'Use an {C:attention}X-Antibody{} on',
            '{C:attention}8 different Digimon{} in one run',
            '{C:inactive}(#1#/#2#){}'
        }
    },

    locked_loc_vars = mutable_locked,
    check_for_unlock = mutable_unlock
}

SMODS.Back {
    key = 'rna',
    atlas = 'Deck',
    pos = {x = 5, y = 0},
    unlocked = false,
    discovered = true,
    config = {
        hands = -1,
        joker_slot = 1,
        balatromon_rna = true
    },
    loc_txt = {
        name = 'RNA Deck',
        text = {
            '{C:attention}+1{} Joker slot, {C:red}-1{} hand every round',
            'Also gains the effect of a seeded random',
            '{C:attention}non-base Deck{}',
            '{C:inactive}Chosen: #1#{}'
        },
        unlock = {
            'Win with the {C:attention}Black Deck{}',
            'on {C:purple}Purple Stake{} or higher'
        }
    },
    loc_vars = rna_loc_vars,
    check_for_unlock = rna_unlock,
    apply = function(self, back)
        rna_apply()
    end,
    calculate = function(self, back, context)
        local center = rna_center()
        if not center then return end

        if center.key == 'b_plasma'
        and (context.final_scoring_step or context.context == 'final_scoring_step') then
            return {balance = true}
        end

        if center.key == 'b_anaglyph' and context.context == 'eval' then
            return Back(center):trigger_effect(context)
        end

        if center.calculate then
            return center:calculate(rna_back(), context)
        end
    end,
    calc_dollar_bonus = function(self, back)
        local center = rna_center()
        local other = center and rna_back()
        if center and other and center.calc_dollar_bonus then
            return center:calc_dollar_bonus(other)
        end
    end
}

if get_new_boss
and not BM._custom_deck_boss_wrapped then
    BM._custom_deck_boss_wrapped =
        true

    local old_get_new_boss =
        get_new_boss

    get_new_boss =
    function(...)
        local blind_type =
            select(
                1,
                ...
            )

        if blind_type ~= nil
        and tostring(
            blind_type
        ):lower() ~= 'boss' then
            return
                old_get_new_boss(...)
        end

        local config =
            G.GAME
            and G.GAME.selected_back
            and G.GAME.selected_back.effect
            and G.GAME.selected_back.effect.config

        local forced =
            config
            and config.balatromon_ante_8_boss

        if forced
        and G.GAME
        and G.GAME.round_resets
        and G.GAME.round_resets.ante == 8 then
            local key =
                'bl_'
                .. BM.PREFIX
                .. '_'
                .. forced

            if G.P_BLINDS
            and G.P_BLINDS[key] then
                if SMODS.add_boss_to_used_table then
                    SMODS.add_boss_to_used_table(
                        key,
                        'boss'
                    )

                elseif G.GAME.bosses_used then
                    if type(
                        G.GAME.bosses_used.boss
                    ) == 'table' then

                        G.GAME.bosses_used
                            .boss[key] =
                            (
                                G.GAME.bosses_used
                                    .boss[key]
                                or 0
                            )
                            + 1

                    else
                        G.GAME.bosses_used[key] =
                            (
                                G.GAME.bosses_used[key]
                                or 0
                            )
                            + 1
                    end
                end

                return key
            end
        end

        return
            old_get_new_boss(...)
    end
end

if end_round and not BM._crest_deck_ante7_boss_tag_wrapped then
    BM._crest_deck_ante7_boss_tag_wrapped = true

    local old_end_round = end_round

    end_round = function(...)
        local give_boss_tag = false

        if G.GAME
        and G.GAME.round_resets
        and G.GAME.round_resets.ante == 7
        and G.GAME.blind
        and G.GAME.blind.boss then

            local config =
                G.GAME.selected_back
                and G.GAME.selected_back.effect
                and G.GAME.selected_back.effect.config

            if config
            and config.balatromon_ante_8_boss then
                give_boss_tag = true
            end
        end

        if give_boss_tag then
            add_tag(Tag('tag_boss'))
        end

        return old_end_round(...)
    end
end