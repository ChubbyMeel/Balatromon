local BM = Balatromon

BM.evolution_rules = BM.evolution_rules or {}

BM.evolution_rules.curimon = {
    gurimon = {note = 'Standard route'}
}
BM.evolution_rules.gurimon = {
    gammamon = {note = 'Standard route'}
}
BM.evolution_rules.gammamon = {
    gulusgammamon = {bad_path = true, note = 'Care Crisis route'},
    betelgammamon = {note = 'Standard route'},
    kausgammamon = {note = 'Standard route'},
    wezengammamon = {note = 'Standard route'}
}
BM.evolution_rules.gulusgammamon = {
    regulusmon = {note = 'Standard route'}
}
BM.evolution_rules.betelgammamon = {
    canoweissmon = {note = 'Standard route'},
    metalgreymon = {note = 'Alternate standard route'},
    skullgreymon = {bad_path = true, note = 'Care Crisis route'}
}
BM.evolution_rules.kausgammamon = {
    wingdramon = {note = 'Standard route'},
    canoweissmon = {note = 'Alternate standard route'}
}
BM.evolution_rules.wezengammamon = {
    canoweissmon = {note = 'Alternate standard route'},
    triceramon = {note = 'Standard route'},
    lamortmon = {note = 'Standard route'}
}
BM.evolution_rules.canoweissmon = {
    siriusmon = {note = 'Standard route'}
}
BM.evolution_rules.regulusmon = {
    arcturusmon = {note = 'Standard route'}
}
BM.evolution_rules.siriusmon = {
    proximamon = {device = 'golden_digivice', note = 'Beyond route'}
}
BM.evolution_rules.arcturusmon = {
    proximamon = {device = 'golden_digivice', note = 'Beyond route'}
}


BM.evolution_rules.pyonmon = {
    bosamon = {note = 'Standard route'}
}

BM.evolution_rules.bosamon = {
    angoramon = {note = 'Standard route'}
}

BM.evolution_rules.angoramon = {
    symbareangoramon = {note = 'Standard route'}
}

BM.evolution_rules.symbareangoramon = {
    lamortmon = {note = 'Standard route'}
}

BM.evolution_rules.lamortmon = {
    diarbbitmon = {note = 'Standard route'},
    megagargomon = {note = 'Alternate Standard route'}
}

BM.evolution_rules.puyomon = {
    puyoyomon = {note = 'Standard route'}
}

BM.evolution_rules.puyoyomon = {
    jellymon_hidden = {note = 'Hidden form'},
    jellymon_unfurl = {note = 'Unfurled form'},
    salamon = {note = 'Standard route'}
}

BM.evolution_rules.jellymon_hidden = {
    teslajellymon = {note = 'Standard route'},
    jellymon_unfurl = {note = 'Unfurled form'}
}

BM.evolution_rules.jellymon_unfurl = {
    teslajellymon = {note = 'Standard route'},
    jellymon_hidden = {note = 'Hidden form'}
}

BM.evolution_rules.teslajellymon = {
    thetismon = {note = 'Standard route'}
}

BM.evolution_rules.thetismon = {
    amphimon = {note = 'Standard route'}
}

BM.evolution_rules.fufumon = {
    kyokyomon = {note = 'Standard route'}
}

BM.evolution_rules.kyokyomon = {
    ryudamon = {note = 'Standard route'}
}

BM.evolution_rules.ryudamon = {
    ginryumon = {note = 'Standard route'}
}

BM.evolution_rules.ginryumon = {
    hisyaryumon = {note = 'Standard route'},
    cargodramon = {note = 'Alternate standard route'}
}

BM.evolution_rules.hisyaryumon = {
    ouryumon = {note = 'Standard route'}
}

BM.evolution_rules.ouryumon = {
    alphamon_ouryuken = {device = 'golden_digivice', note = 'Beyond route'}
}


BM.evolution_rules.dodomon = {
    dorimon = {note = 'Standard route'}
}
BM.evolution_rules.dorimon = {
    dorumon = {note = 'Standard route'}
}
BM.evolution_rules.dorumon = {
    dorugamon = {note = 'Standard route'},
    raptordramon = {device = 'antibody_exposure', note = 'Antibody Exposure'}
}
BM.evolution_rules.dorugamon = {
    dorugreymon = {note = 'Standard route'},
    grademon = {device = 'antibody_exposure', note = 'Antibody Exposure'}
}
BM.evolution_rules.raptordramon = {
    grademon = {note = 'Standard route'}
}
BM.evolution_rules.dorugreymon = {
    dorugoramon = {note = 'Standard route'},
    alphamon = {device = 'antibody_exposure', note = 'Antibody Exposure'}
}
BM.evolution_rules.grademon = {
    alphamon = {note = 'Standard route'}
}
BM.evolution_rules.alphamon = {
    alphamon_ouryuken = {device = 'golden_digivice', note = 'Beyond route'}
}

BM.evolution_rules.fusamon = {
    bowmon = {note = 'Standard route'}
}
BM.evolution_rules.bowmon = {
    loogamon = {note = 'Standard route'}
}
BM.evolution_rules.loogamon = {
    loogarmon = {note = 'Standard route'}
}
BM.evolution_rules.loogarmon = {
    soloogarmon = {note = 'Standard route'},
    helloogarmon = {note = 'Standard route'}
}
BM.evolution_rules.soloogarmon = {
    fenrirloogamon = {note = 'Standard route'}
}
BM.evolution_rules.helloogarmon = {
    fenrirloogamon = {note = 'Standard route'}
}

BM.evolution_rules.fenrirloogamon = {
    fenrirloogamon_takemikazuchi = {device = 'golden_digivice', note = 'Beyond route'}
}
BM.evolution_rules.dokimon = {
    bibimon = {note = 'Standard route'}
}
BM.evolution_rules.bibimon = {
    pulsemon = {note = 'Standard route'}
}
BM.evolution_rules.pulsemon = {
    bulkmon = {max_care = 0, max_hunger = 1, note = 'Perfect-care route'},
    runnermon = {max_care = 1, max_hunger = 2, min_bond = 3, note = 'Athletic-care route'},
    exermon = {min_care = 1, max_care = 2, note = 'Average-care route'},
    namakemon = {bad_path = true, min_care = 3, note = 'Care Crisis route'}
}
BM.evolution_rules.runnermon = {
    pistmon = {max_care = 1, min_bond = 3, note = 'Disciplined route'},
    footmon = {min_care = 1, note = 'Rough-care route'}
}
BM.evolution_rules.bulkmon = {
    boutmon = {max_care = 0, note = 'Perfect-care route'},
    divemon = {min_care = 1, note = 'Alternate-care route'}
}
BM.evolution_rules.exermon = {
    climbmon = {note = 'Standard route'}
}
BM.evolution_rules.namakemon = {
    tempomon = {note = 'Standard route'}
}
BM.evolution_rules.pistmon = {
    archillesmon = {max_care = 1, note = 'Well-cared-for route'}
}
BM.evolution_rules.footmon = {
    archillesmon = {note = 'Standard route'}
}
BM.evolution_rules.boutmon = {
    kazuchimon = {max_care = 0, note = 'Perfect-care route'},
    shroudmon = {min_care = 1, note = 'Rough-care route'}
}
BM.evolution_rules.divemon = {
    surfimon = {note = 'Standard route'}
}
BM.evolution_rules.climbmon = {
    shivamon = {note = 'Standard route'}
}
BM.evolution_rules.tempomon = {
    kazuchimon = {note = 'Standard route'}
}
BM.evolution_rules.kazuchimon = {
    fenrirloogamon_takemikazuchi = {device = 'golden_digivice', note = 'Beyond route'}
}

BM.evolution_rules.bommon = {missimon = {note = 'Standard route'}}
BM.evolution_rules.missimon = {commandramon = {note = 'Standard route'}, troopmon = {bad_path = true, note = 'Care Crisis route'}}
BM.evolution_rules.commandramon = {
    sealsdramon = {note = 'Standard route'},
    hi_commandramon = {note = 'Alternate standard route'}
}
BM.evolution_rules.sealsdramon = {tankdramon = {note = 'Standard route'}}
BM.evolution_rules.hi_commandramon = {
    tankdramon = {note = 'Standard route'},
    cargodramon = {note = 'Alternate standard route'}
}
BM.evolution_rules.cargodramon = {brigadramon = {note = 'Standard route'}}
BM.evolution_rules.tankdromon = {machinedramon = {note = 'Standard route'}, tankdramon = {note = 'Alternate standard route'}}
BM.evolution_rules.tankdramon = {darkdramon = {note = 'Standard route'}}
BM.evolution_rules.brigadramon = {chaosmon = {device = 'golden_digivice', note = 'Beyond route'}}
BM.evolution_rules.darkdramon = {chaosmon = {device = 'golden_digivice', note = 'Beyond route'}}

BM.evolution_rules.yolkmon = {fluffymon = {note = 'Standard route'}}
BM.evolution_rules.fluffymon = {pteromon = {note = 'Standard route'}}
BM.evolution_rules.pteromon = {galemon = {note = 'Standard route'}}
BM.evolution_rules.galemon = {grandgalemon = {note = 'Standard route'}}
BM.evolution_rules.grandgalemon = {zephagamon = {note = 'Standard route'}}

BM.evolution_rules.nyokimon = {yokomon = {note = 'Standard route'}}
BM.evolution_rules.yokomon = {vorvomon = {note = 'Standard route'}, biyomon = {note = 'Alternate standard route'}}
BM.evolution_rules.vorvomon = {lavorvomon = {note = 'Standard route'}}
BM.evolution_rules.lavorvomon = {lavogaritamon = {note = 'Standard route'}}
BM.evolution_rules.lavogaritamon.volcanicdramon = {note = 'Standard route'}

BM.evolution_rules.celestiamon = {sunmon = {note = 'Standard route'}, moonmon = {note = 'Standard route'}}
BM.evolution_rules.sunmon = {coronamon = {note = 'Standard route'}}
BM.evolution_rules.moonmon = {lunamon = {note = 'Standard route'}}
BM.evolution_rules.coronamon = {firamon = {note = 'Standard route'}}
BM.evolution_rules.lunamon = {lekismon = {note = 'Standard route'}}
BM.evolution_rules.firamon = {flaremon = {note = 'Standard route'}}
BM.evolution_rules.lekismon = {crescemon = {note = 'Standard route'}}
BM.evolution_rules.flaremon = {apollomon = {note = 'Standard route'}}
BM.evolution_rules.crescemon = {dianamon = {note = 'Standard route'}}
BM.evolution_rules.apollomon = {gracenovamon = {device = 'golden_digivice', note = 'Beyond route'}}
BM.evolution_rules.dianamon = {gracenovamon = {device = 'golden_digivice', note = 'Beyond route'}}

BM.evolution_rules.kekomon = {kekkomon = {note = 'Standard route'}}
BM.evolution_rules.kekkomon = {gekkomon = {note = 'Standard route'}, snakemon = {note = 'Alternate standard route'}}
BM.evolution_rules.gekkomon = {armalizamon = {note = 'Standard route'}}
BM.evolution_rules.snakemon = {vipermon = {note = 'Standard route'}}
BM.evolution_rules.armalizamon = {monarchlizamon = {note = 'Standard route'}}
BM.evolution_rules.vipermon = {heliosboamon = {note = 'Standard route'}}
BM.evolution_rules.monarchlizamon = {atratusmon = {note = 'Standard route'}}
BM.evolution_rules.heliosboamon = {albatusmon = {note = 'Standard route'}}
BM.evolution_rules.atratusmon = {volvemon = {device = 'golden_digivice', note = 'Beyond route'}}
BM.evolution_rules.albatusmon = {volvemon = {device = 'golden_digivice', note = 'Beyond route'}}
