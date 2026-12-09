extends Node

signal time_changed(day: int, slot: int)
signal room_changed(room_id: String)
signal broadcast_line(text: String, speaker_id: String, broadcast_id: String, line_id: String)
signal broadcast_ended(broadcast_id: String)
signal radio_clarity_changed(clarity: float, station_id: String)
signal resources_changed
signal inventory_changed
signal closeup_opened(id: String)
signal closeup_closed(id: String)
signal examine_requested(text: String)
signal meal_finished(recipe_id: String, quality: String)
signal game_saved
signal object_state_changed
signal hotspot_hovered(id: String, on: bool)
