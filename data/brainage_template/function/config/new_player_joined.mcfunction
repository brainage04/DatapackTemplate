tellraw @s [{"text": " | ","color": "yellow"},{"text":"Brainage's Template","color": "green"},{"text": " | ","color": "yellow"},{"text": "ABOUT","color": "green","hover_event": {"action": "show_text","value": [{"text": "Click to learn about Brainage's Template.\n","color": "white"},{"text": "Executes command \"/trigger ba_tpl.about\"","color": "gray"}]},"click_event": {"action": "run_command","command": "/trigger ba_tpl.about"}},{"text": " | ","color": "yellow"},{"text": "CONFIG","color": "green","hover_event": {"action": "show_text","value": [{"text": "Click to configure Brainage's Template.\n","color": "white"},{"text": "Executes command \"/trigger ba_tpl.config\"","color": "gray"}]},"click_event": {"action": "run_command","command": "/trigger ba_tpl.config"}},{"text": " | ","color": "yellow"}]

# Flag Player as Joined
scoreboard players set @s ba_tpl.joined 1

# Enable Triggers
scoreboard players enable @s ba_tpl.about
scoreboard players enable @s ba_tpl.config