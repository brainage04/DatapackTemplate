# Check for New Players
execute as @a unless score @s ba_tpl.joined matches 1 run function brainage_template:config/new_player_joined

# Check for Triggers
execute as @a[scores={ba_tpl.about=1..}] run function brainage_template:config/about
execute as @a[scores={ba_tpl.config=1..}] run function brainage_template:config/config