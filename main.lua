Balatromon = Balatromon or {}
local BM = Balatromon
BM.MOD_ID = 'Balatromon'
BM.PREFIX = 'DigiMeel'
BM.MOD = BM.MOD or SMODS.current_mod

BM.big = function(n) return to_big and to_big(n) or n end
BM.floor = function(n)
    if type(n) == 'number' then return math.floor(n) end
    if type(n) == 'table' and n.floor then return n:floor() end
    return n
end
BM.cash_mult = function(step)
    local n = BM.floor(BM.big(G.GAME and G.GAME.dollars or 0) / BM.big(step))
    return n >= BM.big(1) and n or BM.big(1)
end

SMODS.current_mod.optional_features = function()
    return {
        retrigger_joker = true,
        post_trigger = true,
        cardareas = {
            discard = true,
            deck = true,
        },
    }
end

SMODS.Atlas {
    key = 'Joker',
    path = 'DigiMeel_Joker.png',
    px = 71,
    py = 95,
}

SMODS.Atlas {
    key = 'Joker_2nd',
    path = 'DigiMeel_Joker_2nd.png',
    px = 71,
    py = 95,
}

SMODS.Atlas {
    key = 'JokerWord',
    path = 'DigiMeel_JokerText.png',
    px = 70,
    py = 94,
}

SMODS.Atlas {
    key = 'Consumable',
    path = 'DigiMeel_Consumable.png',
    px = 71,
    py = 95,
}

SMODS.Atlas {
    key = 'Appmon',
    path = 'DigiMeel_Appmon.png',
    px = 71,
    py = 95,
}

SMODS.Atlas {
    key = 'Enhancement',
    path = 'DigiMeel_Enhancement.png',
    px = 71,
    py = 95,
}

SMODS.Atlas {
    key = 'Seal',
    path = 'DigiMeel_Seal.png',
    px = 71,
    py = 95,
}

SMODS.Atlas {
    key = 'Clipping',
    path = 'DigiMeel_Clipping.png',
    px = 71,
    py = 95,
}

SMODS.Atlas {
    key = 'Tag',
    path = 'DigiMeel_Tag.png',
    px = 34,
    py = 34,
}

SMODS.Atlas {
    key = 'Voucher',
    path = 'DigiMeel_Voucher.png',
    px = 71,
    py = 95
}

SMODS.Atlas{
    key = 'Booster',
    path = 'DigiMeel_Booster.png',
    px = 71,
    py = 95
}

SMODS.Atlas {
    key = 'balatro',
    path = 'Balatromon_Title.png',
    px = 389,
    py = 216,
    prefix_config = {
        key = false
    }
}

SMODS.Atlas {
    key = 'XDigimon',
    path = 'DigiMeel_Xanti.png',
    px = 71,
    py = 95
}

SMODS.Atlas {
    key = 'Tamer',
    path = 'DigiMeel_Tamer.png',
    px = 71,
    py = 95
}

SMODS.Atlas {
    key = 'Deck',
    path = 'DigiMeel_Deck.png',
    px = 71,
    py = 95
}

SMODS.Atlas {
    key = 'Undiscovered',
    path = 'DigiMeel_Undiscovered.png',
    px = 71,
    py = 95
}

SMODS.Atlas {
    key = 'InheritStack',
    path = 'DigiMeel_InheritStack.png',
    px = 71,
    py = 114
}

local joker_word_pos = {
    Fresh = 0,
    Digitama = 0,
    ['In-Training'] = 0,
    Rookie = 1,
    Champion = 2,
    Rare = 2,
    Ultimate = 3,
    Mega = 4,
    Beyond = 5,
}

local function clear_joker_word(card)
    if not card.children or not card.children.bm_joker_word then return end
    local sprite = card.children.bm_joker_word
    if sprite.remove then sprite:remove() end
    card.children.bm_joker_word = nil
end

local function ensure_joker_word(card)
    if not BM.is_digimon(card) or not card.children or not card.children.center then
        clear_joker_word(card)
        return nil
    end
    local x = joker_word_pos[BM.get_stage(card)]
    if x == nil then
        clear_joker_word(card)
        return nil
    end
    local sprite = card.children.bm_joker_word
    if not sprite then
        sprite = SMODS.create_sprite(card.T.x, card.T.y, card.T.w, card.T.h, BM.PREFIX .. '_JokerWord', {x = x, y = 0})
        sprite.states.hover.can = false
        sprite.states.click.can = false
        sprite.states.drag.can = false
        sprite.states.collide.can = false
        sprite.custom_draw = true
        sprite:set_role({major = card, role_type = 'Glued', draw_major = card})
        card.children.bm_joker_word = sprite
    elseif sprite.sprite_pos and sprite.sprite_pos.x ~= x then
        sprite:set_sprite_pos({x = x, y = 0})
    end
    sprite.custom_draw = true
    return sprite
end

local function clear_inherit_stack(card)
    if not card.children or not card.children.bm_inherit_stack then return end
    local sprite = card.children.bm_inherit_stack
    if sprite.remove then sprite:remove() end
    card.children.bm_inherit_stack = nil
end

local function ensure_inherit_stack(card)
    if not BM.is_digimon(card) or not card.children or not card.children.center then
        clear_inherit_stack(card)
        return nil
    end
    local inherited = BM.get_inherited(card)
    if #inherited == 0 then
        clear_inherit_stack(card)
        return nil
    end
    local x = #inherited == 1 and 0 or #inherited == 2 and 1 or 2
    local atlas = card.config.center.atlas
    local y = (atlas == BM.PREFIX .. '_Joker_2nd' or atlas == 'Joker_2nd') and 1 or 0
    local sprite = card.children.bm_inherit_stack
    if not sprite then
        sprite = SMODS.create_sprite(card.T.x, card.T.y, card.T.w, card.T.h * 103 / 95, BM.PREFIX .. '_InheritStack', {x = x, y = y})
        sprite.states.hover.can = false
        sprite.states.click.can = false
        sprite.states.drag.can = false
        sprite.states.collide.can = false
        sprite.custom_draw = true
        sprite:set_role({major = card, role_type = 'Glued', draw_major = card})
        card.children.bm_inherit_stack = sprite
    elseif sprite.sprite_pos and (sprite.sprite_pos.x ~= x or sprite.sprite_pos.y ~= y) then
        sprite:set_sprite_pos({x = x, y = y})
    end
    sprite.custom_draw = true
    return sprite
end

local function draw_inherit_stack(card)
    local sprite = ensure_inherit_stack(card)
    if not sprite then return end
    sprite:draw_shader('dissolve', nil, nil, nil, card.children.center)
end

SMODS.DrawStep {
    key = 'inherit_stack',
    order = -15,
    conditions = {vortex = false, facing = 'front'},
    func = function(card)
        draw_inherit_stack(card)
    end
}

local function draw_joker_word(card)
    local sprite = ensure_joker_word(card)
    if not sprite then return end
    sprite:glue_to_major(card)
    sprite:draw_shader('dissolve')
    sprite:draw_shader('voucher', nil, card.ARGS.send_to_shader)
end

SMODS.DrawStep {
    key = 'joker_word',
    order = 35,
    conditions = {vortex = false, facing = 'front'},
    func = function(card)
        draw_joker_word(card)
    end
}

Balatromon.EXPERIMENTAL_BUILD = false
Balatromon.SNAPSHOT_BUILD = false
Balatromon.LATEST_RELEASE_URL = 'https://github.com/ChubbyMeel/Balatromon/releases/latest'

G.FUNCS.balatromon_open_latest_release = function()
    love.system.openURL(Balatromon.LATEST_RELEASE_URL)
end

G.FUNCS.balatromon_close_experimental_notice = function()
    G.FUNCS.exit_overlay_menu()
end

local function balatromon_experimental_notice()
    G.FUNCS.overlay_menu({
        definition = create_UIBox_generic_options({
            back_func = 'balatromon_close_experimental_notice',
            contents = {
                {
                    n = G.UIT.R,
                    config = {
                        align = 'cm',
                        padding = 0.15
                    },
                    nodes = {
                        {
                            n = G.UIT.T,
                            config = {
                                text = Balatromon.SNAPSHOT_BUILD and 'Snapshot Balatromon Build' or 'Experimental Balatromon Build',
                                scale = 0.6,
                                colour = G.C.RED
                            }
                        }
                    }
                },

                {
                    n = G.UIT.R,
                    config = {
                        align = 'cm',
                        padding = 0.1
                    },
                    nodes = {
                        {
                            n = G.UIT.T,
                            config = {
                                text = Balatromon.SNAPSHOT_BUILD and 'You are playing a snapshot build of Balatromon.' or 'You are playing a development branch of Balatromon.',
                                scale = 0.4,
                                colour = G.C.WHITE
                            }
                        }
                    }
                },

                {
                    n = G.UIT.R,
                    config = {
                        align = 'cm',
                        padding = 0.05
                    },
                    nodes = {
                        {
                            n = G.UIT.T,
                            config = {
                                text = 'This version may contain experimental features,',
                                scale = 0.35,
                                colour = G.C.UI.TEXT_LIGHT
                            }
                        }
                    }
                },

                {
                    n = G.UIT.R,
                    config = {
                        align = 'cm',
                        padding = 0.05
                    },
                    nodes = {
                        {
                            n = G.UIT.T,
                            config = {
                                text = 'unfinished content, bugs, or save incompatibilities.',
                                scale = 0.35,
                                colour = G.C.UI.TEXT_LIGHT
                            }
                        }
                    }
                },

                {
                    n = G.UIT.R,
                    config = {
                        align = 'cm',
                        padding = 0.1
                    },
                    nodes = {
                        {
                            n = G.UIT.T,
                            config = {
                                text = 'For normal play, the latest stable release is recommended.',
                                scale = 0.38,
                                colour = G.C.YELLOW
                            }
                        }
                    }
                },

                {
                    n = G.UIT.R,
                    config = {
                        align = 'cm',
                        padding = 0.15
                    },
                    nodes = {
                        UIBox_button({
                            label = {'Latest Release'},
                            button = 'balatromon_open_latest_release',
                            colour = G.C.GREEN,
                            minw = 4
                        }),

                        UIBox_button({
                            label = {'Continue Anyway'},
                            button = 'balatromon_close_experimental_notice',
                            colour = G.C.RED,
                            minw = 4
                        })
                    }
                }
            }
        })
    })
end

SMODS.current_mod.menu_cards = function()
    return {
        remove_original = true,

        {
            key = BM.center_key('botamon')
        },

        func = function()
            if not G.title_top
            or not G.title_top.cards
            or not G.title_top.cards[1] then
                return
            end

            local card = G.title_top.cards[1]

            card.T.w = G.CARD_W * 0.83
            card.T.h = G.CARD_H * 0.83

            card.VT.w = card.T.w
            card.VT.h = card.T.h
        end
    }
end

G.C.BALATROMON_SPLASH_RED = HEX('B7475D')
G.C.BALATROMON_SPLASH_BLUE = HEX('35566C')

local function apply_balatromon_main_menu()
    if G.SPLASH_BACK then
        G.SPLASH_BACK:define_draw_steps({
            {
                shader = 'splash',
                send = {
                    {
                        name = 'time',
                        ref_table = G.TIMERS,
                        ref_value = 'REAL_SHADER'
                    },
                    {
                        name = 'vort_speed',
                        val = 0.4
                    },
                    {
                        name = 'colour_1',
                        ref_table = G.C,
                        ref_value = 'BALATROMON_SPLASH_RED'
                    },
                    {
                        name = 'colour_2',
                        ref_table = G.C,
                        ref_value = 'BALATROMON_SPLASH_BLUE'
                    },
                    {
                        name = 'mid_flash',
                        val = 0
                    },
                }
            }
        })
    end

    if (Balatromon.EXPERIMENTAL_BUILD or Balatromon.SNAPSHOT_BUILD)
        and not Balatromon._experimental_notice_shown then

        Balatromon._experimental_notice_shown = true

        G.E_MANAGER:add_event(Event({
            trigger = 'after',
            delay = 0.5,
            blocking = false,
            func = function()

                if G.STAGE == G.STAGES.MAIN_MENU
                    and not G.OVERLAY_MENU then

                    balatromon_experimental_notice()
                end

                return true
            end
        }))
    end
end

SMODS.Sound {
    key = 'music_menu',
    path = 'butterfly8.ogg',
    pitch = 1,
    volume = 0.6,

    select_music_track = function(self)
        if G.STAGE == G.STAGES.MAIN_MENU then
            return 100
        end
    end
}

local function load_lua_folder(folder)
    local files = NFS.getDirectoryItems(BM.MOD.path .. folder)
    table.sort(files)

    for _, file in ipairs(files) do
        if file:sub(-4) == '.lua' then
            assert(SMODS.load_file(folder .. '/' .. file))()
        end
    end
end

assert(SMODS.load_file('src/core/modes.lua'))()
assert(SMODS.load_file('src/core/core.lua'))()
assert(SMODS.load_file('src/core/attributes.lua'))()
assert(SMODS.load_file('src/core/target_hints.lua'))()
assert(SMODS.load_file('src/digimon/tired.lua'))()
assert(SMODS.load_file('src/compat/element_compat.lua'))()
assert(SMODS.load_file('src/core/rarities.lua'))()
assert(SMODS.load_file('src/digimon/evolution.lua'))()
assert(SMODS.load_file('src/digimon/evolution_2.lua'))()
assert(SMODS.load_file('src/digimon/progress.lua'))()
assert(SMODS.load_file('src/digimon/inheritance.lua'))()
assert(SMODS.load_file('src/items/digi_items.lua'))()
assert(SMODS.load_file('src/digimon/effects.lua'))()
assert(SMODS.load_file('src/digimon/effects_2.lua'))()
assert(SMODS.load_file('src/digimon/inherit.lua'))()
assert(SMODS.load_file('src/digimon/inherit_2.lua'))()
assert(SMODS.load_file('src/gameplay/poker_hands.lua'))()
assert(SMODS.load_file('src/digimon/royal_knights.lua'))()
assert(SMODS.load_file('src/digimon/d_brigade.lua'))()
assert(SMODS.load_file('src/digimon/jokers.lua'))()
load_lua_folder('src/digimon/set_one')
load_lua_folder('src/digimon/set_two')
assert(SMODS.load_file('src/digimon/attributes.lua'))()
assert(SMODS.load_file('src/appmon/appmon.lua'))()
assert(SMODS.load_file('src/appmon/appmon_effect.lua'))()
assert(SMODS.load_file('src/items/boosters.lua'))()
assert(SMODS.load_file('src/items/tarot_revisions.lua'))()
assert(SMODS.load_file('src/items/playing_attributes.lua'))()
assert(SMODS.load_file('src/gameplay/shop.lua'))()
assert(SMODS.load_file('src/items/enhancements.lua'))()
assert(SMODS.load_file('src/items/seals.lua'))()
assert(SMODS.load_file('src/gameplay/tags.lua'))()
assert(SMODS.load_file('src/gameplay/vouchers.lua'))()
assert(SMODS.load_file('src/ui/collections.lua'))()
assert(SMODS.load_file('src/items/editions.lua'))()
assert(SMODS.load_file('src/items/stickers.lua'))()
assert(SMODS.load_file('src/items/tamers.lua'))()
assert(SMODS.load_file('src/ui/evolution_map.lua'))()
assert(SMODS.load_file('src/x_antibody/x_antibody.lua'))()
assert(SMODS.load_file('src/x_antibody/x_collection.lua'))()
assert(SMODS.load_file('src/core/clippings.lua'))()
assert(SMODS.load_file('src/core/artist_badges.lua'))()
assert(SMODS.load_file('src/items/vanilla_patches.lua'))()
assert(SMODS.load_file('src/gameplay/boss_blinds.lua'))()
assert(SMODS.load_file('src/gameplay/decks.lua'))()
assert(SMODS.load_file("ui.lua"))()
assert(SMODS.load_file('src/system/profile_mode.lua'))()
assert(SMODS.load_file('src/system/optimiser.lua'))()
assert(SMODS.load_file('src/system/music.lua'))()

BM.install_playing_attribute_tooltips()
BM.install_attribute_badges()

assert(SMODS.load_file('src/compat/pokermon_compat.lua'))()
assert(SMODS.load_file('src/compat/multiplayer_compat.lua'))()
assert(SMODS.load_file('src/compat/sleeves_compat.lua'))()
assert(SMODS.load_file('src/compat/jokerdisplay_compat.lua'))()
assert(SMODS.load_file('src/helpers/retrigger_hooks.lua'))()
assert(SMODS.load_file('src/ui/deckskins.lua'))()
assert(SMODS.load_file('src/ui/digivolution_tooltips.lua'))()
BM.install_inherited_effects()

SMODS.current_mod.custom_collection_tabs = function(...)
    local tabs = {}

    if BM.add_vanilla_collection_tab then
        BM.add_vanilla_collection_tab(tabs, ...)
    end

    if BM.add_x_antibody_collection_tab then
        BM.add_x_antibody_collection_tab(tabs, ...)
    end

    if BM.add_playing_attribute_collection_tab then
        BM.add_playing_attribute_collection_tab(tabs, ...)
    end

    return tabs
end

SMODS.current_mod.process_loc_text = function(self)
    if BM.install_playing_attribute_localization then
        BM.install_playing_attribute_localization()
    end

    if BM.install_attribute_clip_localization then
        BM.install_attribute_clip_localization()
    end

    if BM.install_appmon_localization then
        BM.install_appmon_localization()
    end

    if BM.install_x_antibody_localization then
        BM.install_x_antibody_localization()
    end

    local pokermon_compat = BM.pokermon_compat
    if pokermon_compat and pokermon_compat.install_localization then
        pokermon_compat.install_localization()
    end

    if BM.install_digivolution_localization then
        BM.install_digivolution_localization()
    end

    BM.install_inherited_localization()
end

SMODS.current_mod.calculate = function(self, context)
    BM.calculate_attribute_clip_context(context)
    local result = BM.calculate_playing_attribute_context and BM.calculate_playing_attribute_context(context)

    if BM.calculate_evolution_tag then
        result = BM.calculate_evolution_tag(context)
    end

    if BM.calculate_hackmon then
        local hackmon_result = BM.calculate_hackmon(context)
        if hackmon_result then
            result = hackmon_result
        end
    end

    local pokermon_compat = BM.pokermon_compat
    if pokermon_compat and pokermon_compat.calculate then
        pokermon_compat.calculate(context)
    end

    return result
end

local balatromon_main_menu = Game.main_menu

function Game:main_menu(change_context)
    local result = balatromon_main_menu(self, change_context)

    apply_balatromon_main_menu()

    if BM.open_pending_profile_mode_picker then
        BM.open_pending_profile_mode_picker()
    end

    return result
end

local balatromon_start_run = Game.start_run

Game.start_run = function(self, args)
    local multiplayer_compat = BM.multiplayer_compat
    if multiplayer_compat
    and multiplayer_compat.is_active
    and multiplayer_compat.is_active()
    and multiplayer_compat.reset_transients then
        multiplayer_compat.reset_transients()
    end

    if BM.reset_hackmon_run_state then
        BM.reset_hackmon_run_state()
    end

    if BM.prepare_appmon_run then
        args = BM.prepare_appmon_run(args)
    end

    args = args or {}
    local loading_save = args.savetext ~= nil
    local back = self.GAME.viewed_back or self.GAME.selected_back
    local key = back and (back.effect and back.effect.center.key or back.key)
    local old_seed

    if not loading_save and key == 'b_' .. BM.PREFIX .. '_rna' then
        local tutorial = not (G.SETTINGS.tutorial_complete or G.SETTINGS.tutorial_progress.completed_parts['big_blind'])
        local seed = args.seed or (tutorial and 'TUTORIAL')
        if not seed then
            local stake = self.GAME.stake
            self.GAME.stake = args.stake or stake or 1
            seed = generate_starting_seed()
            self.GAME.stake = stake
        end
        BM.rna_seed = seed
        if not args.seed then
            old_seed = generate_starting_seed
            generate_starting_seed = function() return seed end
        end
    end

    local result = balatromon_start_run(self, args)
    if old_seed then generate_starting_seed = old_seed end
    BM.rna_seed = nil

    if not loading_save and self.GAME.balatromon_rna_back then
        local center = G.P_CENTERS[self.GAME.balatromon_rna_back]
        local config = self.GAME.selected_back.effect.config
        for k, v in pairs(center.config or {}) do
            if config[k] == nil then
                config[k] = type(v) == 'table' and copy_table(v) or v
            end
        end
    end

    if BM.apply_run_mode then
        BM.apply_run_mode(loading_save)
    end

    if BM.finish_appmon_run then
        BM.finish_appmon_run()
    end

    return result
end

local balatromon_load_card = Card.load

Card.load = function(self, ...)
    local result = balatromon_load_card(self, ...)
    if BM.is_digimon(self) and not BM.is_natural_x(self) and BM.has_x_antibody(self) then
        BM.set_x_antibody_sprite(self)
    end
    return result
end

local balatromon_use_consumeable = Card.use_consumeable

Card.use_consumeable = function(self, ...)
    if BM.track_perorimon_consumable then
        BM.track_perorimon_consumable(self)
    end

    if BM.track_last_tarot then
        BM.track_last_tarot(self)
    end

    local result = balatromon_use_consumeable(self, ...)
    if G.GAME and self.config.center.key == 'c_' .. BM.PREFIX .. '_x_antibody' then
        G.GAME.balatromon_x_used = (G.GAME.balatromon_x_used or 0) + 1
    end
    return result
end

local balatromon_emplace = CardArea.emplace
function CardArea:emplace(card, ...)
    local result = balatromon_emplace(self, card, ...)
    BM.on_x_antibody_seen(self, card)
    if (G.shop_booster and self == G.shop_booster and (BM.digital_pack_size(card.config.center.key) or BM.booster_kind(card) == 'Arcana' or BM.booster_kind(card) == 'Celestial')) or (G.shop_jokers and self == G.shop_jokers and BM.is_food_card(card)) then card:set_cost() end
    return result
end

local balatromon_set_cost = Card.set_cost

Card.set_cost = function(self, ...)
    local result = balatromon_set_cost(self, ...)

    BM.apply_attribute_clip_cost(self)

    if BM.apply_polarbearmon_shop_cost then
        BM.apply_polarbearmon_shop_cost(self)
    end

    if BM.apply_redvegiemon_shop_cost then
        BM.apply_redvegiemon_shop_cost(self)
    end

    BM.inherited_shop_cost(self)
    BM.apply_sunflowmon_shop_cost(self)

    return result
end

local balatromon_buy_from_shop = G.FUNCS.buy_from_shop

G.FUNCS.buy_from_shop = function(e, ...)
    local card = e
        and e.config
        and e.config.ref_table

    local sort_id = card and card.sort_id or 0
    local bought_digimon = card
        and BM.is_digimon(card)
        and not BM.is_appmon(card)

    local result

    if BM.buy_appmon_from_shop then
        result = BM.buy_appmon_from_shop(
            balatromon_buy_from_shop,
            e,
            ...
        )
    else
        result = balatromon_buy_from_shop(e, ...)
    end

    if BM.apply_food_stamp_after_buy then
        BM.apply_food_stamp_after_buy(
            card,
            sort_id,
            bought_digimon
        )
    end

    return result
end

local balatromon_debuff_card = Blind.debuff_card

Blind.debuff_card = function(self, card, ...)
    local target = BM._boss_debuff_target
    BM._boss_debuff_target = card
    local result = balatromon_debuff_card(self, card, ...)
    BM._boss_debuff_target = target
    return result
end

local balatromon_set_blind = Blind.set_blind

Blind.set_blind = function(self, ...)
    local round = G.GAME.current_round
    round.balatromon_signal_draw = nil
    round.balatromon_network_draw = nil
    return balatromon_set_blind(self, ...)
end

local balatromon_draw_card_from = CardArea.draw_card_from

CardArea.draw_card_from = function(self, area, ...)
    local drawn = balatromon_draw_card_from(self, area, ...)
    if drawn and self == G.hand and area == G.deck and (G.STATE == G.STATES.DRAW_TO_HAND or G.STATE == G.STATES.SELECTING_HAND) then
        local card = self.cards[#self.cards]
        if BM.get_playing_attribute(card) then BM.attribute_draw() end
    end
    return drawn
end

local balatromon_drawn_to_hand = Blind.drawn_to_hand

Blind.drawn_to_hand = function(self, ...)
    local active = BM._boss_debuffing
    BM._boss_debuffing = self.boss and not self.disabled
    local result = balatromon_drawn_to_hand(self, ...)
    BM._boss_debuffing = active
    return result
end

local balatromon_set_debuff = Card.set_debuff

Card.set_debuff = function(self, value, ...)
    if value and (BM._boss_debuff_target == self or BM._boss_debuffing) and BM.prevent_boss_debuff and BM.prevent_boss_debuff(self) then
        if self.debuff then return balatromon_set_debuff(self, false, ...) end
        return
    end
    return balatromon_set_debuff(self, value, ...)
end

local balatromon_smods_debuff_card = SMODS.debuff_card

SMODS.debuff_card = function(card, value, source, ...)
    if value and source == 'balatromon_yggdrasil' and BM.prevent_boss_debuff and BM.prevent_boss_debuff(card) then return end
    return balatromon_smods_debuff_card(card, value, source, ...)
end

