#!/bin/bash

echo "##################################"
echo " Executing scipt: $0"
echo "##################################"

# Update the game server using SteamCMD
# https://developer.valvesoftware.com/wiki/SteamCMD#Ubuntu
# +force_install_dir: Specifies the directory where the server files will be installed.
# +login anonymous: Logs in anonymously (assuming anonymous access is allowed for dedicated servers).
# +app_update: Downloads or updates the dedicated server files using the App ID.
# validate: Ensures the server files are correctly downloaded and not corrupted.
# +quit: Exits SteamCMD after the update.
# Check if SKIP_UPDATE is set to 'true' (environment variable passed via Docker)
if [ "$SKIP_UPDATE" != "true" ]; then
  echo " - Running the steam game update"
  echo "##################################"
  # Update the game server using SteamCMD
  /home/steam/steamcmd/steamcmd.sh \
  +@sSteamCmdForcePlatformType windows \
  +force_install_dir "$STEAMAPPDIR" \
  +login anonymous \
  +app_update 2278520 validate +quit
else
  echo " - Skip game update"
  echo "##################################"
fi


# Replace environment variables in the configuration file
echo " - Configure enshrouded_server.json"
echo "##################################"
envsubst < "$STEAMAPPDIR/enshrouded_server.json.template" > "$STEAMAPPDIR/enshrouded_server.json"


# Start the game server
echo " - Start Game Dedicated Server"
echo "##################################"
export WINEPREFIX=~/wine64_prefix
export WINEARCH=win64
export WINEDEBUG=-all
winecfg
wine "$STEAMAPPDIR/enshrouded_server.exe"


# Keep the container running
echo "docker exec -it <container_name> bash"
tail -f /dev/null
