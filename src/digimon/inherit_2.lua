local BM = Balatromon
local H = BM.inherit_handlers

H.missimon = {d_brigade = true}

H.commandramon = {calculate = function(card, context)
    if context.joker_main then return {mult = 3 * BM.count_d_brigade()} end
end}
H.sealsdramon = {}
H.hi_commandramon = {calculate = function(card, context)
    if context.joker_main then return {chips = 10 * BM.count_d_brigade()} end
end}
H.brigadramon = {calculate = function(card, context) return BM.d_brigade_mult(card, context, 0.75) end}
H.darkdramon = {
    on_evolve = function(card, s, old) s.xmult = old.xmult or 1 end,
    on_return = function(card, s)
        card.ability.extra.xmult = s.xmult or 1
        card.ability.extra.darkdramon_consumed = true
    end,
    calculate = function(card, context, s)
        if context.joker_main then return {xmult = s.xmult or 1} end
    end,
    loc_vars = function(card, s) return {s.xmult or 1} end,
    preview_text = {'Retain the final {X:mult,C:white}XMult{}', 'of Darkdramon before Digivolving'}
}
