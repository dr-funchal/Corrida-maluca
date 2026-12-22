extends Node
## Barramento de eventos (autoload "Events").
## Quem gera o evento nao conhece quem reage: o Sound toca sons, futuramente conquistas,
## missoes e vozes tambem so escutam estes sinais.

signal run_started(player: int)
signal run_ended(summary: Dictionary)      # {player, score, phase, new_record}
signal biome_changed(biome: int)
signal phase_changed(phase: int, biome: int)
signal apple_collected(combo: int)
signal combo_changed(mult: int)
signal heart_collected
signal shield_collected
signal shield_broken
signal star_started
signal star_ended
signal hit_taken(lives_left: int)
signal obstacle_smashed
signal hero_jumped
signal hero_landed
signal bird_spawned(kind: String)
signal low_life_beat
signal boss_started(biome: int)
signal boss_defeated
signal rain_started
signal sticker_unlocked(id: String, player: int)
signal quest_completed(player: int)
signal purchase_made(player: int)
signal helper_gained(kind: String)   # "pet" ou "mount"
signal helper_lost(kind: String)
signal apples_lost(n: int)
signal boss_hit(hp_left: int)
signal boss_challenge(kind: String)   # "ball", "buckets", "arrows" ou "mash"
signal challenge_missed
signal phase_cleared(phase: int)      # aventura: cruzou a linha de chegada
signal game_won(player: int)
signal final_stretch(on: bool)        # ultimos segundos da fase
