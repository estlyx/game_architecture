class_name PickupController
extends RefCounted
var scoring_rule: ScoringRule
var session: GameSession
var game_clock: GameClock
func try_pickup(coin, body) -> void:
    if not body is Player:
        return
    if not coin.try_claim(game_clock.now):
        return
    session.add_score(scoring_rule.reward(coin.nominal))
    coin.finish()
