local BM = Balatromon

BM.d_brigade = {
    missimon = true,
    commandramon = true,
    hi_commandramon = true
}

BM.D_BRIGADE_BADGE_COLOUR = HEX('547B67')

function BM.add_d_brigade_badge(slug, badges)
    if BM.d_brigade[BM.slug(slug)] then badges[#badges + 1] = create_badge('D-Brigade', BM.D_BRIGADE_BADGE_COLOUR, G.C.WHITE, 1) end
end

function BM.is_d_brigade(card)
    return BM.d_brigade[BM.get_card_slug(card)] == true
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
    if self.ability and self.ability.bm_d_brigade_slots then set_slots(self, false) end
    return set_ability(self, ...)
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
