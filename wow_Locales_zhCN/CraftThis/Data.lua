-- CraftThis 0.1.4 · zhCN 数据（E 类源码改造；基准 Data.lua 0.1.4）
local addonName, CT = ...
_G[addonName] = CT

CT.RankUpgrades = CT.isFR and {
    { maxCap = 75,  learnAt = 50,  nextRank = "Compagnon (75-150)", hint = "Parle à un Maître de métier dans n'importe quelle capitale." },
    { maxCap = 150, learnAt = 125, nextRank = "Expert (150-225)",    hint = "Parle à un Maître Expert (ou achète le manuel Expert selon le métier)." },
    { maxCap = 225, learnAt = 200, nextRank = "Artisan (225-300)",   hint = "Parle au Maître Artisan spécialisé ou accomplis la quête d'Artisan." }
} or (CT.isZH and {
    { maxCap = 75,  learnAt = 50,  nextRank = "初级 (75-150)",  hint = "在任意主城找专业训练师。" },
    { maxCap = 150, learnAt = 125, nextRank = "中级 (150-225)", hint = "找中级训练师（或购买中级手册，烹饪/急救适用）。" },
    { maxCap = 225, learnAt = 200, nextRank = "高级 (225-300)", hint = "找专精的高级训练师，或完成高级任务。" }
} or {
    { maxCap = 75,  learnAt = 50,  nextRank = "Journeyman (75-150)", hint = "Speak to a profession trainer in any capital city." },
    { maxCap = 150, learnAt = 125, nextRank = "Expert (150-225)",    hint = "Visit an Expert trainer (or buy the Expert manual for Cooking/First Aid)." },
    { maxCap = 225, learnAt = 200, nextRank = "Artisan (225-300)",   hint = "Visit the specialized Artisan trainer or complete the Artisan quest." }
})

CT.TrainerLocations = {
    ["Forge"] = {
        Alliance = {
            capital = {
                textFR = "Bengus Deepforge — Forgefer, Grande Forge (51.0, 43.0) · Therum Deepforge — Hurlevent, Quartier des Nains (63.8, 37.2)",
                textEN = "Bengus Deepforge — Ironforge, Great Forge (51.0, 43.0) · Therum Deepforge — Stormwind, Dwarven District (63.8, 37.2)",
                textZH = "Bengus Deepforge — 铁炉堡, 大熔炉 (51.0, 43.0) · Therum Deepforge — 暴风城, 矮人区 (63.8, 37.2)",
                shortFR = "Bengus Deepforge (Forgefer 51, 43) / Therum Deepforge (Hurlevent 64, 37)",
                shortEN = "Bengus Deepforge (Ironforge 51, 43) / Therum Deepforge (Stormwind 64, 37)",
                shortZH = "Bengus Deepforge (铁炉堡 51, 43) / Therum Deepforge (暴风城 64, 37)",
                pins = {
                    { mapID = 1455, x = 51.0, y = 43.0, npc = "Bengus Deepforge", zoneFR = "Forgefer — La Grande Forge", zoneEN = "Ironforge — The Great Forge", zoneZH = "铁炉堡 — 大熔炉" },
                    { mapID = 1453, x = 63.8, y = 37.2, npc = "Therum Deepforge", zoneFR = "Hurlevent — Quartier des Nains", zoneEN = "Stormwind — Dwarven District", zoneZH = "暴风城 — 矮人区" }
                }
            },
            expert = {
                textFR = "Bengus Deepforge — Forgefer, La Grande Forge (51.0, 43.0)",
                textEN = "Bengus Deepforge — Ironforge, The Great Forge (51.0, 43.0)",
                textZH = "Bengus Deepforge — 铁炉堡, 大熔炉 (51.0, 43.0)",
                shortFR = "Bengus Deepforge — Forgefer (51.0, 43.0)",
                shortEN = "Bengus Deepforge — Ironforge (51.0, 43.0)",
                shortZH = "Bengus Deepforge — 铁炉堡 (51.0, 43.0)",
                pins = {
                    { mapID = 1455, x = 51.0, y = 43.0, npc = "Bengus Deepforge", zoneFR = "Forgefer — La Grande Forge", zoneEN = "Ironforge — The Great Forge", zoneZH = "铁炉堡 — 大熔炉" }
                }
            },
            artisan = {
                textFR = "Brikk Keencraft — Baie-du-Butin, Vallée de Strangleronce (29.0, 75.4)",
                textEN = "Brikk Keencraft — Booty Bay, Stranglethorn Vale (29.0, 75.4)",
                textZH = "Brikk Keencraft — 藏宝海湾, 荆棘谷 (29.0, 75.4)",
                shortFR = "Brikk Keencraft — Baie-du-Butin (29.0, 75.4)",
                shortEN = "Brikk Keencraft — Booty Bay (29.0, 75.4)",
                shortZH = "Brikk Keencraft — 藏宝海湾 (29.0, 75.4)",
                pins = {
                    { mapID = 1434, x = 29.0, y = 75.4, npc = "Brikk Keencraft", zoneFR = "Baie-du-Butin (Strangleronce)", zoneEN = "Booty Bay (Stranglethorn Vale)", zoneZH = "藏宝海湾 (荆棘谷)" }
                }
            }
        },
        Horde = {
            capital = {
                textFR = "Saru Steelfury — Orgrimmar, Vallée de l'Honneur (82.2, 23.0) · James Van Brunt — Fossoyeuse, Quartier de la Guerre (61.4, 29.8) · Karn Stonehoof — Pitons-du-Tonnerre (39.2, 55.8)",
                textEN = "Saru Steelfury — Orgrimmar, Valley of Honor (82.2, 23.0) · James Van Brunt — Undercity, War Quarter (61.4, 29.8) · Karn Stonehoof — Thunder Bluff (39.2, 55.8)",
                textZH = "Saru Steelfury — 奥格瑞玛, 荣誉谷 (82.2, 23.0) · James Van Brunt — 幽暗城, 军事区 (61.4, 29.8) · Karn Stonehoof — 雷霆崖 (39.2, 55.8)",
                shortFR = "Saru Steelfury (Orgrimmar 82, 23) / James Van Brunt (Fossoyeuse 61, 30)",
                shortEN = "Saru Steelfury (Orgrimmar 82, 23) / James Van Brunt (Undercity 61, 30)",
                shortZH = "Saru Steelfury (奥格瑞玛 82, 23) / James Van Brunt (幽暗城 61, 30)",
                pins = {
                    { mapID = 1454, x = 82.2, y = 23.0, npc = "Saru Steelfury", zoneFR = "Orgrimmar — Vallée de l'Honneur", zoneEN = "Orgrimmar — Valley of Honor", zoneZH = "奥格瑞玛 — 荣誉谷" },
                    { mapID = 1458, x = 61.4, y = 29.8, npc = "James Van Brunt", zoneFR = "Fossoyeuse — Quartier de la Guerre", zoneEN = "Undercity — War Quarter", zoneZH = "幽暗城 — 军事区" },
                    { mapID = 1456, x = 39.2, y = 55.8, npc = "Karn Stonehoof", zoneFR = "Les Pitons-du-Tonnerre — Plateau central", zoneEN = "Thunder Bluff — Central Rise", zoneZH = "雷霆崖 — 中央高台" }
                }
            },
            expert = {
                textFR = "Saru Steelfury — Orgrimmar, Vallée de l'Honneur (82.2, 23.0)",
                textEN = "Saru Steelfury — Orgrimmar, Valley of Honor (82.2, 23.0)",
                textZH = "Saru Steelfury — 奥格瑞玛, 荣誉谷 (82.2, 23.0)",
                shortFR = "Saru Steelfury — Orgrimmar (82.2, 23.0)",
                shortEN = "Saru Steelfury — Orgrimmar (82.2, 23.0)",
                shortZH = "Saru Steelfury — 奥格瑞玛 (82.2, 23.0)",
                pins = {
                    { mapID = 1454, x = 82.2, y = 23.0, npc = "Saru Steelfury", zoneFR = "Orgrimmar — Vallée de l'Honneur", zoneEN = "Orgrimmar — Valley of Honor", zoneZH = "奥格瑞玛 — 荣誉谷" }
                }
            },
            artisan = {
                textFR = "Brikk Keencraft — Baie-du-Butin, Vallée de Strangleronce (29.0, 75.4)",
                textEN = "Brikk Keencraft — Booty Bay, Stranglethorn Vale (29.0, 75.4)",
                textZH = "Brikk Keencraft — 藏宝海湾, 荆棘谷 (29.0, 75.4)",
                shortFR = "Brikk Keencraft — Baie-du-Butin (29.0, 75.4)",
                shortEN = "Brikk Keencraft — Booty Bay (29.0, 75.4)",
                shortZH = "Brikk Keencraft — 藏宝海湾 (29.0, 75.4)",
                pins = {
                    { mapID = 1434, x = 29.0, y = 75.4, npc = "Brikk Keencraft", zoneFR = "Baie-du-Butin (Strangleronce)", zoneEN = "Booty Bay (Stranglethorn Vale)", zoneZH = "藏宝海湾 (荆棘谷)" }
                }
            }
        }
    },
    ["Alchimie"] = {
        Alliance = {
            capital = {
                textFR = "Lilyssia Nightbreeze — Hurlevent, Quartier des Mages (55.6, 85.8) · Tally Berryfizz — Forgefer, Brikabrok (66.6, 55.2) · Ainethil — Darnassus, Terrasse des Artisans (55.0, 23.8)",
                textEN = "Lilyssia Nightbreeze — Stormwind, Mage Quarter (55.6, 85.8) · Tally Berryfizz — Ironforge, Tinker Town (66.6, 55.2) · Ainethil — Darnassus, Craftsmen's Terrace (55.0, 23.8)",
                textZH = "Lilyssia Nightbreeze — 暴风城, 法师区 (55.6, 85.8) · Tally Berryfizz — 铁炉堡, 工匠镇 (66.6, 55.2) · Ainethil — 达纳苏斯, 工匠区 (55.0, 23.8)",
                shortFR = "Lilyssia Nightbreeze (Hurlevent 56, 86) / Tally Berryfizz (Forgefer 67, 55)",
                shortEN = "Lilyssia Nightbreeze (Stormwind 56, 86) / Tally Berryfizz (Ironforge 67, 55)",
                shortZH = "Lilyssia Nightbreeze (暴风城 56, 86) / Tally Berryfizz (铁炉堡 67, 55)",
                pins = {
                    { mapID = 1453, x = 55.6, y = 85.8, npc = "Lilyssia Nightbreeze", zoneFR = "Hurlevent — Quartier des Mages", zoneEN = "Stormwind — Mage Quarter", zoneZH = "暴风城 — 法师区" },
                    { mapID = 1455, x = 66.6, y = 55.2, npc = "Tally Berryfizz", zoneFR = "Forgefer — Brikabrok", zoneEN = "Ironforge — Tinker Town", zoneZH = "铁炉堡 — 工匠镇" },
                    { mapID = 1457, x = 55.0, y = 23.8, npc = "Ainethil", zoneFR = "Darnassus — Terrasse des Artisans", zoneEN = "Darnassus — Craftsmen's Terrace", zoneZH = "达纳苏斯 — 工匠区" }
                }
            },
            expert = {
                textFR = "Ainethil — Darnassus, Terrasse des Artisans (55.0, 23.8)",
                textEN = "Ainethil — Darnassus, Craftsmen's Terrace (55.0, 23.8)",
                textZH = "Ainethil — 达纳苏斯, 工匠区 (55.0, 23.8)",
                shortFR = "Ainethil — Darnassus (55.0, 23.8)",
                shortEN = "Ainethil — Darnassus (55.0, 23.8)",
                shortZH = "Ainethil — 达纳苏斯 (55.0, 23.8)",
                pins = {
                    { mapID = 1457, x = 55.0, y = 23.8, npc = "Ainethil", zoneFR = "Darnassus — Terrasse des Artisans", zoneEN = "Darnassus — Craftsmen's Terrace", zoneZH = "达纳苏斯 — 工匠区" }
                }
            },
            artisan = {
                textFR = "Kylanna Windwhisper — Bastion de Pennelune, Féralas (32.6, 43.8)",
                textEN = "Kylanna Windwhisper — Feathermoon Stronghold, Feralas (32.6, 43.8)",
                textZH = "Kylanna Windwhisper — 羽月要塞 Stronghold, 费拉斯 (32.6, 43.8)",
                shortFR = "Kylanna Windwhisper — Pennelune, Féralas (32.6, 43.8)",
                shortEN = "Kylanna Windwhisper — Feathermoon, Feralas (32.6, 43.8)",
                shortZH = "Kylanna Windwhisper — 羽月要塞, 费拉斯 (32.6, 43.8)",
                pins = {
                    { mapID = 1444, x = 32.6, y = 43.8, npc = "Kylanna Windwhisper", zoneFR = "Bastion de Pennelune (Féralas)", zoneEN = "Feathermoon Stronghold (Feralas)", zoneZH = "羽月要塞 Stronghold (费拉斯)" }
                }
            }
        },
        Horde = {
            capital = {
                textFR = "Yelmak — Orgrimmar, La Herse (56.6, 33.2) · Docteur Herbert Halsey — Fossoyeuse, L'Apothicarium (47.6, 73.0) · Bena Winterhoof — Pitons-du-Tonnerre (46.8, 33.6)",
                textEN = "Yelmak — Orgrimmar, The Drag (56.6, 33.2) · Doctor Herbert Halsey — Undercity, Apothecarium (47.6, 73.0) · Bena Winterhoof — Thunder Bluff (46.8, 33.6)",
                textZH = "Yelmak — 奥格瑞玛, 怒焰裂谷 (56.6, 33.2) · Doctor Herbert Halsey — 幽暗城, Apothecarium (47.6, 73.0) · Bena Winterhoof — 雷霆崖 (46.8, 33.6)",
                shortFR = "Yelmak (Orgrimmar 57, 33) / Dr H. Halsey (Fossoyeuse 48, 73)",
                shortEN = "Yelmak (Orgrimmar 57, 33) / Dr H. Halsey (Undercity 48, 73)",
                shortZH = "Yelmak (奥格瑞玛 57, 33) / Dr H. Halsey (幽暗城 48, 73)",
                pins = {
                    { mapID = 1454, x = 56.6, y = 33.2, npc = "Yelmak", zoneFR = "Orgrimmar — La Herse", zoneEN = "Orgrimmar — The Drag", zoneZH = "奥格瑞玛 — 怒焰裂谷" },
                    { mapID = 1458, x = 47.6, y = 73.0, npc = "Docteur Herbert Halsey", zoneFR = "Fossoyeuse — L'Apothicarium", zoneEN = "Undercity — The Apothecarium", zoneZH = "幽暗城 — 炼金房" },
                    { mapID = 1456, x = 46.8, y = 33.6, npc = "Bena Winterhoof", zoneFR = "Les Pitons-du-Tonnerre — Plateau central", zoneEN = "Thunder Bluff — Central Rise", zoneZH = "雷霆崖 — 中央高台" }
                }
            },
            expert = {
                textFR = "Docteur Herbert Halsey — Fossoyeuse, L'Apothicarium (47.6, 73.0)",
                textEN = "Doctor Herbert Halsey — Undercity, The Apothecarium (47.6, 73.0)",
                textZH = "Doctor Herbert Halsey — 幽暗城, 炼金房 (47.6, 73.0)",
                shortFR = "Dr Herbert Halsey — Fossoyeuse (47.6, 73.0)",
                shortEN = "Dr Herbert Halsey — Undercity (47.6, 73.0)",
                shortZH = "Dr Herbert Halsey — 幽暗城 (47.6, 73.0)",
                pins = {
                    { mapID = 1458, x = 47.6, y = 73.0, npc = "Docteur Herbert Halsey", zoneFR = "Fossoyeuse — L'Apothicarium", zoneEN = "Undercity — The Apothecarium", zoneZH = "幽暗城 — 炼金房" }
                }
            },
            artisan = {
                textFR = "Rogvar — Pierretourbe, Marais des Chagrins (48.4, 55.6)",
                textEN = "Rogvar — Stonard, Swamp of Sorrows (48.4, 55.6)",
                textZH = "Rogvar — 石垒, 悲伤沼泽 (48.4, 55.6)",
                shortFR = "Rogvar — Pierretourbe, Marais des Chagrins (48.4, 55.6)",
                shortEN = "Rogvar — Stonard, Swamp of Sorrows (48.4, 55.6)",
                shortZH = "Rogvar — 石垒, 悲伤沼泽 (48.4, 55.6)",
                pins = {
                    { mapID = 1435, x = 48.4, y = 55.6, npc = "Rogvar", zoneFR = "Pierretourbe (Marais des Chagrins)", zoneEN = "Stonard (Swamp of Sorrows)", zoneZH = "石垒 (悲伤沼泽)" }
                }
            }
        }
    },
    ["Ingénierie"] = {
        Alliance = {
            capital = {
                textFR = "Springspindle Fizzlegear — Forgefer, Brikabrok (68.4, 44.0) · Lilliam Sparkspindle — Hurlevent, Quartier des Nains (62.2, 30.6)",
                textEN = "Springspindle Fizzlegear — Ironforge, Tinker Town (68.4, 44.0) · Lilliam Sparkspindle — Stormwind, Dwarven District (62.2, 30.6)",
                textZH = "Springspindle Fizzlegear — 铁炉堡, 工匠镇 (68.4, 44.0) · Lilliam Sparkspindle — 暴风城, 矮人区 (62.2, 30.6)",
                shortFR = "Springspindle (Forgefer 68, 44) / Lilliam Sparkspindle (Hurlevent 62, 31)",
                shortEN = "Springspindle (Ironforge 68, 44) / Lilliam Sparkspindle (Stormwind 62, 31)",
                shortZH = "Springspindle (铁炉堡 68, 44) / Lilliam Sparkspindle (暴风城 62, 31)",
                pins = {
                    { mapID = 1455, x = 68.4, y = 44.0, npc = "Springspindle Fizzlegear", zoneFR = "Forgefer — Brikabrok", zoneEN = "Ironforge — Tinker Town", zoneZH = "铁炉堡 — 工匠镇" },
                    { mapID = 1453, x = 62.2, y = 30.6, npc = "Lilliam Sparkspindle", zoneFR = "Hurlevent — Quartier des Nains", zoneEN = "Stormwind — Dwarven District", zoneZH = "暴风城 — 矮人区" }
                }
            },
            expert = {
                textFR = "Springspindle Fizzlegear — Forgefer, Brikabrok (68.4, 44.0)",
                textEN = "Springspindle Fizzlegear — Ironforge, Tinker Town (68.4, 44.0)",
                textZH = "Springspindle Fizzlegear — 铁炉堡, 工匠镇 (68.4, 44.0)",
                shortFR = "Springspindle Fizzlegear — Forgefer (68.4, 44.0)",
                shortEN = "Springspindle Fizzlegear — Ironforge (68.4, 44.0)",
                shortZH = "Springspindle Fizzlegear — 铁炉堡 (68.4, 44.0)",
                pins = {
                    { mapID = 1455, x = 68.4, y = 44.0, npc = "Springspindle Fizzlegear", zoneFR = "Forgefer — Brikabrok", zoneEN = "Ironforge — Tinker Town", zoneZH = "铁炉堡 — 工匠镇" }
                }
            },
            artisan = {
                textFR = "Buzzek Bracketswing — Gadgetzan, Tanaris (51.6, 30.4)",
                textEN = "Buzzek Bracketswing — Gadgetzan, Tanaris (51.6, 30.4)",
                textZH = "Buzzek Bracketswing — 加基森, 塔纳利斯 (51.6, 30.4)",
                shortFR = "Buzzek Bracketswing — Gadgetzan (51.6, 30.4)",
                shortEN = "Buzzek Bracketswing — Gadgetzan (51.6, 30.4)",
                shortZH = "Buzzek Bracketswing — 加基森 (51.6, 30.4)",
                pins = {
                    { mapID = 1446, x = 51.6, y = 30.4, npc = "Buzzek Bracketswing", zoneFR = "Gadgetzan (Tanaris)", zoneEN = "Gadgetzan (Tanaris)", zoneZH = "加基森 (塔纳利斯)" }
                }
            }
        },
        Horde = {
            capital = {
                textFR = "Roxxik — Orgrimmar, Vallée de l'Honneur (76.0, 25.0) · Franklin Lloyd — Fossoyeuse, Quartier des Voleurs (76.8, 73.6)",
                textEN = "Roxxik — Orgrimmar, Valley of Honor (76.0, 25.0) · Franklin Lloyd — Undercity, Rogues' Quarter (76.8, 73.6)",
                textZH = "Roxxik — 奥格瑞玛, 荣誉谷 (76.0, 25.0) · Franklin Lloyd — 幽暗城, 盗贼区 (76.8, 73.6)",
                shortFR = "Roxxik (Orgrimmar 76, 25) / Franklin Lloyd (Fossoyeuse 77, 74)",
                shortEN = "Roxxik (Orgrimmar 76, 25) / Franklin Lloyd (Undercity 77, 74)",
                shortZH = "Roxxik (奥格瑞玛 76, 25) / Franklin Lloyd (幽暗城 77, 74)",
                pins = {
                    { mapID = 1454, x = 76.0, y = 25.0, npc = "Roxxik", zoneFR = "Orgrimmar — Vallée de l'Honneur", zoneEN = "Orgrimmar — Valley of Honor", zoneZH = "奥格瑞玛 — 荣誉谷" },
                    { mapID = 1458, x = 76.8, y = 73.6, npc = "Franklin Lloyd", zoneFR = "Fossoyeuse — Quartier des Voleurs", zoneEN = "Undercity — Rogues' Quarter", zoneZH = "幽暗城 — 盗贼区" }
                }
            },
            expert = {
                textFR = "Roxxik — Orgrimmar, Vallée de l'Honneur (76.0, 25.0)",
                textEN = "Roxxik — Orgrimmar, Valley of Honor (76.0, 25.0)",
                textZH = "Roxxik — 奥格瑞玛, 荣誉谷 (76.0, 25.0)",
                shortFR = "Roxxik — Orgrimmar (76.0, 25.0)",
                shortEN = "Roxxik — Orgrimmar (76.0, 25.0)",
                shortZH = "Roxxik — 奥格瑞玛 (76.0, 25.0)",
                pins = {
                    { mapID = 1454, x = 76.0, y = 25.0, npc = "Roxxik", zoneFR = "Orgrimmar — Vallée de l'Honneur", zoneEN = "Orgrimmar — Valley of Honor", zoneZH = "奥格瑞玛 — 荣誉谷" }
                }
            },
            artisan = {
                textFR = "Buzzek Bracketswing — Gadgetzan, Tanaris (51.6, 30.4)",
                textEN = "Buzzek Bracketswing — Gadgetzan, Tanaris (51.6, 30.4)",
                textZH = "Buzzek Bracketswing — 加基森, 塔纳利斯 (51.6, 30.4)",
                shortFR = "Buzzek Bracketswing — Gadgetzan (51.6, 30.4)",
                shortEN = "Buzzek Bracketswing — Gadgetzan (51.6, 30.4)",
                shortZH = "Buzzek Bracketswing — 加基森 (51.6, 30.4)",
                pins = {
                    { mapID = 1446, x = 51.6, y = 30.4, npc = "Buzzek Bracketswing", zoneFR = "Gadgetzan (Tanaris)", zoneEN = "Gadgetzan (Tanaris)", zoneZH = "加基森 (塔纳利斯)" }
                }
            }
        }
    },
    ["Couture"] = {
        Alliance = {
            capital = {
                textFR = "Georgio Bolero — Hurlevent, Quartier des Mages (53.2, 81.4) · Jormund Stonebrow — Forgefer, Grande Forge (43.2, 29.0) · Me'lynn — Darnassus (62.6, 22.4)",
                textEN = "Georgio Bolero — Stormwind, Mage Quarter (53.2, 81.4) · Jormund Stonebrow — Ironforge, Great Forge (43.2, 29.0) · Me'lynn — Darnassus (62.6, 22.4)",
                textZH = "Georgio Bolero — 暴风城, 法师区 (53.2, 81.4) · Jormund Stonebrow — 铁炉堡, 大熔炉 (43.2, 29.0) · Me'lynn — 达纳苏斯 (62.6, 22.4)",
                shortFR = "Georgio Bolero (Hurlevent 53, 81) / Jormund Stonebrow (Forgefer 43, 29)",
                shortEN = "Georgio Bolero (Stormwind 53, 81) / Jormund Stonebrow (Ironforge 43, 29)",
                shortZH = "Georgio Bolero (暴风城 53, 81) / Jormund Stonebrow (铁炉堡 43, 29)",
                pins = {
                    { mapID = 1453, x = 53.2, y = 81.4, npc = "Georgio Bolero", zoneFR = "Hurlevent — Quartier des Mages", zoneEN = "Stormwind — Mage Quarter", zoneZH = "暴风城 — 法师区" },
                    { mapID = 1455, x = 43.2, y = 29.0, npc = "Jormund Stonebrow", zoneFR = "Forgefer — La Grande Forge", zoneEN = "Ironforge — The Great Forge", zoneZH = "铁炉堡 — 大熔炉" },
                    { mapID = 1457, x = 62.6, y = 22.4, npc = "Me'lynn", zoneFR = "Darnassus — Terrasse des Artisans", zoneEN = "Darnassus — Craftsmen's Terrace", zoneZH = "达纳苏斯 — 工匠区" }
                }
            },
            expert = {
                textFR = "Georgio Bolero — Hurlevent, Quartier des Mages (53.2, 81.4)",
                textEN = "Georgio Bolero — Stormwind, Mage Quarter (53.2, 81.4)",
                textZH = "Georgio Bolero — 暴风城, 法师区 (53.2, 81.4)",
                shortFR = "Georgio Bolero — Hurlevent (53.2, 81.4)",
                shortEN = "Georgio Bolero — Stormwind (53.2, 81.4)",
                shortZH = "Georgio Bolero — 暴风城 (53.2, 81.4)",
                pins = {
                    { mapID = 1453, x = 53.2, y = 81.4, npc = "Georgio Bolero", zoneFR = "Hurlevent — Quartier des Mages", zoneEN = "Stormwind — Mage Quarter", zoneZH = "暴风城 — 法师区" }
                }
            },
            artisan = {
                textFR = "Timothy Worthington — Île de Theramore, Marécage d'Âprefange (66.2, 51.6)",
                textEN = "Timothy Worthington — Theramore Isle, Dustwallow Marsh (66.2, 51.6)",
                textZH = "Timothy Worthington — 塞拉摩岛, 尘泥沼泽 (66.2, 51.6)",
                shortFR = "Timothy Worthington — Theramore (66.2, 51.6)",
                shortEN = "Timothy Worthington — Theramore (66.2, 51.6)",
                shortZH = "Timothy Worthington — 塞拉摩 (66.2, 51.6)",
                pins = {
                    { mapID = 1445, x = 66.2, y = 51.6, npc = "Timothy Worthington", zoneFR = "Île de Theramore (Marécage d'Âprefange)", zoneEN = "Theramore Isle (Dustwallow Marsh)", zoneZH = "塞拉摩岛 (尘泥沼泽)" }
                }
            }
        },
        Horde = {
            capital = {
                textFR = "Josef Gregorian — Fossoyeuse, Quartier de la Magie (70.6, 30.2) · Magar — Orgrimmar, La Herse (63.6, 50.0) · Tepa — Pitons-du-Tonnerre (44.2, 45.0)",
                textEN = "Josef Gregorian — Undercity, Magic Quarter (70.6, 30.2) · Magar — Orgrimmar, The Drag (63.6, 50.0) · Tepa — Thunder Bluff (44.2, 45.0)",
                textZH = "Josef Gregorian — 幽暗城, 魔法区 (70.6, 30.2) · Magar — 奥格瑞玛, 怒焰裂谷 (63.6, 50.0) · Tepa — 雷霆崖 (44.2, 45.0)",
                shortFR = "Josef Gregorian (Fossoyeuse 71, 30) / Magar (Orgrimmar 64, 50)",
                shortEN = "Josef Gregorian (Undercity 71, 30) / Magar (Orgrimmar 64, 50)",
                shortZH = "Josef Gregorian (幽暗城 71, 30) / Magar (奥格瑞玛 64, 50)",
                pins = {
                    { mapID = 1458, x = 70.6, y = 30.2, npc = "Josef Gregorian", zoneFR = "Fossoyeuse — Quartier de la Magie", zoneEN = "Undercity — Magic Quarter", zoneZH = "幽暗城 — 魔法区" },
                    { mapID = 1454, x = 63.6, y = 50.0, npc = "Magar", zoneFR = "Orgrimmar — La Herse", zoneEN = "Orgrimmar — The Drag", zoneZH = "奥格瑞玛 — 怒焰裂谷" },
                    { mapID = 1456, x = 44.2, y = 45.0, npc = "Tepa", zoneFR = "Les Pitons-du-Tonnerre — Plateau central", zoneEN = "Thunder Bluff — Central Rise", zoneZH = "雷霆崖 — 中央高台" }
                }
            },
            expert = {
                textFR = "Josef Gregorian — Fossoyeuse, Quartier de la Magie (70.6, 30.2)",
                textEN = "Josef Gregorian — Undercity, Magic Quarter (70.6, 30.2)",
                textZH = "Josef Gregorian — 幽暗城, 魔法区 (70.6, 30.2)",
                shortFR = "Josef Gregorian — Fossoyeuse (70.6, 30.2)",
                shortEN = "Josef Gregorian — Undercity (70.6, 30.2)",
                shortZH = "Josef Gregorian — 幽暗城 (70.6, 30.2)",
                pins = {
                    { mapID = 1458, x = 70.6, y = 30.2, npc = "Josef Gregorian", zoneFR = "Fossoyeuse — Quartier de la Magie", zoneEN = "Undercity — Magic Quarter", zoneZH = "幽暗城 — 魔法区" }
                }
            },
            artisan = {
                textFR = "Daryl Stack — Moulin-de-Tarren, Contreforts d'Hillsbrad (63.6, 20.8)",
                textEN = "Daryl Stack — Tarren Mill, Hillsbrad Foothills (63.6, 20.8)",
                textZH = "Daryl Stack — 塔伦米尔, 希尔斯布莱德丘陵 (63.6, 20.8)",
                shortFR = "Daryl Stack — Moulin-de-Tarren (63.6, 20.8)",
                shortEN = "Daryl Stack — Tarren Mill (63.6, 20.8)",
                shortZH = "Daryl Stack — 塔伦米尔 (63.6, 20.8)",
                pins = {
                    { mapID = 1424, x = 63.6, y = 20.8, npc = "Daryl Stack", zoneFR = "Moulin-de-Tarren (Contreforts d'Hillsbrad)", zoneEN = "Tarren Mill (Hillsbrad Foothills)", zoneZH = "塔伦米尔 (希尔斯布莱德丘陵)" }
                }
            }
        }
    },
    ["Travail du cuir"] = {
        Alliance = {
            capital = {
                textFR = "Telonis — Darnassus, Terrasse des Artisans (64.4, 21.6) · Simon Tanner — Hurlevent, Vieille ville (71.8, 62.8) · Fimble Finespindle — Forgefer (39.8, 32.6)",
                textEN = "Telonis — Darnassus, Craftsmen's Terrace (64.4, 21.6) · Simon Tanner — Stormwind, Old Town (71.8, 62.8) · Fimble Finespindle — Ironforge (39.8, 32.6)",
                textZH = "Telonis — 达纳苏斯, 工匠区 (64.4, 21.6) · Simon Tanner — 暴风城, 旧城区 (71.8, 62.8) · Fimble Finespindle — 铁炉堡 (39.8, 32.6)",
                shortFR = "Telonis (Darnassus 64, 22) / Simon Tanner (Hurlevent 72, 63)",
                shortEN = "Telonis (Darnassus 64, 22) / Simon Tanner (Stormwind 72, 63)",
                shortZH = "Telonis (达纳苏斯 64, 22) / Simon Tanner (暴风城 72, 63)",
                pins = {
                    { mapID = 1457, x = 64.4, y = 21.6, npc = "Telonis", zoneFR = "Darnassus — Terrasse des Artisans", zoneEN = "Darnassus — Craftsmen's Terrace", zoneZH = "达纳苏斯 — 工匠区" },
                    { mapID = 1453, x = 71.8, y = 62.8, npc = "Simon Tanner", zoneFR = "Hurlevent — Vieille ville", zoneEN = "Stormwind — Old Town", zoneZH = "暴风城 — 旧城区" },
                    { mapID = 1455, x = 39.8, y = 32.6, npc = "Fimble Finespindle", zoneFR = "Forgefer — La Grande Forge", zoneEN = "Ironforge — The Great Forge", zoneZH = "铁炉堡 — 大熔炉" }
                }
            },
            expert = {
                textFR = "Telonis — Darnassus, Terrasse des Artisans (64.4, 21.6)",
                textEN = "Telonis — Darnassus, Craftsmen's Terrace (64.4, 21.6)",
                textZH = "Telonis — 达纳苏斯, 工匠区 (64.4, 21.6)",
                shortFR = "Telonis — Darnassus (64.4, 21.6)",
                shortEN = "Telonis — Darnassus (64.4, 21.6)",
                shortZH = "Telonis — 达纳苏斯 (64.4, 21.6)",
                pins = {
                    { mapID = 1457, x = 64.4, y = 21.6, npc = "Telonis", zoneFR = "Darnassus — Terrasse des Artisans", zoneEN = "Darnassus — Craftsmen's Terrace", zoneZH = "达纳苏斯 — 工匠区" }
                }
            },
            artisan = {
                textFR = "Drakk Stonehand — Nid-de-l'Aigle, Les Hinterlands (13.4, 43.4)",
                textEN = "Drakk Stonehand — Aerie Peak, The Hinterlands (13.4, 43.4)",
                textZH = "Drakk Stonehand — 峭壁之巅, 辛特兰 (13.4, 43.4)",
                shortFR = "Drakk Stonehand — Nid-de-l'Aigle (13.4, 43.4)",
                shortEN = "Drakk Stonehand — Aerie Peak (13.4, 43.4)",
                shortZH = "Drakk Stonehand — 峭壁之巅 (13.4, 43.4)",
                pins = {
                    { mapID = 1425, x = 13.4, y = 43.4, npc = "Drakk Stonehand", zoneFR = "Nid-de-l'Aigle (Les Hinterlands)", zoneEN = "Aerie Peak (The Hinterlands)", zoneZH = "峭壁之巅 (辛特兰)" }
                }
            }
        },
        Horde = {
            capital = {
                textFR = "Una — Pitons-du-Tonnerre, Plateau central (41.8, 42.6) · Karolek — Orgrimmar, La Herse (62.8, 44.6) · Arthur Moore — Fossoyeuse (70.4, 58.4)",
                textEN = "Una — Thunder Bluff, Central Rise (41.8, 42.6) · Karolek — Orgrimmar, The Drag (62.8, 44.6) · Arthur Moore — Undercity (70.4, 58.4)",
                textZH = "Una — 雷霆崖, 中央高台 (41.8, 42.6) · Karolek — 奥格瑞玛, 怒焰裂谷 (62.8, 44.6) · Arthur Moore — 幽暗城 (70.4, 58.4)",
                shortFR = "Una (Pitons-du-Tonnerre 42, 43) / Karolek (Orgrimmar 63, 45)",
                shortEN = "Una (Thunder Bluff 42, 43) / Karolek (Orgrimmar 63, 45)",
                shortZH = "Una (雷霆崖 42, 43) / Karolek (奥格瑞玛 63, 45)",
                pins = {
                    { mapID = 1456, x = 41.8, y = 42.6, npc = "Una", zoneFR = "Les Pitons-du-Tonnerre — Plateau central", zoneEN = "Thunder Bluff — Central Rise", zoneZH = "雷霆崖 — 中央高台" },
                    { mapID = 1454, x = 62.8, y = 44.6, npc = "Karolek", zoneFR = "Orgrimmar — La Herse", zoneEN = "Orgrimmar — The Drag", zoneZH = "奥格瑞玛 — 怒焰裂谷" },
                    { mapID = 1458, x = 70.4, y = 58.4, npc = "Arthur Moore", zoneFR = "Fossoyeuse — Quartier du Commerce", zoneEN = "Undercity — Trade Quarter", zoneZH = "幽暗城 — 贸易区" }
                }
            },
            expert = {
                textFR = "Una — Les Pitons-du-Tonnerre, Plateau central (41.8, 42.6)",
                textEN = "Una — Thunder Bluff, Central Rise (41.8, 42.6)",
                textZH = "Una — 雷霆崖, 中央高台 (41.8, 42.6)",
                shortFR = "Una — Pitons-du-Tonnerre (41.8, 42.6)",
                shortEN = "Una — Thunder Bluff (41.8, 42.6)",
                shortZH = "Una — 雷霆崖 (41.8, 42.6)",
                pins = {
                    { mapID = 1456, x = 41.8, y = 42.6, npc = "Una", zoneFR = "Les Pitons-du-Tonnerre — Plateau central", zoneEN = "Thunder Bluff — Central Rise", zoneZH = "雷霆崖 — 中央高台" }
                }
            },
            artisan = {
                textFR = "Hahrana Ironhide — Camp Mojache, Féralas (74.4, 43.0)",
                textEN = "Hahrana Ironhide — Camp Mojache, Feralas (74.4, 43.0)",
                textZH = "Hahrana Ironhide — 莫沙彻营地, 费拉斯 (74.4, 43.0)",
                shortFR = "Hahrana Ironhide — Camp Mojache, Féralas (74.4, 43.0)",
                shortEN = "Hahrana Ironhide — Camp Mojache, Feralas (74.4, 43.0)",
                shortZH = "Hahrana Ironhide — 莫沙彻营地, 费拉斯 (74.4, 43.0)",
                pins = {
                    { mapID = 1444, x = 74.4, y = 43.0, npc = "Hahrana Ironhide", zoneFR = "Camp Mojache (Féralas)", zoneEN = "Camp Mojache (Feralas)", zoneZH = "莫沙彻营地 (费拉斯)" }
                }
            }
        }
    },
    ["Enchantement"] = {
        Alliance = {
            capital = {
                textFR = "Lucan Cordell — Hurlevent, Quartier des Mages (53.0, 74.2) · Gimble Thistlefuzz — Forgefer, Grande Forge (60.0, 45.4) · Taladan — Darnassus (58.6, 14.2)",
                textEN = "Lucan Cordell — Stormwind, Mage Quarter (53.0, 74.2) · Gimble Thistlefuzz — Ironforge, Great Forge (60.0, 45.4) · Taladan — Darnassus (58.6, 14.2)",
                textZH = "Lucan Cordell — 暴风城, 法师区 (53.0, 74.2) · Gimble Thistlefuzz — 铁炉堡, 大熔炉 (60.0, 45.4) · Taladan — 达纳苏斯 (58.6, 14.2)",
                shortFR = "Lucan Cordell (Hurlevent 53, 74) / Gimble Thistlefuzz (Forgefer 60, 45)",
                shortEN = "Lucan Cordell (Stormwind 53, 74) / Gimble Thistlefuzz (Ironforge 60, 45)",
                shortZH = "Lucan Cordell (暴风城 53, 74) / Gimble Thistlefuzz (铁炉堡 60, 45)",
                pins = {
                    { mapID = 1453, x = 53.0, y = 74.2, npc = "Lucan Cordell", zoneFR = "Hurlevent — Quartier des Mages", zoneEN = "Stormwind — Mage Quarter", zoneZH = "暴风城 — 法师区" },
                    { mapID = 1455, x = 60.0, y = 45.4, npc = "Gimble Thistlefuzz", zoneFR = "Forgefer — La Grande Forge", zoneEN = "Ironforge — The Great Forge", zoneZH = "铁炉堡 — 大熔炉" },
                    { mapID = 1457, x = 58.6, y = 14.2, npc = "Taladan", zoneFR = "Darnassus — Terrasse des Artisans", zoneEN = "Darnassus — Craftsmen's Terrace", zoneZH = "达纳苏斯 — 工匠区" }
                }
            },
            expert = {
                textFR = "Kitta Firewind — Tour d'Azora, Forêt d'Elwynn (64.8, 70.6)",
                textEN = "Kitta Firewind — Tower of Azora, Elwynn Forest (64.8, 70.6)",
                textZH = "Kitta Firewind — 阿祖拉之塔, 艾尔文森林 (64.8, 70.6)",
                shortFR = "Kitta Firewind — Tour d'Azora, Elwynn (64.8, 70.6)",
                shortEN = "Kitta Firewind — Tower of Azora, Elwynn (64.8, 70.6)",
                shortZH = "Kitta Firewind — 阿祖拉之塔, 艾尔文森林 (64.8, 70.6)",
                pins = {
                    { mapID = 1429, x = 64.8, y = 70.6, npc = "Kitta Firewind", zoneFR = "Tour d'Azora (Forêt d'Elwynn)", zoneEN = "Tower of Azora (Elwynn Forest)", zoneZH = "阿祖拉之塔 (艾尔文森林)" }
                }
            },
            artisan = {
                textFR = "Annora — Uldaman (Donjon), Terres Ingrates (43.0, 13.6)",
                textEN = "Annora — Uldaman (Dungeon), Badlands (43.0, 13.6)",
                textZH = "Annora — 乌达曼 (Dungeon), 荒芜之地 (43.0, 13.6)",
                shortFR = "Annora — Donjon Uldaman (43.0, 13.6)",
                shortEN = "Annora — Uldaman Dungeon (43.0, 13.6)",
                shortZH = "Annora — 乌达曼 Dungeon (43.0, 13.6)",
                pins = {
                    { mapID = 1418, x = 43.0, y = 13.6, npc = "Annora", zoneFR = "Uldaman (Terres Ingrates)", zoneEN = "Uldaman (Badlands)", zoneZH = "乌达曼 (荒芜之地)" }
                }
            }
        },
        Horde = {
            capital = {
                textFR = "Godan — Orgrimmar, La Herse (53.8, 38.6) · Malcomb Wynn — Fossoyeuse, Quartier de la Magie (62.4, 61.4) · Teg Dawnstrider — Pitons-du-Tonnerre (45.0, 38.0)",
                textEN = "Godan — Orgrimmar, The Drag (53.8, 38.6) · Malcomb Wynn — Undercity, Magic Quarter (62.4, 61.4) · Teg Dawnstrider — Thunder Bluff (45.0, 38.0)",
                textZH = "Godan — 奥格瑞玛, 怒焰裂谷 (53.8, 38.6) · Malcomb Wynn — 幽暗城, 魔法区 (62.4, 61.4) · Teg Dawnstrider — 雷霆崖 (45.0, 38.0)",
                shortFR = "Godan (Orgrimmar 54, 39) / Malcomb Wynn (Fossoyeuse 62, 61)",
                shortEN = "Godan (Orgrimmar 54, 39) / Malcomb Wynn (Undercity 62, 61)",
                shortZH = "Godan (奥格瑞玛 54, 39) / Malcomb Wynn (幽暗城 62, 61)",
                pins = {
                    { mapID = 1454, x = 53.8, y = 38.6, npc = "Godan", zoneFR = "Orgrimmar — La Herse", zoneEN = "Orgrimmar — The Drag", zoneZH = "奥格瑞玛 — 怒焰裂谷" },
                    { mapID = 1458, x = 62.4, y = 61.4, npc = "Malcomb Wynn", zoneFR = "Fossoyeuse — Quartier de la Magie", zoneEN = "Undercity — Magic Quarter", zoneZH = "幽暗城 — 魔法区" },
                    { mapID = 1456, x = 45.0, y = 38.0, npc = "Teg Dawnstrider", zoneFR = "Les Pitons-du-Tonnerre — Plateau central", zoneEN = "Thunder Bluff — Central Rise", zoneZH = "雷霆崖 — 中央高台" }
                }
            },
            expert = {
                textFR = "Hgarth — Retraite de Roche-Soleil, Les Serres-Rocheuses (49.2, 57.2)",
                textEN = "Hgarth — Sun Rock Retreat, Stonetalon Mountains (49.2, 57.2)",
                textZH = "Hgarth — 日岩营地, 石爪山 Mountains (49.2, 57.2)",
                shortFR = "Hgarth — Roche-Soleil, Serres-Rocheuses (49.2, 57.2)",
                shortEN = "Hgarth — Sun Rock Retreat, Stonetalon (49.2, 57.2)",
                shortZH = "Hgarth — 日岩营地, 石爪山 (49.2, 57.2)",
                pins = {
                    { mapID = 1442, x = 49.2, y = 57.2, npc = "Hgarth", zoneFR = "Retraite de Roche-Soleil (Serres-Rocheuses)", zoneEN = "Sun Rock Retreat (Stonetalon)", zoneZH = "日岩营地 (石爪山)" }
                }
            },
            artisan = {
                textFR = "Annora — Uldaman (Donjon), Terres Ingrates (43.0, 13.6)",
                textEN = "Annora — Uldaman (Dungeon), Badlands (43.0, 13.6)",
                textZH = "Annora — 乌达曼 (Dungeon), 荒芜之地 (43.0, 13.6)",
                shortFR = "Annora — Donjon Uldaman (43.0, 13.6)",
                shortEN = "Annora — Uldaman Dungeon (43.0, 13.6)",
                shortZH = "Annora — 乌达曼 Dungeon (43.0, 13.6)",
                pins = {
                    { mapID = 1418, x = 43.0, y = 13.6, npc = "Annora", zoneFR = "Uldaman (Terres Ingrates)", zoneEN = "Uldaman (Badlands)", zoneZH = "乌达曼 (荒芜之地)" }
                }
            }
        }
    },
    ["Cuisine"] = {
        Alliance = {
            capital = {
                textFR = "Stephen Ryback — Hurlevent, Vieille ville (77.2, 53.2) · Daryl Riknussun — Forgefer, Grande Forge (60.0, 36.8) · Alegorn — Darnassus (49.2, 21.2)",
                textEN = "Stephen Ryback — Stormwind, Old Town (77.2, 53.2) · Daryl Riknussun — Ironforge, Great Forge (60.0, 36.8) · Alegorn — Darnassus (49.2, 21.2)",
                textZH = "Stephen Ryback — 暴风城, 旧城区 (77.2, 53.2) · Daryl Riknussun — 铁炉堡, 大熔炉 (60.0, 36.8) · Alegorn — 达纳苏斯 (49.2, 21.2)",
                shortFR = "Stephen Ryback (Hurlevent 77, 53) / Daryl Riknussun (Forgefer 60, 37)",
                shortEN = "Stephen Ryback (Stormwind 77, 53) / Daryl Riknussun (Ironforge 60, 37)",
                shortZH = "Stephen Ryback (暴风城 77, 53) / Daryl Riknussun (铁炉堡 60, 37)",
                pins = {
                    { mapID = 1453, x = 77.2, y = 53.2, npc = "Stephen Ryback", zoneFR = "Hurlevent — Vieille ville", zoneEN = "Stormwind — Old Town", zoneZH = "暴风城 — 旧城区" },
                    { mapID = 1455, x = 60.0, y = 36.8, npc = "Daryl Riknussun", zoneFR = "Forgefer — La Grande Forge", zoneEN = "Ironforge — The Great Forge", zoneZH = "铁炉堡 — 大熔炉" },
                    { mapID = 1457, x = 49.2, y = 21.2, npc = "Alegorn", zoneFR = "Darnassus — Terrasse des Artisans", zoneEN = "Darnassus — Craftsmen's Terrace", zoneZH = "达纳苏斯 — 工匠区" }
                }
            },
            expert = {
                textFR = "Shandrina (Livre « Manuel du grand cuisinier ») — Astranaar, Orneval (49.6, 67.2)",
                textEN = "Shandrina (Expert Cookbook) — Astranaar, Ashenvale (49.6, 67.2)",
                textZH = "Shandrina (Expert Cookbook) — 阿斯特兰纳, 灰谷 (49.6, 67.2)",
                shortFR = "Shandrina (Livre) — Astranaar, Orneval (49.6, 67.2)",
                shortEN = "Shandrina (Book) — Astranaar, Ashenvale (49.6, 67.2)",
                shortZH = "Shandrina (Book) — 阿斯特兰纳, 灰谷 (49.6, 67.2)",
                pins = {
                    { mapID = 1440, x = 49.6, y = 67.2, npc = "Shandrina", zoneFR = "Astranaar (Orneval)", zoneEN = "Astranaar (Ashenvale)", zoneZH = "阿斯特兰纳 (灰谷)" }
                }
            },
            artisan = {
                textFR = "Dirge Quikcleave (Quête niv. 35, 225 Cuisine) — Gadgetzan, Tanaris (52.6, 28.0)",
                textEN = "Dirge Quikcleave (Quest lvl 35, 225 Cooking) — Gadgetzan, Tanaris (52.6, 28.0)",
                textZH = "Dirge Quikcleave (Quest lvl 35, 225 Cooking) — 加基森, 塔纳利斯 (52.6, 28.0)",
                shortFR = "Dirge Quikcleave — Gadgetzan, Tanaris (52.6, 28.0)",
                shortEN = "Dirge Quikcleave — Gadgetzan, Tanaris (52.6, 28.0)",
                shortZH = "Dirge Quikcleave — 加基森, 塔纳利斯 (52.6, 28.0)",
                pins = {
                    { mapID = 1446, x = 52.6, y = 28.0, npc = "Dirge Quikcleave", zoneFR = "Gadgetzan (Tanaris)", zoneEN = "Gadgetzan (Tanaris)", zoneZH = "加基森 (塔纳利斯)" }
                }
            }
        },
        Horde = {
            capital = {
                textFR = "Zamja — Orgrimmar, La Herse (57.4, 53.6) · Eunice Burch — Fossoyeuse, Quartier du Commerce (62.2, 44.6) · Aska Mistrunner — Pitons-du-Tonnerre (51.0, 52.8)",
                textEN = "Zamja — Orgrimmar, The Drag (57.4, 53.6) · Eunice Burch — Undercity, Trade Quarter (62.2, 44.6) · Aska Mistrunner — Thunder Bluff (51.0, 52.8)",
                textZH = "Zamja — 奥格瑞玛, 怒焰裂谷 (57.4, 53.6) · Eunice Burch — 幽暗城, 贸易区 (62.2, 44.6) · Aska Mistrunner — 雷霆崖 (51.0, 52.8)",
                shortFR = "Zamja (Orgrimmar 57, 54) / Eunice Burch (Fossoyeuse 62, 45)",
                shortEN = "Zamja (Orgrimmar 57, 54) / Eunice Burch (Undercity 62, 45)",
                shortZH = "Zamja (奥格瑞玛 57, 54) / Eunice Burch (幽暗城 62, 45)",
                pins = {
                    { mapID = 1454, x = 57.4, y = 53.6, npc = "Zamja", zoneFR = "Orgrimmar — La Herse", zoneEN = "Orgrimmar — The Drag", zoneZH = "奥格瑞玛 — 怒焰裂谷" },
                    { mapID = 1458, x = 62.2, y = 44.6, npc = "Eunice Burch", zoneFR = "Fossoyeuse — Quartier du Commerce", zoneEN = "Undercity — Trade Quarter", zoneZH = "幽暗城 — 贸易区" },
                    { mapID = 1456, x = 51.0, y = 52.8, npc = "Aska Mistrunner", zoneFR = "Les Pitons-du-Tonnerre — Plateau central", zoneEN = "Thunder Bluff — Central Rise", zoneZH = "雷霆崖 — 中央高台" }
                }
            },
            expert = {
                textFR = "Wulan (Livre « Manuel du grand cuisinier ») — Proie-de-l'Ombre, Désolace (26.2, 69.6)",
                textEN = "Wulan (Expert Cookbook) — Shadowprey Village, Desolace (26.2, 69.6)",
                textZH = "Wulan (Expert Cookbook) — 影影村, 凄凉之地 (26.2, 69.6)",
                shortFR = "Wulan (Livre) — Proie-de-l'Ombre, Désolace (26.2, 69.6)",
                shortEN = "Wulan (Book) — Shadowprey, Desolace (26.2, 69.6)",
                shortZH = "Wulan (Book) — Shadowprey, 凄凉之地 (26.2, 69.6)",
                pins = {
                    { mapID = 1443, x = 26.2, y = 69.6, npc = "Wulan", zoneFR = "Proie-de-l'Ombre (Désolace)", zoneEN = "Shadowprey Village (Desolace)", zoneZH = "影影村 (凄凉之地)" }
                }
            },
            artisan = {
                textFR = "Dirge Quikcleave (Quête niv. 35, 225 Cuisine) — Gadgetzan, Tanaris (52.6, 28.0)",
                textEN = "Dirge Quikcleave (Quest lvl 35, 225 Cooking) — Gadgetzan, Tanaris (52.6, 28.0)",
                textZH = "Dirge Quikcleave (Quest lvl 35, 225 Cooking) — 加基森, 塔纳利斯 (52.6, 28.0)",
                shortFR = "Dirge Quikcleave — Gadgetzan, Tanaris (52.6, 28.0)",
                shortEN = "Dirge Quikcleave — Gadgetzan, Tanaris (52.6, 28.0)",
                shortZH = "Dirge Quikcleave — 加基森, 塔纳利斯 (52.6, 28.0)",
                pins = {
                    { mapID = 1446, x = 52.6, y = 28.0, npc = "Dirge Quikcleave", zoneFR = "Gadgetzan (Tanaris)", zoneEN = "Gadgetzan (Tanaris)", zoneZH = "加基森 (塔纳利斯)" }
                }
            }
        }
    },
    ["Secourisme"] = {
        Alliance = {
            capital = {
                textFR = "Shaina Fuller — Hurlevent, Place de la Cathédrale (52.2, 45.4) · Nissa Firestone — Forgefer, Grande Forge (54.8, 58.6) · Dannelor — Darnassus (51.6, 12.6)",
                textEN = "Shaina Fuller — Stormwind, Cathedral Square (52.2, 45.4) · Nissa Firestone — Ironforge, Great Forge (54.8, 58.6) · Dannelor — Darnassus (51.6, 12.6)",
                textZH = "Shaina Fuller — 暴风城, 教堂广场 (52.2, 45.4) · Nissa Firestone — 铁炉堡, 大熔炉 (54.8, 58.6) · Dannelor — 达纳苏斯 (51.6, 12.6)",
                shortFR = "Shaina Fuller (Hurlevent 52, 45) / Nissa Firestone (Forgefer 55, 59)",
                shortEN = "Shaina Fuller (Stormwind 52, 45) / Nissa Firestone (Ironforge 55, 59)",
                shortZH = "Shaina Fuller (暴风城 52, 45) / Nissa Firestone (铁炉堡 55, 59)",
                pins = {
                    { mapID = 1453, x = 52.2, y = 45.4, npc = "Shaina Fuller", zoneFR = "Hurlevent — Place de la Cathédrale", zoneEN = "Stormwind — Cathedral Square", zoneZH = "暴风城 — 教堂广场" },
                    { mapID = 1455, x = 54.8, y = 58.6, npc = "Nissa Firestone", zoneFR = "Forgefer — La Grande Forge", zoneEN = "Ironforge — The Great Forge", zoneZH = "铁炉堡 — 大熔炉" },
                    { mapID = 1457, x = 51.6, y = 12.6, npc = "Dannelor", zoneFR = "Darnassus — Terrasse des Artisans", zoneEN = "Darnassus — Craftsmen's Terrace", zoneZH = "达纳苏斯 — 工匠区" }
                }
            },
            expert = {
                textFR = "Deneb Walker (Livre « Le secourisme pour les experts ») — Donjon de Stromgarde, Hautes-terres d'Arathi (27.0, 58.8)",
                textEN = "Deneb Walker (Expert First Aid Book) — Stromgarde Keep, Arathi Highlands (27.0, 58.8)",
                textZH = "Deneb Walker (Expert First Aid Book) — 激流堡, 阿拉希高地 (27.0, 58.8)",
                shortFR = "Deneb Walker (Livre) — Stromgarde, Arathi (27.0, 58.8)",
                shortEN = "Deneb Walker (Book) — Stromgarde, Arathi (27.0, 58.8)",
                shortZH = "Deneb Walker (Book) — Stromgarde, 阿拉希 (27.0, 58.8)",
                pins = {
                    { mapID = 1417, x = 27.0, y = 58.8, npc = "Deneb Walker", zoneFR = "Donjon de Stromgarde (Arathi)", zoneEN = "Stromgarde Keep (Arathi)", zoneZH = "激流堡 (阿拉希)" }
                }
            },
            artisan = {
                textFR = "Docteur Gustaf VanHowzen (Quête Triage) — Île de Theramore, Marécage d'Âprefange (67.8, 48.8)",
                textEN = "Doctor Gustaf VanHowzen (Triage Quest) — Theramore Isle, Dustwallow Marsh (67.8, 48.8)",
                textZH = "Doctor Gustaf VanHowzen (Triage Quest) — 塞拉摩岛, 尘泥沼泽 (67.8, 48.8)",
                shortFR = "Dr Gustaf VanHowzen — Theramore (67.8, 48.8)",
                shortEN = "Dr Gustaf VanHowzen — Theramore (67.8, 48.8)",
                shortZH = "Dr Gustaf VanHowzen — 塞拉摩 (67.8, 48.8)",
                pins = {
                    { mapID = 1445, x = 67.8, y = 48.8, npc = "Docteur Gustaf VanHowzen", zoneFR = "Île de Theramore (Marécage d'Âprefange)", zoneEN = "Theramore Isle (Dustwallow Marsh)", zoneZH = "塞拉摩岛 (尘泥沼泽)" }
                }
            }
        },
        Horde = {
            capital = {
                textFR = "Arnok — Orgrimmar, Vallée des Esprits (34.0, 84.4) · Mary Edras — Fossoyeuse, Quartier du Commerce (73.4, 55.2) · Pand Stonebinder — Pitons-du-Tonnerre (29.6, 21.4)",
                textEN = "Arnok — Orgrimmar, Valley of Spirits (34.0, 84.4) · Mary Edras — Undercity, Trade Quarter (73.4, 55.2) · Pand Stonebinder — Thunder Bluff (29.6, 21.4)",
                textZH = "Arnok — 奥格瑞玛, 灵魂谷 (34.0, 84.4) · Mary Edras — 幽暗城, 贸易区 (73.4, 55.2) · Pand Stonebinder — 雷霆崖 (29.6, 21.4)",
                shortFR = "Arnok (Orgrimmar 34, 84) / Mary Edras (Fossoyeuse 73, 55)",
                shortEN = "Arnok (Orgrimmar 34, 84) / Mary Edras (Undercity 73, 55)",
                shortZH = "Arnok (奥格瑞玛 34, 84) / Mary Edras (幽暗城 73, 55)",
                pins = {
                    { mapID = 1454, x = 34.0, y = 84.4, npc = "Arnok", zoneFR = "Orgrimmar — Vallée des Esprits", zoneEN = "Orgrimmar — Valley of Spirits", zoneZH = "奥格瑞玛 — 灵魂谷" },
                    { mapID = 1458, x = 73.4, y = 55.2, npc = "Mary Edras", zoneFR = "Fossoyeuse — Quartier du Commerce", zoneEN = "Undercity — Trade Quarter", zoneZH = "幽暗城 — 贸易区" },
                    { mapID = 1456, x = 29.6, y = 21.4, npc = "Pand Stonebinder", zoneFR = "Les Pitons-du-Tonnerre — Plateau des Esprits", zoneEN = "Thunder Bluff — Spirit Rise", zoneZH = "雷霆崖 — 灵魂高台" }
                }
            },
            expert = {
                textFR = "Balai Lok'Wein (Livre « Le secourisme pour les experts ») — Mur-de-Fougères, Marécage d'Âprefange (36.4, 30.4)",
                textEN = "Balai Lok'Wein (Expert First Aid Book) — Brackenwall Village, Dustwallow Marsh (36.4, 30.4)",
                textZH = "Balai Lok'Wein (Expert First Aid Book) — 蕨墙村, 尘泥沼泽 (36.4, 30.4)",
                shortFR = "Balai Lok'Wein (Livre) — Mur-de-Fougères, Âprefange (36.4, 30.4)",
                shortEN = "Balai Lok'Wein (Book) — Brackenwall, Dustwallow (36.4, 30.4)",
                shortZH = "Balai Lok'Wein (Book) — Brackenwall, 尘泥沼泽 (36.4, 30.4)",
                pins = {
                    { mapID = 1445, x = 36.4, y = 30.4, npc = "Balai Lok'Wein", zoneFR = "Mur-de-Fougères (Marécage d'Âprefange)", zoneEN = "Brackenwall Village (Dustwallow Marsh)", zoneZH = "蕨墙村 (尘泥沼泽)" }
                }
            },
            artisan = {
                textFR = "Docteur Gregory Victor (Quête Triage) — Trépas-d'Orgrim, Hautes-terres d'Arathi (73.4, 36.8)",
                textEN = "Doctor Gregory Victor (Triage Quest) — Hammerfall, Arathi Highlands (73.4, 36.8)",
                textZH = "Doctor Gregory Victor (Triage Quest) — 锤子岭, 阿拉希高地 (73.4, 36.8)",
                shortFR = "Dr Gregory Victor — Trépas-d'Orgrim, Arathi (73.4, 36.8)",
                shortEN = "Dr Gregory Victor — Hammerfall, Arathi (73.4, 36.8)",
                shortZH = "Dr Gregory Victor — 锤子岭, 阿拉希 (73.4, 36.8)",
                pins = {
                    { mapID = 1417, x = 73.4, y = 36.8, npc = "Docteur Gregory Victor", zoneFR = "Trépas-d'Orgrim (Hautes-terres d'Arathi)", zoneEN = "Hammerfall (Arathi Highlands)", zoneZH = "锤子岭 (阿拉希高地)" }
                }
            }
        }
    },
    ["Minage"] = {
        Alliance = {
            capital = {
                textFR = "Geofram Bouldertoe — Forgefer, Grande Forge (50.4, 26.2) · Gelman Stonehand — Hurlevent, Quartier des Nains (59.4, 37.8)",
                textEN = "Geofram Bouldertoe — Ironforge, Great Forge (50.4, 26.2) · Gelman Stonehand — Stormwind, Dwarven District (59.4, 37.8)",
                textZH = "Geofram Bouldertoe — 铁炉堡, 大熔炉 (50.4, 26.2) · Gelman Stonehand — 暴风城, 矮人区 (59.4, 37.8)",
                shortFR = "Geofram Bouldertoe (Forgefer 50, 26) / Gelman Stonehand (Hurlevent 59, 38)",
                shortEN = "Geofram Bouldertoe (Ironforge 50, 26) / Gelman Stonehand (Stormwind 59, 38)",
                shortZH = "Geofram Bouldertoe (铁炉堡 50, 26) / Gelman Stonehand (暴风城 59, 38)",
                pins = {
                    { mapID = 1455, x = 50.4, y = 26.2, npc = "Geofram Bouldertoe", zoneFR = "Forgefer — La Grande Forge", zoneEN = "Ironforge — The Great Forge", zoneZH = "铁炉堡 — 大熔炉" },
                    { mapID = 1453, x = 59.4, y = 37.8, npc = "Gelman Stonehand", zoneFR = "Hurlevent — Quartier des Nains", zoneEN = "Stormwind — Dwarven District", zoneZH = "暴风城 — 矮人区" }
                }
            }
        },
        Horde = {
            capital = {
                textFR = "Makaru — Orgrimmar, Vallée de l'Honneur (73.0, 27.0) · Brom Killian — Fossoyeuse, Quartier de la Guerre (55.8, 37.0) · Brek Stonehoof — Pitons-du-Tonnerre (34.6, 57.6)",
                textEN = "Makaru — Orgrimmar, Valley of Honor (73.0, 27.0) · Brom Killian — Undercity, War Quarter (55.8, 37.0) · Brek Stonehoof — Thunder Bluff (34.6, 57.6)",
                textZH = "Makaru — 奥格瑞玛, 荣誉谷 (73.0, 27.0) · Brom Killian — 幽暗城, 军事区 (55.8, 37.0) · Brek Stonehoof — 雷霆崖 (34.6, 57.6)",
                shortFR = "Makaru (Orgrimmar 73, 27) / Brom Killian (Fossoyeuse 56, 37)",
                shortEN = "Makaru (Orgrimmar 73, 27) / Brom Killian (Undercity 56, 37)",
                shortZH = "Makaru (奥格瑞玛 73, 27) / Brom Killian (幽暗城 56, 37)",
                pins = {
                    { mapID = 1454, x = 73.0, y = 27.0, npc = "Makaru", zoneFR = "Orgrimmar — Vallée de l'Honneur", zoneEN = "Orgrimmar — Valley of Honor", zoneZH = "奥格瑞玛 — 荣誉谷" },
                    { mapID = 1458, x = 55.8, y = 37.0, npc = "Brom Killian", zoneFR = "Fossoyeuse — Quartier de la Guerre", zoneEN = "Undercity — War Quarter", zoneZH = "幽暗城 — 军事区" },
                    { mapID = 1456, x = 34.6, y = 57.6, npc = "Brek Stonehoof", zoneFR = "Les Pitons-du-Tonnerre — Plateau central", zoneEN = "Thunder Bluff — Central Rise", zoneZH = "雷霆崖 — 中央高台" }
                }
            }
        }
    },
    ["Joaillerie"] = {
        Alliance = {
            capital = {
                textFR = "Farii — L'Exodar, Salon de Cristal (44.8, 24.6) · Theresa Denman — Hurlevent, Place du Commerce (63.6, 61.6) · Hanner Gembold — Forgefer (51.0, 26.0)",
                textEN = "Farii — The Exodar, Crystal Hall (44.8, 24.6) · Theresa Denman — Stormwind, Trade District (63.6, 61.6) · Hanner Gembold — Ironforge (51.0, 26.0)",
                textZH = "Farii — 埃索达, 水晶大厅 (44.8, 24.6) · Theresa Denman — 暴风城, 贸易区 (63.6, 61.6) · Hanner Gembold — 铁炉堡 (51.0, 26.0)",
                shortFR = "Farii (Exodar 45, 25) / Theresa Denman (Hurlevent 64, 62)",
                shortEN = "Farii (Exodar 45, 25) / Theresa Denman (Stormwind 64, 62)",
                shortZH = "Farii (Exodar 45, 25) / Theresa Denman (暴风城 64, 62)",
                pins = {
                    { mapID = 1947, x = 44.8, y = 24.6, npc = "Farii", zoneFR = "L'Exodar — Salon de Cristal", zoneEN = "The Exodar — Crystal Hall", zoneZH = "埃索达 — 水晶大厅" },
                    { mapID = 1453, x = 63.6, y = 61.6, npc = "Theresa Denman", zoneFR = "Hurlevent — Place du Commerce", zoneEN = "Stormwind — Trade District", zoneZH = "暴风城 — 贸易区" }
                }
            }
        },
        Horde = {
            capital = {
                textFR = "Kalinda — Lune-d'Argent, Promenade des Anciens (90.4, 74.0) · Lugrah — Orgrimmar, Vallée de l'Honneur (72.4, 34.4)",
                textEN = "Kalinda — Silvermoon City, Walk of Elders (90.4, 74.0) · Lugrah — Orgrimmar, Valley of Honor (72.4, 34.4)",
                textZH = "Kalinda — 银月城, 长者步道 (90.4, 74.0) · Lugrah — 奥格瑞玛, 荣誉谷 (72.4, 34.4)",
                shortFR = "Kalinda (Lune-d'Argent 90, 74) / Lugrah (Orgrimmar 72, 34)",
                shortEN = "Kalinda (Silvermoon 90, 74) / Lugrah (Orgrimmar 72, 34)",
                shortZH = "Kalinda (Silvermoon 90, 74) / Lugrah (奥格瑞玛 72, 34)",
                pins = {
                    { mapID = 1954, x = 90.4, y = 74.0, npc = "Kalinda", zoneFR = "Lune-d'Argent — Promenade des Anciens", zoneEN = "Silvermoon — Walk of Elders", zoneZH = "Silvermoon — 长者步道" },
                    { mapID = 1454, x = 72.4, y = 34.4, npc = "Lugrah", zoneFR = "Orgrimmar — Vallée de l'Honneur", zoneEN = "Orgrimmar — Valley of Honor", zoneZH = "奥格瑞玛 — 荣誉谷" }
                }
            }
        }
    },
    ["Calligraphie"] = {
        Alliance = {
            capital = {
                textFR = "Catarina Stanford — Hurlevent, Quartier des Mages (49.8, 74.8) · Elise Brightletter — Forgefer, Grande Forge (60.6, 44.8) · Feyden Darkin — Darnassus (58.8, 14.4)",
                textEN = "Catarina Stanford — Stormwind, Mage Quarter (49.8, 74.8) · Elise Brightletter — Ironforge, Great Forge (60.6, 44.8) · Feyden Darkin — Darnassus (58.8, 14.4)",
                textZH = "Catarina Stanford — 暴风城, 法师区 (49.8, 74.8) · Elise Brightletter — 铁炉堡, 大熔炉 (60.6, 44.8) · Feyden Darkin — 达纳苏斯 (58.8, 14.4)",
                shortFR = "Catarina Stanford (Hurlevent 50, 75) / Elise Brightletter (Forgefer 61, 45)",
                shortEN = "Catarina Stanford (Stormwind 50, 75) / Elise Brightletter (Ironforge 61, 45)",
                shortZH = "Catarina Stanford (暴风城 50, 75) / Elise Brightletter (铁炉堡 61, 45)",
                pins = {
                    { mapID = 1453, x = 49.8, y = 74.8, npc = "Catarina Stanford", zoneFR = "Hurlevent — Quartier des Mages", zoneEN = "Stormwind — Mage Quarter", zoneZH = "暴风城 — 法师区" },
                    { mapID = 1455, x = 60.6, y = 44.8, npc = "Elise Brightletter", zoneFR = "Forgefer — La Grande Forge", zoneEN = "Ironforge — The Great Forge", zoneZH = "铁炉堡 — 大熔炉" },
                    { mapID = 1457, x = 58.8, y = 14.4, npc = "Feyden Darkin", zoneFR = "Darnassus — Terrasse des Artisans", zoneEN = "Darnassus — Craftsmen's Terrace", zoneZH = "达纳苏斯 — 工匠区" }
                }
            }
        },
        Horde = {
            capital = {
                textFR = "Nerog — Orgrimmar, La Herse (55.2, 41.6) · Margaux Parchley — Fossoyeuse, Quartier de la Magie (61.0, 58.4) · Poshken Hardbinder — Pitons-du-Tonnerre (28.6, 20.8)",
                textEN = "Nerog — Orgrimmar, The Drag (55.2, 41.6) · Margaux Parchley — Undercity, Magic Quarter (61.0, 58.4) · Poshken Hardbinder — Thunder Bluff (28.6, 20.8)",
                textZH = "Nerog — 奥格瑞玛, 怒焰裂谷 (55.2, 41.6) · Margaux Parchley — 幽暗城, 魔法区 (61.0, 58.4) · Poshken Hardbinder — 雷霆崖 (28.6, 20.8)",
                shortFR = "Nerog (Orgrimmar 55, 42) / Margaux Parchley (Fossoyeuse 61, 58)",
                shortEN = "Nerog (Orgrimmar 55, 42) / Margaux Parchley (Undercity 61, 58)",
                shortZH = "Nerog (奥格瑞玛 55, 42) / Margaux Parchley (幽暗城 61, 58)",
                pins = {
                    { mapID = 1454, x = 55.2, y = 41.6, npc = "Nerog", zoneFR = "Orgrimmar — La Herse", zoneEN = "Orgrimmar — The Drag", zoneZH = "奥格瑞玛 — 怒焰裂谷" },
                    { mapID = 1458, x = 61.0, y = 58.4, npc = "Margaux Parchley", zoneFR = "Fossoyeuse — Quartier de la Magie", zoneEN = "Undercity — Magic Quarter", zoneZH = "幽暗城 — 魔法区" },
                    { mapID = 1456, x = 28.6, y = 20.8, npc = "Poshken Hardbinder", zoneFR = "Les Pitons-du-Tonnerre — Plateau des Esprits", zoneEN = "Thunder Bluff — Spirit Rise", zoneZH = "雷霆崖 — 灵魂高台" }
                }
            }
        }
    }
}
CT.TrainerLocations["Blacksmithing"] = CT.TrainerLocations["Forge"]
CT.TrainerLocations["Alchemy"] = CT.TrainerLocations["Alchimie"]
CT.TrainerLocations["Engineering"] = CT.TrainerLocations["Ingénierie"]
CT.TrainerLocations["Tailoring"] = CT.TrainerLocations["Couture"]
CT.TrainerLocations["Leatherworking"] = CT.TrainerLocations["Travail du cuir"]
CT.TrainerLocations["Enchanting"] = CT.TrainerLocations["Enchantement"]
CT.TrainerLocations["Cooking"] = CT.TrainerLocations["Cuisine"]
CT.TrainerLocations["First Aid"] = CT.TrainerLocations["Secourisme"]
CT.TrainerLocations["Mining"] = CT.TrainerLocations["Minage"]
CT.TrainerLocations["Jewelcrafting"] = CT.TrainerLocations["Joaillerie"]
CT.TrainerLocations["Inscription"] = CT.TrainerLocations["Calligraphie"]

CT.GuideBrackets = {
    ["Forge"] = {
        { min = 1,   max = 30,  itemID = 2862,  recipe = "Pierre à aiguiser brute",       alt = "Rough Sharpening Stone",    source = "Maître (1)",   mats = "1x Pierre brute" , recipeZH = "劣质磨刀石", sourceZH = "训练师 (1)", matsZH = "1x 粗石" },
        { min = 30,  max = 65,  itemID = 3470,  recipe = "Silex à aiguiser brut",         altFR = "Pierre de lest brute",    alt = "Rough Grinding Stone",      source = "Maître (25)",  mats = "2x Pierre brute" , recipeZH = "劣质砂轮", sourceZH = "训练师 (25)", matsZH = "2x 粗石" },
        { min = 65,  max = 75,  itemID = 2851,  recipe = "Ceinture en anneaux de cuivre", alt = "Copper Chain Belt",         source = "Maître (30)",  mats = "6x Barre de cuivre" , recipeZH = "铜质链甲腰带", sourceZH = "训练师 (30)", matsZH = "6x 铜锭" },
        { min = 75,  max = 87,  itemID = 3478,  recipe = "Silex à aiguiser grossier",     altFR = "Pierre de lest grossière", alt = "Coarse Grinding Stone",    source = "Maître (50)",  mats = "2x Pierre grossière" , recipeZH = "粗制砂轮", sourceZH = "训练师 (50)", matsZH = "2x 粗糙石" },
        { min = 87,  max = 110, itemID = 2857,  recipe = "Ceinture runique en cuivre",    alt = "Runed Copper Belt",         source = "Maître (45)",  mats = "10x Barre de cuivre" , recipeZH = "铜质符文腰带", sourceZH = "训练师 (45)", matsZH = "10x 铜锭" },
        { min = 110, max = 125, itemID = 2865,  recipe = "Jambières grossières en bronze", altFR = "Jambières brutes en bronze", alt = "Rough Bronze Leggings", source = "Maître (80)",  mats = "6x Barre de bronze" , recipeZH = "劣质青铜护腿", sourceZH = "训练师 (80)", matsZH = "6x 青铜锭" },
        { min = 125, max = 140, itemID = 3486,  recipe = "Silex à aiguiser lourd",        altFR = "Pierre de lest lourde",   alt = "Heavy Grinding Stone",      source = "Maître (100)", mats = "3x Pierre lourde" , recipeZH = "重砂轮", sourceZH = "训练师 (100)", matsZH = "3x 重石" },
        { min = 140, max = 150, itemID = 2868,  recipe = "Brassards guillochés en bronze", altFR = "Brassards à motifs en bronze", alt = "Patterned Bronze Bracers", source = "Maître (95)", mats = "5x Barre de bronze, 2x Silex à aiguiser grossier" , recipeZH = "青铜花纹护腕", sourceZH = "训练师 (95)", matsZH = "5x 青铜锭, 2x 粗糙砂轮" },
        { min = 150, max = 165, itemID = 3852,  recipe = "Destructeur en fer doré",       altFR = "Destructeur doré en fer", alt = "Golden Iron Destroyer",     source = "Maître (140)", mats = "Barres de fer" , recipeZH = "碎铁金锤", sourceZH = "训练师 (140)", matsZH = "铁锭" },
        { min = 165, max = 190, itemID = 3835,  recipe = "Brassards en fer émeraude",     altFR = "Brassards verts en fer",  alt = "Green Iron Bracers",        source = "Maître (140)", mats = "6x Barre de fer, 1x Teinture verte" , recipeZH = "绿铁护腕", sourceZH = "训练师 (140)", matsZH = "6x 铁锭, 1x 绿色染料" },
        { min = 190, max = 200, itemID = 6040,  recipe = "Brassards en écailles dorées",  altFR = "Brassards dorés en écailles", alt = "Golden Scale Bracers",  source = "Maître (160)", mats = "5x Barre d'acier, 2x Silex à aiguiser lourd" , recipeZH = "黄金鳞甲护腕", sourceZH = "训练师 (160)", matsZH = "5x 钢锭, 2x 重砂轮" },
        { min = 200, max = 210, itemID = 7966,  recipe = "Silex à aiguiser solide",       altFR = "Pierre de lest solide",   alt = "Solid Grinding Stone",      source = "Maître (175)", mats = "4x Pierre solide" , recipeZH = "坚固的砂轮", sourceZH = "训练师 (175)", matsZH = "4x 坚固石" },
        { min = 210, max = 225, itemID = 7919,  recipe = "Gantelets lourds en mithril",   alt = "Heavy Mithril Gauntlet",    source = "Maître (180)", mats = "6x Barre de mithril, 4x Tisse-mage" , recipeZH = "重型秘银手套", sourceZH = "训练师 (180)", matsZH = "6x 秘银锭, 4x 魔纹布" },
        { min = 225, max = 235, itemID = 7930,  recipe = "Cuirasse lourde en mithril",    altFR = "Epaulières en écailles de mithril", alt = "Heavy Mithril Breastplate", source = "Maître (205)", mats = "16x Barre de mithril" , recipeZH = "重型秘银胸甲", sourceZH = "训练师 (205)", matsZH = "16x 秘银锭" },
        { min = 235, max = 250, itemID = 7931,  recipe = "Camail en mithril",             altFR = "Coiffe en mithril",       alt = "Mithril Coif",              source = "Maître (205)", mats = "10x Barre de mithril, 6x Tisse-mage" , recipeZH = "秘银罩帽", sourceZH = "训练师 (205)", matsZH = "10x 秘银锭, 6x 魔纹布" },
        { min = 250, max = 260, itemID = 12404, recipe = "Pierre à aiguiser dense",       altFR = "Silex à aiguiser dense",  alt = "Dense Sharpening Stone",    source = "Maître (225)", mats = "1x Pierre dense" , recipeZH = "致密磨刀石", sourceZH = "训练师 (225)", matsZH = "1x 致密石" },
        { min = 260, max = 275, itemID = 12406, recipe = "Brassards en thorium",          altFR = "Ceinture en thorium",     alt = "Thorium Bracers",           source = "Vendeur / Butin (ou Ceinture en thorium)", mats = "12x Barre de thorium" , recipeZH = "瑟银腰带", sourceZH = "商人 / 掉落 (或 Ceinture en thorium)", matsZH = "12x 瑟银锭" },
        { min = 275, max = 300, itemID = 12409, recipe = "Bottes en thorium",             alt = "Thorium Boots",             source = "Vendeur / Butin", mats = "Barres de thorium" , recipeZH = "瑟银长靴", sourceZH = "商人 / 掉落", matsZH = "瑟银锭" }
    },
    ["Minage"] = {
        { min = 1,   max = 65,  itemID = 2840,  recipe = "Fondre le cuivre",      altFR = "Fonte du cuivre",      alt = "Smelt Copper",     source = "Maître (1)",   mats = "1x Minerai de cuivre" , recipeZH = "铜锭", sourceZH = "训练师 (1)", matsZH = "1x 铜矿石" },
        { min = 65,  max = 75,  itemID = 3576,  recipe = "Fondre l'étain",        altFR = "Fonte de l'étain",     alt = "Smelt Tin",        source = "Maître (65)",  mats = "1x Minerai d'étain" , recipeZH = "锡锭", sourceZH = "训练师 (65)", matsZH = "1x 锡矿石" },
        { min = 75,  max = 100, itemID = 2841,  recipe = "Fondre le bronze",      altFR = "Fonte du bronze",      alt = "Smelt Bronze",     source = "Maître (65)",  mats = "1x Cuivre + 1x Étain" , recipeZH = "青铜锭", sourceZH = "训练师 (65)", matsZH = "1x 铜 + 1x 锡" },
        { min = 100, max = 125, itemID = 2842,  recipe = "Fondre l'argent",       altFR = "Fonte de l'argent",    alt = "Smelt Silver",     source = "Maître (75)",  mats = "1x Minerai d'argent" , recipeZH = "银锭", sourceZH = "训练师 (75)", matsZH = "1x 银矿石" },
        { min = 125, max = 155, itemID = 3575,  recipe = "Fondre le fer",         altFR = "Fonte du fer",         alt = "Smelt Iron",       source = "Maître (125)", mats = "1x Minerai de fer" , recipeZH = "铁锭", sourceZH = "训练师 (125)", matsZH = "1x 铁矿石" },
        { min = 155, max = 165, itemID = 3577,  recipe = "Fondre l'or",           altFR = "Fonte de l'or",        alt = "Smelt Gold",       source = "Maître (155)", mats = "1x Minerai d'or" , recipeZH = "金锭", sourceZH = "训练师 (155)", matsZH = "1x 金矿石" },
        { min = 165, max = 175, itemID = 3859,  recipe = "Fondre l'acier",        altFR = "Fonte de l'acier",     alt = "Smelt Steel",      source = "Maître (165)", mats = "1x Barre de fer + 1x Charbon" , recipeZH = "钢锭", sourceZH = "训练师 (165)", matsZH = "1x 铁锭 + 1x 煤" },
        { min = 175, max = 230, itemID = 3860,  recipe = "Fondre le mithril",     altFR = "Fonte du mithril",     alt = "Smelt Mithril",    source = "Maître (175)", mats = "1x Minerai de mithril" , recipeZH = "秘银锭", sourceZH = "训练师 (175)", matsZH = "1x 秘银矿石" },
        { min = 230, max = 250, itemID = 6037,  recipe = "Fondre le vrai-argent", altFR = "Fonte du vrai-argent", alt = "Smelt Truesilver", source = "Maître (230)", mats = "1x Minerai de vrai-argent" , recipeZH = "真银锭", sourceZH = "训练师 (230)", matsZH = "1x 真银矿石" },
        { min = 250, max = 290, itemID = 12359, recipe = "Fondre le thorium",     altFR = "Fonte du thorium",     alt = "Smelt Thorium",    source = "Maître (250)", mats = "1x Minerai de thorium" , recipeZH = "瑟银锭", sourceZH = "训练师 (250)", matsZH = "1x 瑟银矿石" }
    },
    ["Alchimie"] = {
        { min = 1,   max = 60,  itemID = 118,   recipe = "Potion de soins mineure",       altFR = "Elixir de défense mineure", alt = "Minor Healing Potion",    source = "Maître (1)",   mats = "1x Pacifique, 1x Feuillargent" , recipeZH = "初级治疗药水", sourceZH = "训练师 (1)", matsZH = "1x 宁静药草, 1x 银叶草" },
        { min = 60,  max = 90,  itemID = 858,   recipe = "Potion de soins inférieure",    alt = "Lesser Healing Potion",     source = "Maître (55)",  mats = "1x Potion de soins mineure, 1x Eglantine" , recipeZH = "次级治疗药水", sourceZH = "训练师 (55)", matsZH = "1x 初级治疗药水, 1x 野玫瑰" },
        { min = 90,  max = 110, itemID = 3383,  recipe = "Elixir de Sagesse",             alt = "Elixir of Wisdom",          source = "Maître (90)",  mats = "1x Mage royal, 2x Eglantine" , recipeZH = "智慧药剂", sourceZH = "训练师 (90)", matsZH = "1x 皇族药草, 2x 野玫瑰" },
        { min = 110, max = 140, itemID = 929,   recipe = "Potion de soins",               alt = "Healing Potion",            source = "Maître (110)", mats = "1x Doulourante, 1x Eglantine" , recipeZH = "治疗药水", sourceZH = "训练师 (110)", matsZH = "1x 痛苦药草, 1x 野玫瑰" },
        { min = 140, max = 155, itemID = 3385,  recipe = "Potion de mana inférieure",     alt = "Lesser Mana Potion",        source = "Maître (120)", mats = "1x Mage royal, 1x Etouffante" , recipeZH = "次级法力药水", sourceZH = "训练师 (120)", matsZH = "1x 皇族药草, 1x 窒息草" },
        { min = 155, max = 185, itemID = 1710,  recipe = "Potion de soins supérieure",    alt = "Greater Healing Potion",    source = "Maître (155)", mats = "1x Vietérule, 1x Sang-royal" , recipeZH = "强效治疗药水", sourceZH = "训练师 (155)", matsZH = "1x 紫莲, 1x 王室之血" },
        { min = 185, max = 210, itemID = 8949,  recipe = "Elixir d'Agilité",              alt = "Elixir of Agility",         source = "Maître (185)", mats = "1x Etouffante, 1x Dorépine" , recipeZH = "敏捷药剂", sourceZH = "训练师 (185)", matsZH = "1x 窒息草, 1x 金棘草" },
        { min = 210, max = 215, itemID = 8951,  recipe = "Élixir de défense",             altFR = "Elixir de Défense supérieure", alt = "Elixir of Greater Defense", source = "Maître (195)", mats = "1x Aciérite sauvage, 1x Dorépine" , recipeZH = "强效防御药剂", sourceZH = "训练师 (195)", matsZH = "1x 野生硬铁, 1x 金棘草" },
        { min = 215, max = 230, itemID = 3928,  recipe = "Potion de soins excellente",    alt = "Superior Healing Potion",   source = "Maître (215)", mats = "1x Soleillette, 1x Moustache de Khadgar" , recipeZH = "优质治疗药水", sourceZH = "训练师 (215)", matsZH = "1x 太阳草, 1x 卡德加的胡须" },
        { min = 230, max = 250, itemID = 9154,  recipe = "Breuvage de détection des morts-vivants", altFR = "Elixir de détection des morts-vivants", alt = "Elixir of Detect Undead", source = "Maître (230)", mats = "1x Larmes d'Arthas" , recipeZH = "侦测亡灵药剂", sourceZH = "训练师 (230)", matsZH = "1x 阿尔萨斯之泪" },
        { min = 250, max = 265, itemID = 9187,  recipe = "Elixir d'Agilité supérieure",   alt = "Elixir of Greater Agility", source = "Maître (240)", mats = "1x Soleillette, 1x Dorépine" , recipeZH = "强效敏捷药剂", sourceZH = "训练师 (240)", matsZH = "1x 太阳草, 1x 金棘草" },
        { min = 265, max = 285, itemID = 13443, recipe = "Potion de mana excellente",     alt = "Superior Mana Potion",      source = "Vendeur : Ulthir (Darnassus) / Algernon (Fossoyeuse)", mats = "2x Soleillette, 2x Aveuglette" , recipeZH = "优质法力药水", sourceZH = "商人 : Ulthir (达纳苏斯) / Algernon (幽暗城)", matsZH = "2x 太阳草, 2x 瞎眼草" },
        { min = 285, max = 300, itemID = 13446, recipe = "Potion de soins majeure",       alt = "Major Healing Potion",      source = "Vendeur : Evie Whirlbrew à Berceau-de-l'Hiver (Winterspring)", mats = "2x Sansam doré, 1x Sauge-argent des montagnes" , recipeZH = "特效治疗药水", sourceZH = "商人 : Evie Whirlbrew 在 冬泉谷 (冬泉谷)", matsZH = "2x 黄金参, 1x 山鼠草" }
    },
    ["Ingénierie"] = {
        { min = 1,   max = 40,  itemID = 4357,  recipe = "Poudre d'explosion basique",    altFR = "Poudre d'explosion brute", alt = "Rough Blasting Powder",    source = "Maître (1)",   mats = "1x Pierre brute" , recipeZH = "劣质火药", sourceZH = "训练师 (1)", matsZH = "1x 粗石" },
        { min = 40,  max = 50,  itemID = 4359,  recipe = "Poignée de boulons en cuivre",  alt = "Handful of Copper Bolts",   source = "Maître (30)",  mats = "1x Barre de cuivre" , recipeZH = "一把螺栓", sourceZH = "训练师 (30)", matsZH = "1x 铜锭" },
        { min = 50,  max = 51,  itemID = 6219,  recipe = "Clé plate",                     alt = "Arclight Spanner",          source = "Maître (50)",  mats = "6x Barre de cuivre (Outil requis !)" , recipeZH = "弧光扳手", sourceZH = "训练师 (50)", matsZH = "6x 铜锭（需要工具！）" },
        { min = 51,  max = 65,  itemID = 4361,  recipe = "Tube en cuivre",                alt = "Copper Tube",               source = "Maître (50)",  mats = "2x Barre de cuivre" , recipeZH = "弯曲的铜管", sourceZH = "训练师 (50)", matsZH = "2x 铜锭" },
        { min = 65,  max = 75,  itemID = 4363,  recipe = "Modulateur en cuivre",          alt = "Copper Modulator",          source = "Maître (65)",  mats = "2x Poignée de boulons en cuivre, 1x Barre de cuivre, 2x Étoffe de lin" , recipeZH = "损坏的调节器", sourceZH = "训练师 (65)", matsZH = "2x 一把铜螺栓, 1x 铜锭, 2x 亚麻布" },
        { min = 75,  max = 90,  itemID = 4364,  recipe = "Poudre d'explosion grossière",  alt = "Coarse Blasting Powder",    source = "Maître (75)",  mats = "1x Pierre grossière" , recipeZH = "粗制火药粉", sourceZH = "训练师 (75)", matsZH = "1x 粗糙石" },
        { min = 90,  max = 100, itemID = 4365,  recipe = "Dynamite grossière",            alt = "Coarse Dynamite",           source = "Maître (75)",  mats = "3x Poudre grossière, 1x Étoffe de lin" , recipeZH = "粗制炸药", sourceZH = "训练师 (75)", matsZH = "3x 粗糙炸药粉, 1x 亚麻布" },
        { min = 100, max = 110, itemID = 6712,  recipe = "Serrure d'entraînement",        altFR = "Lunettes de tigre volant", alt = "Practice Lock",             source = "Maître (100)", mats = "1x Barre de bronze, 2x Poignée de boulons en cuivre, 1x Flux faible" , recipeZH = "发条盒", sourceZH = "训练师 (100)", matsZH = "1x 青铜锭, 2x 一把铜螺栓, 1x 弱效助熔剂" },
        { min = 110, max = 125, itemID = 4371,  recipe = "Tube en bronze",                alt = "Bronze Tube",               source = "Maître (105)", mats = "2x Barre de bronze" , recipeZH = "青铜管", sourceZH = "训练师 (105)", matsZH = "2x 青铜锭" },
        { min = 125, max = 145, itemID = 4377,  recipe = "Poudre d'explosion majeure",    altFR = "Poudre d'explosion lourde", alt = "Heavy Blasting Powder",   source = "Maître (125)", mats = "1x Pierre lourde" , recipeZH = "烈性火药", sourceZH = "训练师 (125)", matsZH = "1x 重石" },
        { min = 145, max = 150, itemID = 4375,  recipe = "Bidule bourdonnant en bronze",  altFR = "Structure en bronze",      alt = "Whirring Bronze Gizmo",     source = "Maître (125)", mats = "2x Barre de bronze, 1x Étoffe de laine" , recipeZH = "高速青铜齿轮", sourceZH = "训练师 (125)", matsZH = "2x 青铜锭, 1x 羊毛布" },
        { min = 150, max = 175, itemID = 4390,  recipe = "Grenade en fer",                altFR = "Mouton explosif",         alt = "Iron Grenade",              source = "Maître (150)", mats = "1x Barre de fer, 1x Poudre lourde, 1x Étoffe de soie" , recipeZH = "铁皮手雷", sourceZH = "训练师 (150)", matsZH = "1x 铁锭, 1x 重炸药粉, 1x 丝绸" },
        { min = 175, max = 195, itemID = 10505, recipe = "Poudre noire solide",           altFR = "Poudre d'explosion solide", alt = "Solid Blasting Powder",   source = "Maître (175)", mats = "2x Pierre solide" , recipeZH = "实心炸药", sourceZH = "训练师 (175)", matsZH = "2x 坚固石" },
        { min = 195, max = 200, itemID = 10559, recipe = "Tube en mithril",               alt = "Mithril Tube",              source = "Maître (195)", mats = "3x Barre de mithril" , recipeZH = "秘银管", sourceZH = "训练师 (195)", matsZH = "3x 秘银锭" },
        { min = 200, max = 216, itemID = 10560, recipe = "Déclencheur instable",          alt = "Unstable Trigger",          source = "Maître (200)", mats = "1x Barre de mithril, 1x Tisse-mage, 1x Poudre solide" , recipeZH = "不牢固的扳机", sourceZH = "训练师 (200)", matsZH = "1x 秘银锭, 1x 魔纹布, 1x 坚固炸药粉" },
        { min = 216, max = 238, itemID = 10561, recipe = "Caisse en mithril",             altFR = "Cylindre en mithril",     alt = "Mithril Casing",            source = "Maître (215)", mats = "3x Barre de mithril" , recipeZH = "秘银外壳", sourceZH = "训练师 (215)", matsZH = "3x 秘银锭" },
        { min = 238, max = 250, itemID = 10562, recipe = "Bombe explosive",               altFR = "Bombe à grande puissance", alt = "Hi-Explosive Bomb",        source = "Maître (235)", mats = "2x Caisse en mithril, 1x Déclencheur" , recipeZH = "高爆炸弹", sourceZH = "训练师 (235)", matsZH = "2x 秘银外壳, 1x 扳机" },
        { min = 250, max = 260, itemID = 15992, recipe = "Poudre d'explosion dense",      alt = "Dense Blasting Powder",     source = "Maître (250)", mats = "2x Pierre dense" , recipeZH = "致密炸药粉", sourceZH = "训练师 (250)", matsZH = "2x 致密石" },
        { min = 260, max = 285, itemID = 15994, recipe = "Rouage en thorium",             altFR = "Bidule en thorium",       alt = "Thorium Widget",            source = "Vendeur : Sovik (Orgrimmar) / Gearcutter (Forgefer) / Xizzer (Berceau-de-l'Hiver)", mats = "3x Barre de thorium, 1x Étoffe runique" , recipeZH = "瑟银零件", sourceZH = "商人 : Sovik (奥格瑞玛) / Gearcutter (铁炉堡) / Xizzer (冬泉谷)", matsZH = "3x 瑟银锭, 1x 符文布" },
        { min = 285, max = 300, itemID = 15997, recipe = "Obus en thorium",               alt = "Thorium Shells",            source = "Vendeur : Xizzer Fizzbolt à Berceau-de-l'Hiver", mats = "2x Barre de thorium, 1x Poudre dense" , recipeZH = "瑟银弹", sourceZH = "商人 : Xizzer Fizzbolt 在 冬泉谷", matsZH = "2x 瑟银锭, 1x 致密炸药粉" }
    },
    ["Couture"] = {
        { min = 1,   max = 45,  itemID = 2996,  recipe = "Rouleau d'étoffe en lin",       altFR = "Rouleau d'étoffe de lin", alt = "Bolt of Linen Cloth",       source = "Maître (1)",   mats = "2x Étoffe de lin" , recipeZH = "亚麻布卷", sourceZH = "训练师 (1)", matsZH = "2x 亚麻布" },
        { min = 45,  max = 70,  itemID = 4307,  recipe = "Gants en lin épais",            altFR = "Gants en lin lourd",      alt = "Heavy Linen Gloves",        source = "Maître (25)",  mats = "2x Rouleau de lin" , recipeZH = "高级亚麻手套", sourceZH = "训练师 (25)", matsZH = "2x 亚麻卷" },
        { min = 70,  max = 75,  itemID = 2580,  recipe = "Cape en lin renforcé",          alt = "Reinforced Linen Cape",     source = "Maître (45)",  mats = "2x Rouleau de lin" , recipeZH = "强化亚麻斗篷", sourceZH = "训练师 (45)", matsZH = "2x 亚麻卷" },
        { min = 75,  max = 100, itemID = 2997,  recipe = "Rouleau d'étoffe de laine",     alt = "Bolt of Woolen Cloth",      source = "Maître (55)",  mats = "3x Étoffe de laine" , recipeZH = "毛布卷", sourceZH = "训练师 (55)", matsZH = "3x 羊毛布" },
        { min = 100, max = 110, itemID = 2587,  recipe = "Chemise grise en laine",        alt = "Gray Woolen Shirt",         source = "Maître (70)",  mats = "2x Rouleau de laine" , recipeZH = "灰色毛纺衬衣", sourceZH = "训练师 (70)", matsZH = "2x 羊毛卷" },
        { min = 110, max = 125, itemID = 4314,  recipe = "Épaulières à double couture en laine", altFR = "Epaulières à double couture en laine", alt = "Double-stitched Woolen Shoulders", source = "Maître (85)", mats = "3x Rouleau de laine" , recipeZH = "双线毛纺护肩", sourceZH = "训练师 (85)", matsZH = "3x 羊毛卷" },
        { min = 125, max = 145, itemID = 4305,  recipe = "Rouleau d'étoffe de soie",      alt = "Bolt of Silk Cloth",        source = "Maître (100)", mats = "4x Étoffe de soie" , recipeZH = "丝绸卷", sourceZH = "训练师 (100)", matsZH = "4x 丝绸" },
        { min = 145, max = 160, itemID = 7048,  recipe = "Chaperon azur en soie",         alt = "Azure Silk Hood",           source = "Maître (115)", mats = "2x Rouleau de soie, 2x Teinture bleue" , recipeZH = "碧蓝丝质头巾", sourceZH = "训练师 (115)", matsZH = "2x 丝绸卷, 2x 蓝色染料" },
        { min = 160, max = 175, itemID = 7050,  recipe = "Bandeau en soie",               alt = "Silk Headband",             source = "Maître (125)", mats = "3x Rouleau de soie" , recipeZH = "丝质头带", sourceZH = "训练师 (125)", matsZH = "3x 丝绸卷" },
        { min = 175, max = 185, itemID = 4339,  recipe = "Rouleau de tisse-mage",         altFR = "Rouleau d'étoffe de mage", alt = "Bolt of Mageweave",        source = "Maître (140)", mats = "5x Tisse-mage" , recipeZH = "魔纹布卷", sourceZH = "训练师 (140)", matsZH = "5x 魔纹布" },
        { min = 185, max = 205, itemID = 7058,  recipe = "Gilet cramoisi en soie",        alt = "Crimson Silk Vest",         source = "Maître (150)", mats = "4x Rouleau de soie, 2x Teinture rouge" , recipeZH = "深红丝质外衣", sourceZH = "训练师 (150)", matsZH = "4x 丝绸卷, 2x 红色染料" },
        { min = 205, max = 215, itemID = 7062,  recipe = "Culotte cramoisie en soie",     alt = "Crimson Silk Pantaloons",   source = "Maître (160)", mats = "4x Rouleau de soie, 2x Teinture rouge" , recipeZH = "深红丝质马裤", sourceZH = "训练师 (160)", matsZH = "4x 丝绸卷, 2x 红色染料" },
        { min = 215, max = 240, itemID = 10003, recipe = "Gants noirs en tisse-mage",     altFR = "Gants noirs en étoffe de mage", alt = "Black Mageweave Gloves", source = "Maître (180)", mats = "2x Rouleau de tisse-mage" , recipeZH = "黑色魔纹手套", sourceZH = "训练师 (180)", matsZH = "2x 魔纹布卷" },
        { min = 240, max = 250, itemID = 10024, recipe = "Bandeau noir en tisse-mage",    altFR = "Bandeau noir en étoffe de mage", alt = "Black Mageweave Headband", source = "Maître (190)", mats = "3x Rouleau de tisse-mage" , recipeZH = "黑色魔纹头带", sourceZH = "训练师 (190)", matsZH = "3x 魔纹布卷" },
        { min = 250, max = 260, itemID = 14048, recipe = "Rouleau d'étoffe runique",      alt = "Bolt of Runecloth",         source = "Maître (205)", mats = "5x Étoffe runique" , recipeZH = "符文布卷", sourceZH = "训练师 (205)", matsZH = "5x 符文布" },
        { min = 260, max = 280, itemID = 13856, recipe = "Ceinture en étoffe runique",    alt = "Runecloth Belt",            source = "Maître (210)", mats = "3x Rouleau d'étoffe runique" , recipeZH = "符文布腰带", sourceZH = "训练师 (210)", matsZH = "3x 符文布卷" },
        { min = 280, max = 300, itemID = 13863, recipe = "Gants en étoffe runique",       alt = "Runecloth Gloves",          source = "Maître (230) / Vendeur Qia (Berceau-de-l'Hiver)", mats = "4x Rouleau d'étoffe runique, 4x Cuir robuste" , recipeZH = "符文布手套", sourceZH = "训练师 (230) / 商人 Qia (冬泉谷)", matsZH = "4x 符文布卷, 4x 硬甲皮" }
    },
    ["Travail du cuir"] = {
        { min = 1,   max = 35,  itemID = 2318,  recipe = "Cuir léger",                    alt = "Light Leather",             source = "Maître (1)",   mats = "3x Débris de cuir" , recipeZH = "轻皮", sourceZH = "训练师 (1)", matsZH = "3x 碎革" },
        { min = 35,  max = 55,  itemID = 2304,  recipe = "Renfort d'armure léger",        alt = "Light Armor Kit",           source = "Maître (1)",   mats = "1x Cuir léger" , recipeZH = "轻型护甲片", sourceZH = "训练师 (1)", matsZH = "1x 轻皮" },
        { min = 55,  max = 85,  itemID = 4239,  recipe = "Gants en cuir estampé",         alt = "Embossed Leather Gloves",   source = "Maître (40)",  mats = "3x Cuir léger, 2x Fil grossier" , recipeZH = "雕花皮手套", sourceZH = "训练师 (40)", matsZH = "3x 轻皮, 2x 粗线" },
        { min = 85,  max = 100, itemID = 4246,  recipe = "Ceinture élégante en cuir",     altFR = "Ceinture en cuir fin",    alt = "Fine Leather Belt",         source = "Maître (55)",  mats = "6x Cuir léger, 2x Fil grossier" , recipeZH = "优质皮带", sourceZH = "训练师 (55)", matsZH = "6x 轻皮, 2x 粗线" },
        { min = 100, max = 120, itemID = 4233,  recipe = "Peau moyenne traitée",          altFR = "Cuir moyen traité",       alt = "Cured Medium Hide",         source = "Maître (75)",  mats = "1x Peau moyenne, 1x Sel" , recipeZH = "熟化中毛皮", sourceZH = "训练师 (75)", matsZH = "1x 中革, 1x 盐" },
        { min = 120, max = 150, itemID = 2315,  recipe = "Bottes noires en cuir",         altFR = "Bottes sombres en cuir",  alt = "Dark Leather Boots",        source = "Maître (75)",  mats = "4x Cuir moyen, 2x Fil fin, 1x Teinture grise" , recipeZH = "黑皮战靴", sourceZH = "训练师 (75)", matsZH = "4x 中皮, 2x 细线, 1x 灰色染料" },
        { min = 150, max = 160, itemID = 4236,  recipe = "Peau lourde traitée",           alt = "Cured Heavy Hide",          source = "Maître (125)", mats = "1x Peau lourde, 3x Sel" , recipeZH = "熟化重毛皮", sourceZH = "训练师 (125)", matsZH = "1x 重革, 3x 盐" },
        { min = 160, max = 180, itemID = 4265,  recipe = "Renfort d'armure lourd",        alt = "Heavy Armor Kit",           source = "Maître (125)", mats = "5x Cuir lourd, 1x Fil fin" , recipeZH = "重型护甲片", sourceZH = "训练师 (125)", matsZH = "5x 重皮, 1x 细线" },
        { min = 180, max = 205, itemID = 5964,  recipe = "Epaulières barbares",           altFR = "Epaulières de gardien",   alt = "Barbaric Shoulders",        source = "Maître (150)", mats = "8x Cuir lourd, 1x Peau lourde traitée" , recipeZH = "野人护肩", sourceZH = "训练师 (150)", matsZH = "8x 重皮, 1x 熟化重革" },
        { min = 205, max = 235, itemID = 8176,  recipe = "Bandeau de la nuit",            alt = "Nightscape Headband",       source = "Maître (180)", mats = "5x Cuir épais, 2x Fil de soie" , recipeZH = "夜色头带", sourceZH = "训练师 (180)", matsZH = "5x 厚皮, 2x 丝线" },
        { min = 235, max = 250, itemID = 8193,  recipe = "Pantalon de la nuit",           alt = "Nightscape Pants",          source = "Maître (210)", mats = "14x Cuir épais, 4x Fil de soie" , recipeZH = "夜色短裤", sourceZH = "训练师 (210)", matsZH = "14x 厚皮, 4x 丝线" },
        { min = 250, max = 265, itemID = 15564, recipe = "Renfort d'armure robuste",      alt = "Rugged Armor Kit",          source = "Maître (225)", mats = "5x Cuir robuste" , recipeZH = "毛皮护甲片", sourceZH = "训练师 (225)", matsZH = "5x 硬甲皮" },
        { min = 265, max = 300, itemID = 15084, recipe = "Brassards corrompus en cuir",   alt = "Wicked Leather Bracers",    source = "Vendeur : Leonard Porter (Maleterres) / Werg Thickblade (Tirisfal)", mats = "8x Cuir robuste, 4x Teinture noire" , recipeZH = "邪恶皮甲护腕", sourceZH = "商人 : Leonard Porter (提瑞斯法林地) / Werg Thickblade (提瑞斯法)", matsZH = "8x 硬甲皮, 4x 黑色染料" }
    },
    ["Enchantement"] = {
        { min = 1,   max = 2,   itemID = 6218,  recipe = "Bâtonnet runique en cuivre",    alt = "Runed Copper Rod",          source = "Maître (1)",   mats = "1x Bâtonnet en cuivre, 1x Poussière étrange, 1x Essence magique inférieure" , recipeZH = "符文铜棒", sourceZH = "训练师 (1)", matsZH = "1x 铜棒, 1x 奇异之尘, 1x 次级魔法精华" },
        { min = 2,   max = 80,  recipe = "Ench. de bracelets (Vie mineure)", altFR = "Enchantement de plastron (Endurance médiocre)", alt = "Enchant Bracer - Minor Health", source = "Maître (1)", mats = "1x Poussière étrange" , recipeZH = "附魔护腕 - 初级生命", sourceZH = "训练师 (1)", matsZH = "1x 奇异之尘" },
        { min = 80,  max = 100, recipe = "Ench. de bracelets (Déviation mineure)", altFR = "Enchantement de bracelets (Déviation mineure)", alt = "Enchant Bracer - Minor Deflect", source = "Maître (20)", mats = "1x Essence magique inférieure, 1x Poussière étrange" , recipeZH = "附魔护腕 - 初级偏斜", sourceZH = "训练师 (20)", matsZH = "1x 次级魔法精华, 1x 奇异之尘" },
        { min = 100, max = 101, itemID = 6339,  recipe = "Bâtonnet runique en argent",    alt = "Runed Silver Rod",          source = "Maître (100)", mats = "1x Bâtonnet en argent, 6x Poussière étrange" , recipeZH = "符文银棒", sourceZH = "训练师 (100)", matsZH = "1x 银棒, 6x 奇异之尘" },
        { min = 101, max = 135, recipe = "Ench. de bracelets (Endurance mineure)", altFR = "Enchantement de bracelets (Endurance mineure)", alt = "Enchant Bracer - Minor Stamina", source = "Maître (50)", mats = "3x Poussière étrange" , recipeZH = "附魔护腕 - 初级耐力", sourceZH = "训练师 (50)", matsZH = "3x 奇异之尘" },
        { min = 135, max = 150, recipe = "Ench. de bracelets (Endurance inférieure)", altFR = "Enchantement de bracelets (Endurance inférieure)", alt = "Enchant Bracer - Lesser Stamina", source = "Maître (130)", mats = "2x Poussière d'âme" , recipeZH = "附魔护腕 - 次级耐力", sourceZH = "训练师 (130)", matsZH = "2x 灵魂尘" },
        { min = 150, max = 151, itemID = 11130, recipe = "Bâtonnet runique en or",        alt = "Runed Golden Rod",          source = "Maître (150)", mats = "1x Bâtonnet en or, 1x Perle iridescente" , recipeZH = "符文金棒", sourceZH = "训练师 (150)", matsZH = "1x 金棒, 1x 虹彩珍珠" },
        { min = 151, max = 185, recipe = "Ench. de bracelets (Esprit)", altFR = "Enchantement de bracelets (Esprit inférieur)", alt = "Enchant Bracer - Spirit", source = "Maître (165)", mats = "1x Essence mystique inférieure" , recipeZH = "附魔护腕 - 精神", sourceZH = "训练师 (165)", matsZH = "1x 次级神秘精华" },
        { min = 185, max = 200, recipe = "Ench. de bracelets (Force)", altFR = "Enchantement de bracelets (Force)", alt = "Enchant Bracer - Strength", source = "Maître (180)", mats = "1x Poussière de vision" , recipeZH = "附魔护腕 - 力量", sourceZH = "训练师 (180)", matsZH = "1x 幻象尘" },
        { min = 200, max = 201, itemID = 11145, recipe = "Bâtonnet runique en vrai-argent", alt = "Runed Truesilver Rod",    source = "Maître (200)", mats = "1x Bâtonnet en vrai-argent, 1x Perle noire" , recipeZH = "符文真银棒", sourceZH = "训练师 (200)", matsZH = "1x 真银棒, 1x 黑珍珠" },
        { min = 201, max = 205, recipe = "Ench. de bracelets (Force)", altFR = "Enchantement de bracelets (Force)", alt = "Enchant Bracer - Strength", source = "Maître (180)", mats = "1x Poussière de vision" , recipeZH = "附魔护腕 - 力量", sourceZH = "训练师 (180)", matsZH = "1x 幻象尘" },
        { min = 205, max = 245, recipe = "Ench. de cape (Défense supérieure)", altFR = "Enchantement de cape (Défense supérieure)", alt = "Enchant Cloak - Greater Defense", source = "Maître (205)", mats = "3x Poussière de vision" , recipeZH = "附魔披风 - 强效防御", sourceZH = "训练师 (205)", matsZH = "3x 幻象尘" },
        { min = 245, max = 265, recipe = "Enchantement de plastron (Endurance excellente)", altFR = "Ench. de bracelets (Endurance supérieure)", alt = "Enchant Chest - Superior Stamina", source = "Maître (220)", mats = "6x Poussière de rêve" , recipeZH = "附魔胸甲 - 超级耐力", sourceZH = "训练师 (220)", matsZH = "6x 梦之尘" },
        { min = 265, max = 300, recipe = "Ench. de bouclier (Endurance supérieure)", altFR = "Enchantement de bouclier (Endurance supérieure)", alt = "Enchant Shield - Greater Stamina", source = "Vendeur : Daniel Bartlett (Fossoyeuse) / Mythrin'dir (Darnassus)", mats = "10x Poussière de rêve" , recipeZH = "附魔盾牌 - 强效耐力", sourceZH = "商人 : Daniel Bartlett (幽暗城) / Mythrin'dir (达纳苏斯)", matsZH = "10x 梦之尘" }
    },
    ["Cuisine"] = {
        { min = 1,   max = 40,  itemID = 2679,  recipe = "Viande de loup grillée",        alt = "Charred Wolf Meat",         source = "Maître (1)",   mats = "1x Viande de loup" , recipeZH = "烧烤狼肉", sourceZH = "训练师 (1)", matsZH = "1x 狼肉" },
        { min = 40,  max = 85,  itemID = 6890,  recipe = "Viande d'ours fumée",           altFR = "Steak d'ours fumé",       alt = "Smoked Bear Meat",          source = "Vendeur : Drac Roughcut (Loch Modan) / Andrew Hilbert (Forêt des Pins Argentés)", mats = "1x Viande d'ours" , recipeZH = "熏熊肉", sourceZH = "商人 : 医生ac Roughcut (赤脊山) / Andrew Hilbert (Forêt des Pins Argentés)", matsZH = "1x 熊肉" },
        { min = 85,  max = 130, itemID = 2683,  recipe = "Beignet de crabe",              alt = "Crab Cake",                 source = "Maître (75)",  mats = "1x Chair de crabe" , recipeZH = "蟹肉蛋糕", sourceZH = "训练师 (75)", matsZH = "1x 蟹肉" },
        { min = 130, max = 175, itemID = 3665,  recipe = "Omelette au goût étrange",      alt = "Curiously Tasty Omelet",    source = "Vendeur : Kendor Kabonka (Hurlevent) / Keena (Arathi)", mats = "1x Oeuf de raptor" , recipeZH = "美味煎蛋卷", sourceZH = "商人 : Kendor Kabonka (暴风城) / Keena (阿拉希)", matsZH = "1x 迅猛龙蛋" },
        { min = 175, max = 225, itemID = 12210, recipe = "Rôti de raptor",                altFR = "Bisque de tortue apaisante", alt = "Roast Raptor",           source = "Vendeur : Caporal Bluth (Strangleronce) / Hammon Karwn (Arathi)", mats = "1x Chair de raptor" , recipeZH = "烤迅猛龙肉", sourceZH = "商人 : Caporal Bluth (荆棘谷) / Hammon Karwn (阿拉希)", matsZH = "1x 迅猛龙肉" },
        { min = 225, max = 285, itemID = 12218, recipe = "Omelette monstrueuse",          alt = "Monster Omelet",            source = "Vendeur : Himmik (Berceau-de-l'Hiver) / Malygen (Gangrebois)", mats = "1x Oeuf géant" , recipeZH = "超级煎蛋卷", sourceZH = "商人 : Himmik (冬泉谷) / Malygen (费拉斯)", matsZH = "1x 巨大的蛋" },
        { min = 285, max = 300, itemID = 20452, recipe = "Boulettes fumées du désert",    alt = "Smoked Desert Dumplings",   source = "Quête à Cénarion (Silithus)", mats = "1x Chair de ver des sables" , recipeZH = "沙漠肉丸子", sourceZH = "任务 在 塞纳里奥 (希利苏斯)", matsZH = "1x 沙虫肉" }
    },
    ["Secourisme"] = {
        { min = 1,   max = 40,  itemID = 1251,  recipe = "Bandage en lin",                alt = "Linen Bandage",             source = "Maître (1)",   mats = "1x Étoffe de lin" , recipeZH = "亚麻绷带", sourceZH = "训练师 (1)", matsZH = "1x 亚麻布" },
        { min = 40,  max = 80,  itemID = 2581,  recipe = "Bandage épais en lin",          alt = "Heavy Linen Bandage",       source = "Maître (20)",  mats = "2x Étoffe de lin" , recipeZH = "厚亚麻绷带", sourceZH = "训练师 (20)", matsZH = "2x 亚麻布" },
        { min = 80,  max = 115, itemID = 3530,  recipe = "Bandage en laine",              alt = "Wool Bandage",              source = "Maître (50)",  mats = "1x Étoffe de laine" , recipeZH = "绒线绷带", sourceZH = "训练师 (50)", matsZH = "1x 羊毛布" },
        { min = 115, max = 150, itemID = 3531,  recipe = "Bandage épais en laine",        alt = "Heavy Wool Bandage",        source = "Maître (75)",  mats = "2x Étoffe de laine" , recipeZH = "厚绒线绷带", sourceZH = "训练师 (75)", matsZH = "2x 羊毛布" },
        { min = 150, max = 180, itemID = 6450,  recipe = "Bandage en soie",               alt = "Silk Bandage",              source = "Livre Expert (150)", mats = "1x Étoffe de soie" , recipeZH = "丝质绷带", sourceZH = "高级书 (150)", matsZH = "1x 丝绸" },
        { min = 180, max = 210, itemID = 6451,  recipe = "Bandage épais en soie",         alt = "Heavy Silk Bandage",        source = "Livre à Arathi / Désolace (180)", mats = "2x Étoffe de soie" , recipeZH = "厚丝质绷带", sourceZH = "书 在 阿拉希 / 凄凉之地 (180)", matsZH = "2x 丝绸" },
        { min = 210, max = 240, itemID = 8544,  recipe = "Bandage en tisse-mage",         altFR = "Bandage en étoffe de mage", alt = "Mageweave Bandage",        source = "Livre à Arathi / Désolace (210)", mats = "1x Tisse-mage" , recipeZH = "魔纹绷带", sourceZH = "书 在 阿拉希 / 凄凉之地 (210)", matsZH = "1x 魔纹布" },
        { min = 240, max = 260, itemID = 8545,  recipe = "Bandage épais en tisse-mage",   altFR = "Bandage épais en étoffe de mage", alt = "Heavy Mageweave Bandage", source = "Docteur Gustaf VanHowzen (Theramore) / Docteur Gregory Victor (Arathi)", mats = "2x Tisse-mage" , recipeZH = "厚魔纹绷带", sourceZH = "医生 Gustaf VanHowzen (Theramore) / 医生 Gregory Victor (阿拉希)", matsZH = "2x 魔纹布" },
        { min = 260, max = 290, itemID = 14529, recipe = "Bandage en étoffe runique",     alt = "Runecloth Bandage",         source = "Docteur Gustaf VanHowzen / Docteur Gregory Victor (260)", mats = "1x Étoffe runique" , recipeZH = "符文布绷带", sourceZH = "医生 Gustaf VanHowzen / 医生 Gregory Victor (260)", matsZH = "1x 符文布" },
        { min = 290, max = 300, itemID = 14530, recipe = "Bandage épais en étoffe runique", alt = "Heavy Runecloth Bandage", source = "Docteur Gustaf VanHowzen / Docteur Gregory Victor (290)", mats = "2x Étoffe runique" , recipeZH = "厚符文布绷带", sourceZH = "医生 Gustaf VanHowzen / 医生 Gregory Victor (290)", matsZH = "2x 符文布" }
    },
    ["Joaillerie"] = {
        { min = 1,   max = 35,  itemID = 20816, recipe = "Fil de cuivre délicat",         alt = "Delicate Copper Wire",      source = "Maître (1)",   mats = "2x Barre de cuivre" , recipeZH = "精巧的铜线", sourceZH = "训练师 (1)", matsZH = "2x 铜锭" },
        { min = 35,  max = 50,  itemID = 20906, recipe = "Anneau d'oeil de tigre",        alt = "Tigerseye Band",            source = "Maître (20)",  mats = "1x Oeil de tigre, 1x Fil de cuivre délicat" , recipeZH = "铜丝戒指", sourceZH = "训练师 (20)", matsZH = "1x 虎眼石, 1x 精巧的铜线" },
        { min = 50,  max = 80,  itemID = 20817, recipe = "Monture en bronze",             alt = "Bronze Setting",            source = "Maître (50)",  mats = "2x Barre de bronze" , recipeZH = "青铜底座", sourceZH = "训练师 (50)", matsZH = "2x 青铜锭" },
        { min = 80,  max = 110, itemID = 20826, recipe = "Anneau de puissance en argent", alt = "Ring of Silver Might",      source = "Maître (80)",  mats = "2x Barre d'argent" , recipeZH = "重型银戒指", sourceZH = "训练师 (80)", matsZH = "2x 银锭" },
        { min = 110, max = 125, itemID = 25882, recipe = "Statue en pierre lourde",       alt = "Heavy Stone Statue",        source = "Maître (110)", mats = "8x Pierre lourde" , recipeZH = "坚固石像", sourceZH = "训练师 (110)", matsZH = "8x 重石" },
        { min = 125, max = 150, itemID = 20942, recipe = "Pendentif du bouclier d'agate", alt = "Pendant of the Agate Shield", source = "Vendeur (120) / Monture en mithril", mats = "1x Agate mousse, 1x Monture en bronze" , recipeZH = "作战任务简报 III", sourceZH = "商人 (120) / Monture en mithril", matsZH = "1x 苔藓玛瑙, 1x 青铜基座" },
        { min = 150, max = 180, itemID = 20818, recipe = "Filigrane en mithril",          alt = "Mithril Filigree",          source = "Maître (150)", mats = "2x Barre de mithril" , recipeZH = "优雅的银戒指", sourceZH = "训练师 (150)", matsZH = "2x 秘银锭" },
        { min = 180, max = 200, itemID = 20958, recipe = "Anneau gravé en vrai-argent",   alt = "Engraved Truesilver Ring",  source = "Maître (170)", mats = "1x Barre de vrai-argent, 2x Filigrane en mithril" , recipeZH = "闪耀黄水晶之戒", sourceZH = "训练师 (170)", matsZH = "1x 真银锭, 2x 秘银丝" },
        { min = 200, max = 225, itemID = 20959, recipe = "Anneau de citrine de soin rapide", alt = "Citrine Ring of Rapid Healing", source = "Maître (180)", mats = "1x Citrine, 2x Barre de mithril" , recipeZH = "翡翠之眼", sourceZH = "训练师 (180)", matsZH = "1x 黄水晶, 2x 秘银锭" },
        { min = 225, max = 250, itemID = 20819, recipe = "Monture en thorium",            alt = "Thorium Setting",           source = "Maître (225)", mats = "1x Barre de thorium" , recipeZH = "切割过的孔雀石", sourceZH = "训练师 (225)", matsZH = "1x 瑟银锭" },
        { min = 250, max = 265, itemID = 25883, recipe = "Statue en pierre dense",        alt = "Dense Stone Statue",        source = "Maître (225)", mats = "10x Pierre dense" , recipeZH = "厚重石像", sourceZH = "训练师 (225)", matsZH = "10x 致密石" },
        { min = 265, max = 300, itemID = 20966, recipe = "Anneau simple d'opale",         alt = "Simple Opal Ring",          source = "Maître (260)", mats = "1x Grande opale, 1x Monture en thorium" , recipeZH = "冲击之碧玉坠饰", sourceZH = "训练师 (260)", matsZH = "1x 大蛋白石, 1x 瑟银基座" }
    },
    ["Calligraphie"] = {
        { min = 1,   max = 35,  itemID = 37101, recipe = "Encre ivoire",                  alt = "Ivory Ink",                 source = "Maître (1)",   mats = "1x Pigment d'albâtre" , recipeZH = "乳白墨水", sourceZH = "训练师 (1)", matsZH = "1x 雪花石膏颜料" },
        { min = 35,  max = 75,  itemID = 39469, recipe = "Encre de lueur-de-lune",        alt = "Moonglow Ink",              source = "Maître (35)",  mats = "2x Pigment d'albâtre" , recipeZH = "月光墨水", sourceZH = "训练师 (35)", matsZH = "2x 雪花石膏颜料" },
        { min = 75,  max = 85,  itemID = 39774, recipe = "Encre de minuit",               alt = "Midnight Ink",              source = "Maître (75)",  mats = "2x Pigment crépusculaire" , recipeZH = "午夜墨水", sourceZH = "训练师 (75)", matsZH = "2x 暮色颜料" },
        { min = 85,  max = 125, recipe = "Glyphes de rang 2",             alt = "Minor / Major Glyphs",      source = "Maître (75)",  mats = "1x Encre de minuit, Parchemin" , recipeZH = "次级 / 主要雕文", sourceZH = "训练师 (75)", matsZH = "1x 午夜墨水, 羊皮纸" },
        { min = 125, max = 150, itemID = 43116, recipe = "Encre du lion",                 alt = "Lion's Ink",                source = "Maître (125)", mats = "2x Pigment doré" , recipeZH = "狮王墨水", sourceZH = "训练师 (125)", matsZH = "2x 金色颜料" },
        { min = 150, max = 175, itemID = 43118, recipe = "Encre jadefeu",                 alt = "Jadefire Ink",              source = "Maître (150)", mats = "2x Pigment émeraude" , recipeZH = "碧火墨水", sourceZH = "训练师 (150)", matsZH = "2x 翡翠颜料" },
        { min = 175, max = 200, itemID = 43120, recipe = "Encre céleste",                 alt = "Celestial Ink",             source = "Maître (175)", mats = "2x Pigment violet" , recipeZH = "星空墨水", sourceZH = "训练师 (175)", matsZH = "2x 紫色颜料" },
        { min = 200, max = 250, itemID = 43122, recipe = "Encre chatoyante",              alt = "Shimmering Ink",            source = "Maître (200)", mats = "2x Pigment argenté" , recipeZH = "闪光墨水", sourceZH = "训练师 (200)", matsZH = "2x 银色颜料" },
        { min = 250, max = 300, itemID = 43124, recipe = "Encre éthérée",                 alt = "Ethereal Ink",              source = "Maître (250)", mats = "2x Pigment néantin" , recipeZH = "虚灵墨水", sourceZH = "训练师 (250)", matsZH = "2x 虚空颜料" }
    }
}CT.GuideBrackets["Leatherworking"] = CT.GuideBrackets["Travail du cuir"]
CT.GuideBrackets["Enchanting"] = CT.GuideBrackets["Enchantement"]
CT.GuideBrackets["Cooking"] = CT.GuideBrackets["Cuisine"]
CT.GuideBrackets["First Aid"] = CT.GuideBrackets["Secourisme"]
CT.GuideBrackets["Blacksmithing"] = CT.GuideBrackets["Forge"]
CT.GuideBrackets["Mining"] = CT.GuideBrackets["Minage"]
CT.GuideBrackets["Alchemy"] = CT.GuideBrackets["Alchimie"]
CT.GuideBrackets["Engineering"] = CT.GuideBrackets["Ingénierie"]
CT.GuideBrackets["Tailoring"] = CT.GuideBrackets["Couture"]
CT.GuideBrackets["Jewelcrafting"] = CT.GuideBrackets["Joaillerie"]
CT.GuideBrackets["Inscription"] = CT.GuideBrackets["Calligraphie"]

CT.ProfessionIcons = {
    ["Forge"] = "Interface\\Icons\\Trade_BlackSmithing",
    ["Blacksmithing"] = "Interface\\Icons\\Trade_BlackSmithing",
    ["Minage"] = "Interface\\Icons\\Trade_Mining",
    ["Mining"] = "Interface\\Icons\\Trade_Mining",
    ["Alchimie"] = "Interface\\Icons\\Trade_Alchemy",
    ["Alchemy"] = "Interface\\Icons\\Trade_Alchemy",
    ["Ingénierie"] = "Interface\\Icons\\Trade_Engineering",
    ["Engineering"] = "Interface\\Icons\\Trade_Engineering",
    ["Couture"] = "Interface\\Icons\\Trade_Tailoring",
    ["Tailoring"] = "Interface\\Icons\\Trade_Tailoring",
    ["Travail du cuir"] = "Interface\\Icons\\Trade_LeatherWorking",
    ["Leatherworking"] = "Interface\\Icons\\Trade_LeatherWorking",
    ["Enchantement"] = "Interface\\Icons\\Trade_Engraving",
    ["Enchanting"] = "Interface\\Icons\\Trade_Engraving",
    ["Cuisine"] = "Interface\\Icons\\INV_Misc_Food_15",
    ["Cooking"] = "Interface\\Icons\\INV_Misc_Food_15",
    ["Secourisme"] = "Interface\\Icons\\Spell_Holy_SealOfSacrifice",
    ["First Aid"] = "Interface\\Icons\\Spell_Holy_SealOfSacrifice",
    ["Joaillerie"] = "Interface\\Icons\\INV_Misc_Gem_01",
    ["Jewelcrafting"] = "Interface\\Icons\\INV_Misc_Gem_01",
    ["Calligraphie"] = "Interface\\Icons\\INV_Inscription_Tradeskill01",
    ["Inscription"] = "Interface\\Icons\\INV_Inscription_Tradeskill01"
}