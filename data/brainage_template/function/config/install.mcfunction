tellraw @a [{"text":"Brainage's Template ","color": "green"},{"text": "installed.","color": "green"}]

function brainage_template:sounds/click

# Add Triggers
scoreboard objectives add ba_tpl.about trigger {"text": "About","color": "green"}
scoreboard objectives add ba_tpl.config trigger {"text": "Config","color": "green"}

# Add New Player Joined Flag
scoreboard objectives add ba_tpl.joined dummy
scoreboard players set @a ba_tpl.joined 0

# Add Install Flag
scoreboard objectives add ba_tpl.active dummy
scoreboard players set #pack ba_tpl.active 1