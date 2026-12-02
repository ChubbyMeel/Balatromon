local BM = Balatromon

BM.meat_farm_price = 1
BM.meat_farm_increase = 1
BM.meat_farm_step = 2

local foods = {'food', 'hefty_food', 'frozen_meal', 'spicy_buffet'}

local function farm()
    local f = G.GAME.balatromon_meat_farm
    if not f then
        f = {price = BM.meat_farm_price, streak = 0, round = G.GAME.round}
        G.GAME.balatromon_meat_farm = f
    end
    if f.round ~= G.GAME.round then
        if f.planted then
            f.food = BM.random_element(foods, 'balatromon_meat_farm')
        else
            f.streak = 0
        end
        f.planted = nil
        f.round = G.GAME.round
    end
    return f
end

local function can_plant(f)
    return not f.planted and not f.food and BM.big(G.GAME.dollars) - BM.big(G.GAME.bankrupt_at or 0) >= BM.big(f.price)
end

local function can_harvest()
    return #G.consumeables.cards + (G.GAME.consumeable_buffer or 0) < G.consumeables.config.card_limit
end

local seed_key = 'c_' .. BM.PREFIX .. '_meat_seed'
local planted_key = 'c_' .. BM.PREFIX .. '_planted_seed'

SMODS.Atlas {key = 'Seed', path = 'DigiMeel_Seed.png', px = 71, py = 95}

SMODS.ConsumableType {
    key = 'MeatSeed', primary_colour = G.C.GREEN, secondary_colour = G.C.GREEN,
    loc_txt = {name = 'Seed', collection = 'Seed'},
    collection_rows = {1}, shop_rate = 0, no_collection = true
}

SMODS.Consumable {
    set = 'MeatSeed', key = 'meat_seed', atlas = 'Seed', pos = {x = 0, y = 0},
    soul_atlas = 'Seed', soul_pos = {x = 1, y = 0},
    cost = BM.meat_farm_price, unlocked = true, discovered = true, no_collection = true,
    loc_txt = {name = 'Meat Seed', text = {
        'Purchase to plant this {C:attention}Seed{}',
        'A free random {C:attention}Food{} will',
        'be available in the next shop'
    }},
    in_pool = function() return false end,
    can_use = function() return false end
}

SMODS.Consumable {
    set = 'MeatSeed', key = 'planted_seed', atlas = 'Seed', pos = {x = 0, y = 0},
    soul_atlas = 'Seed', soul_pos = {x = 2, y = 0},
    cost = 0, unlocked = true, discovered = true, no_collection = true,
    loc_txt = {name = 'Planted Seed', text = {
        'A free random {C:attention}Food{} will',
        'be available in the next shop'
    }},
    in_pool = function() return false end,
    can_use = function() return false end
}

local function fill(area, f)
    if #area.cards > 0 then return end
    local key = f.food and 'c_' .. BM.PREFIX .. '_' .. f.food or f.planted and planted_key or seed_key
    local card = Card(area.T.x, area.T.y, G.CARD_W, G.CARD_H, G.P_CARDS.empty, G.P_CENTERS[key], {bypass_discovery_center = true, bypass_discovery_ui = true})
    card.bm_farm = true
    card.cost = key == seed_key and f.price or 0
    area:emplace(card)
    area.config.highlighted_limit = key == planted_key and 0 or 1
    if key == planted_key then return end
    create_shop_card_ui(card, 'Joker', area)
    G.E_MANAGER:add_event(Event {trigger = 'after', delay = 0.43, blocking = false, blockable = false, func = function()
        if not card.REMOVED and card.children.buy_and_use_button then card.children.buy_and_use_button:remove(); card.children.buy_and_use_button = nil end
        return true
    end})
end

local set_cost = Card.set_cost
function Card:set_cost(...)
    local result = set_cost(self, ...)
    if self.bm_farm then self.cost = self.config.center.key == seed_key and farm().price or 0 end
    return result
end

local function can_buy(card, f)
    if card.config.center.key == seed_key then return can_plant(f) end
    if card.config.center.key == planted_key then return false end
    return f.food and can_harvest()
end

local can_buy_shop = G.FUNCS.can_buy
G.FUNCS.can_buy = function(e, ...)
    local card = e.config.ref_table
    if not card or not card.bm_farm then return can_buy_shop(e, ...) end
    local active = can_buy(card, farm())
    e.config.colour = active and G.C.GREEN or G.C.UI.BACKGROUND_INACTIVE
    e.config.button = active and 'buy_from_shop' or nil
end

local can_buy_and_use = G.FUNCS.can_buy_and_use
G.FUNCS.can_buy_and_use = function(e, ...)
    if not e.config.ref_table or not e.config.ref_table.bm_farm then return can_buy_and_use(e, ...) end
    e.config.button = nil
end

local buy_from_shop = G.FUNCS.buy_from_shop
G.FUNCS.buy_from_shop = function(e, ...)
    local card = e.config.ref_table
    if not card or not card.bm_farm then return buy_from_shop(e, ...) end
    if G.STATE ~= G.STATES.SHOP or card.bm_farm_bought or e.config.id == 'buy_and_use' then return end
    local f = farm()
    if not can_buy(card, f) then return end
    local area = card.area
    if f.food then
        card.bm_farm_bought = true
        local result = buy_from_shop(e, ...)
        G.E_MANAGER:add_event(Event {func = function()
            card.bm_farm_bought = nil
            if card.area == G.consumeables then
                card.bm_farm = nil
                f.food = nil
                card:set_cost()
                if not area.REMOVED and G.STATE == G.STATES.SHOP then fill(area, f) end
                save_run()
            end
            return true
        end})
        return result
    end
    ease_dollars(-f.price, true)
    f.price = f.price + BM.meat_farm_increase + BM.meat_farm_step * f.streak
    f.streak = f.streak + 1
    f.planted = true
    card.bm_farm_bought = true
    play_sound('coin1')
    G.E_MANAGER:add_event(Event {func = function()
        if not card.REMOVED then card.opening = true; area:remove_card(card); card:remove() end
        if not area.REMOVED and G.STATE == G.STATES.SHOP then fill(area, f) end
        save_run()
        return true
    end})
end

local function panel(w, h)
    local f = farm()
    local area = CardArea(G.shop_vouchers.T.x, G.shop_vouchers.T.y, w, h, {card_limit = 1, type = 'shop', highlight_limit = 1, card_w = G.CARD_W})
    fill(area, f)
    return {n = G.UIT.C, config = {id = 'bm_meat_farm', align = 'cm', r = 0.2, colour = G.C.L_BLACK, padding = 0.15, emboss = 0.05}, nodes = {
        {n = G.UIT.O, config = {object = area}}
    }}
end

local function shop_row(node)
    local voucher, booster
    for _, child in ipairs(node.nodes or {}) do
        local row, v, b = shop_row(child)
        if row then return row end
        voucher = voucher or v
        booster = booster or b
    end
    if node.n == G.UIT.R and voucher and booster then return node end
    local object = node.config and node.config.object
    return nil, voucher or object == G.shop_vouchers, booster or object == G.shop_booster
end

local shop = G.UIDEF.shop
G.UIDEF.shop = function(...)
    local ui = shop(...)
    local row = shop_row(ui)
    if row then
        local area = G.shop_vouchers
        local width = G.CARD_W * 1.02
        area.T.w = math.max(G.CARD_W * 1.02, area.T.w - width - 0.3 - (row.config.padding or 0.1))
        area.VT.w = area.T.w
        for i, child in ipairs(row.nodes) do
            local _, _, booster = shop_row(child)
            if booster then
                table.insert(row.nodes, i, panel(width, G.CARD_H * 1.05))
                break
            end
        end
    end
    return ui
end
