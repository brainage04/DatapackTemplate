tellraw @a [{"text":"Brainage's Template ","color": "green"},{"text": "uninstalled.","color": "red"}]

function brainage_template:sounds/click

# Remove Triggers
scoreboard objectives remove ba_tpl.about
scoreboard objectives remove ba_tpl.config

# Remove New Player Joined Flag
scoreboard objectives remove ba_tpl.joined

# Remove Install Flag
scoreboard objectives remove ba_tpl.active