# About
My template for Minecraft datapacks. The easiest way to use this is to click `Use this template` and GitHub Actions will take care of the rest for you.

However, if you are using a Linux-based operating system, it is possible to clone this repository, and perform a refactor by triggering the `init.sh` script like so:
```shell
./init.sh <owner> <datapack_name> [score_prefix]
```

Where `<owner>` is your GitHub username and `<datapack_name>` is your GitHub repository name/datapack name.

The scoreboard prefix can be up to 9 characters long. If the namespace is longer, the script uses initials, e.g. `SampleOwner OrchardTools` gives you `/trigger so_ot.config`. If another datapack uses the same prefix, specify your own, e.g. `./init.sh SampleOwner OrchardTools orchard`.

If the initials are too long, set the `SCORE_PREFIX` repository variable in GitHub Actions and rerun the initialization workflow.

This script is designed to work both with GitHub Actions and manual usage, and will safely delete the .github folder and script file after successful execution.

# Download
For Minecraft 1.13 to 26.4, download the zip for your exact Minecraft version from the [v1.1.0 release](https://github.com/brainage04/DatapackTemplate/releases/tag/v1.1.0). Place the zip in your world's `datapacks` folder.

# Features
This datapack has a few useful features to assist in making the user experience as friendly as possible. There are about and config triggers which let players view the about sections and config sections of the datapack.

The about trigger should be used to tell users about important features in the datapack that might not be immediately obvious to the average player. Things such as new recipes, loot table changes and structures should be briefly explained or at least mentioned in this section.

The config trigger allows operators to install and uninstall the datapack if changes are added while the datapack is installed. If you wish to add config options to this trigger, please make sure you use `run_command` for your click events if you want all players to be able to use them, and `suggest_command` if you want only operators to be able to use them. The install/uninstall config options are for operators only - you can take a look at how they are implemented, copy the format and press Ctrl+H to replace `suggest_command` with `run_command` for your new options if necessary.

This datapack also executes a function when a player joins the world for their first time. This can be used to do things such as assigning them to a team or giving them items to start their playthrough.

There is also a 1 second loop where you can put your more computationally-expensive commands, such as NBT data queries or uses of `/execute`.

# Test
`.github/test.sh` starts the newest supported Minecraft server twice, once with this datapack and once with a datapack made by `init.sh`, and checks that both load and install. It needs Java, `curl`, `jq`, `zip` and `unzip`. Run it in the template itself: `init.sh` deletes it with the `.github` folder.
