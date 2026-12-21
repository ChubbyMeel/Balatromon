local BM = Balatromon

BM.d_brigade = {
    bommon = true,
    missimon = true,
    commandramon = true,
    troopmon = true,
    sealsdramon = true,
    hi_commandramon = true,
    cargodramon = true,
    tankdramon = true,
    brigadramon = true,
    darkdramon = true,
    chaosmon = true
}

BM.D_BRIGADE_BADGE_COLOUR = HEX('547B67')

function BM.add_d_brigade_badge(slug, badges)
    if BM.d_brigade[BM.slug(slug)] then badges[#badges + 1] = create_badge('D-Brigade', BM.D_BRIGADE_BADGE_COLOUR, G.C.WHITE, 1) end
end

function BM.is_d_brigade(card)
    return BM.is_digimon(card) and (BM.d_brigade[BM.get_card_slug(card)] == true or card.ability and type(card.ability.extra) == 'table' and card.ability.extra.d_brigade_recruited == true)
end

function BM.count_d_brigade()
    local count = 0
    for _, card in ipairs(G.jokers and G.jokers.cards or {}) do
        if BM.is_d_brigade(card) and not card.REMOVED and not card.getting_sliced then count = count + 1 end
    end
    return count
end

function BM.recruit_d_brigade(card)
    if not BM.is_digimon(card) or BM.is_d_brigade(card) then return false end
    card.ability.extra.d_brigade_recruited = true
    if G.jokers then G.jokers:handle_card_limit() end
    BM.care_animation(card, 'D-Brigade!', BM.D_BRIGADE_BADGE_COLOUR)
    return true
end

function BM.resist_d_brigade_hunger(card)
    if not BM.is_d_brigade(card) then return false end
    for _, joker in ipairs(G.jokers.cards) do
        if BM.is_active_digimon(joker) and not joker.REMOVED and not joker.getting_sliced then
            local protects = BM.get_card_slug(joker) == 'sealsdramon'
            if not protects then
                for _, slug in ipairs(BM.get_inherited(joker)) do
                    if slug == 'sealsdramon' then protects = true; break end
                end
            end
            if protects and SMODS.pseudorandom_probability(joker, 'sealsdramon_hunger_' .. tostring(card.sort_id or 0), 1, 2) then
                BM.care_animation(card, 'Protected!', G.C.GREEN)
                return true
            end
        end
    end
    return false
end

local overlay
SMODS.DrawStep {
    key = 'd_brigade_indicator',
    order = 37,
    conditions = {vortex = false, facing = 'front'},
    func = function(card)
        if not BM.is_d_brigade(card) or not card.children or not card.children.center then return end
        if not overlay then overlay = SMODS.create_sprite(0, 0, G.CARD_W, G.CARD_H, BM.PREFIX .. '_Joker_2nd', {x = 6, y = 7}) end
        local previous = overlay.role.draw_major
        overlay.role.draw_major = card
        overlay:draw_shader('dissolve', nil, nil, nil, card.children.center)
        overlay.role.draw_major = previous
    end
}

local card_h_popup = G.UIDEF.card_h_popup
G.UIDEF.card_h_popup = function(card, ...)
    if not BM.is_d_brigade(card) or BM.d_brigade[BM.get_card_slug(card)] then return card_h_popup(card, ...) end
    local center = card.config.center
    local direct = rawget(center, 'set_badges')
    local old = center.set_badges
    center.set_badges = function(self, target, badges)
        if old then old(self, target, badges) end
        if BM.is_d_brigade(target) then badges[#badges + 1] = create_badge('D-Brigade', BM.D_BRIGADE_BADGE_COLOUR, G.C.WHITE, 1) end
    end
    local result = card_h_popup(card, ...)
    center.set_badges = direct
    return result
end

local function grants_slots(card)
    if not BM.is_active_digimon(card) then return false end
    if BM.get_card_slug(card) == 'missimon' then return true end
    for _, slug in ipairs(BM.get_inherited(card)) do
        if BM.inherited_defs[slug].d_brigade then return true end
    end
    return false
end

function BM.d_brigade_slots_active(incoming)
    if incoming and grants_slots(incoming) then return true end
    for _, card in ipairs(G.jokers and G.jokers.cards or {}) do
        if grants_slots(card) then return true end
    end
    return false
end

local function set_slots(card, enabled)
    local a = card.ability
    local old = a.bm_d_brigade_slots or 0
    local used = (a.extra_slots_used or 0) + old
    local bonus = enabled and math.max(0, 1 + used - (a.card_limit or 0)) or 0
    if old ~= bonus then
        a.extra_slots_used = used - bonus
        a.bm_d_brigade_slots = bonus ~= 0 and bonus or nil
    end
end

local handle_card_limit = CardArea.handle_card_limit
function CardArea:handle_card_limit(...)
    if self == G.jokers then
        local enabled = BM.d_brigade_slots_active()
        for _, card in ipairs(self.cards) do
            if card.ability.bm_d_brigade_slots or BM.is_d_brigade(card) then set_slots(card, enabled and BM.is_d_brigade(card)) end
        end
    end
    return handle_card_limit(self, ...)
end

local emplace = CardArea.emplace
function CardArea:emplace(card, ...)
    if self == G.jokers and BM.is_d_brigade(card) then set_slots(card, BM.d_brigade_slots_active(card)) end
    local result = emplace(self, card, ...)
    if self == G.jokers then self:handle_card_limit() end
    return result
end

local remove_card = CardArea.remove_card
function CardArea:remove_card(card, ...)
    local result = remove_card(self, card, ...)
    if self == G.jokers then
        if card.ability and card.ability.bm_d_brigade_slots then set_slots(card, false) end
        self:handle_card_limit()
    end
    return result
end

local set_ability = Card.set_ability
function Card:set_ability(...)
    local recruited = BM.is_digimon(self) and self.ability and type(self.ability.extra) == 'table' and self.ability.extra.d_brigade_recruited
    if self.ability and self.ability.bm_d_brigade_slots then set_slots(self, false) end
    local result = set_ability(self, ...)
    if recruited and BM.is_digimon(self) then self.ability.extra.d_brigade_recruited = true end
    return result
end

local set_edition = Card.set_edition
function Card:set_edition(...)
    if self.ability and self.ability.bm_d_brigade_slots then set_slots(self, false) end
    return set_edition(self, ...)
end

local check_for_buy_space = G.FUNCS.check_for_buy_space
G.FUNCS.check_for_buy_space = function(card, ...)
    if G.jokers then
        G.jokers:handle_card_limit()
        if BM.is_d_brigade(card) and BM.d_brigade_slots_active(card) then return true end
    end
    return check_for_buy_space(card, ...)
end
