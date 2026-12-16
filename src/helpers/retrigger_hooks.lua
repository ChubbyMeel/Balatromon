local BM = Balatromon

if BM._magnamon_repetition_hook then
    return
end

BM._magnamon_repetition_hook = true


local function has_real_retrigger(reps)
    if not reps then
        return false
    end

    for i = 2, #reps do
        local entry = reps[i]

        if type(entry) == 'table'
        and type(entry.retriggers) == 'table' then
            return true
        end
    end

    return false
end


local scoring_card, scoring_context, signal_reps, signal_pending
local old_score_card = SMODS.score_card
SMODS.score_card = function(card, context)
    local prev_card, prev_context, prev_reps, prev_pending = scoring_card, scoring_context, signal_reps, signal_pending
    scoring_card, scoring_context, signal_reps, signal_pending = card, context, nil, 0
    old_score_card(card, context)
    scoring_card, scoring_context, signal_reps, signal_pending = prev_card, prev_context, prev_reps, prev_pending
end

function BM.queue_signal_retrigger(card, context)
    if scoring_card ~= card or scoring_context ~= context then return end
    if signal_reps then
        SMODS.insert_repetitions(signal_reps, {repetitions = 1, message = 'Again!'}, card)
    else
        signal_pending = signal_pending + 1
    end
end

local old_calculate_repetitions =
    SMODS.calculate_repetitions


SMODS.calculate_repetitions =
function(card, context, reps)
    reps = reps or {1}

    local previous_sources =
        context.balatromon_magnamon_sources

    context.balatromon_magnamon_sources =
        {}

    local result =
        old_calculate_repetitions(
            card,
            context,
            reps
        )

    reps = result or reps

    if scoring_card == card and scoring_context == context and context.cardarea == G.play then
        signal_reps = reps
        if signal_pending > 0 then
            SMODS.insert_repetitions(reps, {repetitions = signal_pending, message = 'Again!'}, card)
            signal_pending = 0
        end
    end

    local sources =
        context.balatromon_magnamon_sources
        or {}

    context.balatromon_magnamon_sources =
        previous_sources

    if #sources == 0 then
        return reps
    end

    if not has_real_retrigger(reps) then
        return reps
    end

    for _, source in ipairs(sources) do
        if source
        and not source.REMOVED
        and not source.debuff then
            local e =
                source.ability
                and source.ability.extra
                or {}

            if not e.permanently_disabled then
                SMODS.insert_repetitions(
                    reps,
                    {
                        repetitions = 1,
                        message = 'Again!'
                    },
                    source
                )
            end
        end
    end

    return reps
end
