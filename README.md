# Enshrouded Server Docker Setup

A pre-configured Docker Compose setup to run an **Enshrouded** game server. This setup allows for flexible server configurations using environment variables and persistent data storage.

## Features
- **Customizable Difficulty**: Configure difficulty levels or individual settings.
- **Persistent Save Data**: Server save data stored locally for easy backups.
- **Easy Updates**: Automatic updates using SteamCMD (can be disabled if needed).

## Usage

### Prerequisites
1. Install [Docker](https://docs.docker.com/get-docker/) and [Docker Compose](https://docs.docker.com/compose/install/).
2. Clone this repository

### Configuration
Edit the docker-compose.yml file to adjust environment variables for your desired server setup.

### Start the Server
Run the following command to start the server:
```bash
docker-compose up -d
```

### To stop the server:
```bash
docker-compose down
```

### Update the Server
By default, the server checks for updates every time it starts. To skip updates, run:

```bash
SKIP_UPDATE=true docker-compose up -d
```

### Other Docker Commands

| Command | Description |
| ---- | ----------- | 
| docker-compose config | Check config |
| docker-compose build  | Build the image defined in  Dockerfile |
| docker-compose up -d  | Run the Container: Start the service |
| docker-compose logs -f | View logs |
| docker ps | Verify Running Services |
| docker exec -it <container_name> /bin/bash | Iteraction mode, troubleshoot server via cli |
| docker stats | View docker performance |


### Save Data
The server save data is mapped to the local ./enshrouded/savegame directory. Back up this directory to preserve game progress.


### Edit docker-compose.yml for Game Setting

When the game start, it will auto modify the game configuration setting (via the docker entrypoint.sh) 
  envsubst < "$STEAMAPPDIR/enshrouded_server.json.template" > "$STEAMAPPDIR/enshrouded_server.json"
  This use docker-compose.yml (docker) to modify enshrouded_server.json.template (docker) > enshrouded_server.json (running container)

#### Difficulty Presets

- **Default**: Recommended for first-time players, using the standard configuration.
- **Relaxed**: Reduces enemy count and increases resources, ideal for base-building and casual adventuring.
- **Hard**: Increases enemy count and aggression for a more challenging combat experience.
- **Survival**: Adds punishing survival mechanics on top of more aggressive enemies.
- **Custom**: Allows individual tweaking of all settings.


| Category | Setting | Default | Range/Options |
|----------|---------|---------|---------------|
| **Server Settings** | | | |
| | Voice Chat Mode | Proximity |  Proximity/Global
| | Enable Voice Chat | false | true/false |
| | Enable Text Chat | false | true/false |
| **Player Attributes** | Player Health Factor | 1 | 0.25 - 4 |
| | Player Mana Factor | 1 | 0.25 - 4 |
| | Player Stamina Factor | 1 | 0.25 - 4 |
| | Player Body Heat Factor | 1 | 0.5, 1, 1.5, 2 |
| **Gameplay Mechanics** | Weapon Durability | true | true/false |
| | Hunger and Starvation | false | true/false |
| | Food Buff Duration Factor | 1 | 0.5 - 2 |
| | Hungry State Duration | 600000000000 ns | 5 - 20 minutes |
| | Shroud Time Factor | 1 | 0.5 - 2 |
| | Glider Turbulences | true | true/false |
| | Weather Frequency | "Normal" | Disabled/Rare/Normal/Often |
| **Resource and Crafting** | Mining Damage Factor | 1 | 0.5 - 2 |
| | Plant Growth Speed Factor | 1 | 0.25 - 2 |
| | Resource Drop Stack Amount Factor | 1 | 0.25 - 2 |
| | Factory Production Speed Factor | 1 | 0.25 - 2 |
| | Perk Upgrade Recycling Factor | 0.1 | 0 - 1 |
| | Perk Cost Factor | 1 | 0.25 - 2 |
| **Experience and Progression** | Combat Experience Factor | 1 | 0.25 - 2 |
| | Mining Experience Factor | 1 | 0 - 2 |
| | Exploration Quests Experience Factor | 1 | 0.25 - 2 |
| **Enemy and Combat** | Random Spawner Amount | "Normal" | Few/Normal/Many/Extreme |
| | Aggro Pool Amount | "Normal" | Few/Normal/Many/Extreme |
| | Enemy Damage Factor | 1 | 0.25 - 5 |
| | Enemy Health Factor | 1 | 0.25 - 4 |
| | Enemy Stamina Factor | 1 | 0.5 - 2 |
| | Enemy Perception Range Factor | 1 | 0.5 - 2 |
| | Boss Damage Factor | 1 | 0.2 - 5 |
| | Boss Health Factor | 1 | 0.2 - 5 |
| | Threat Bonus | 1 | 0.25 - 4 |
| | Pacify All Enemies | false | true/false |
| **Taming and Wildlife** | Taming Startle Repercussion | "LoseSomeProgress" | KeepProgress/LoseSomeProgress/LoseAllProgress |
| **Time and Environment** | Daytime Duration | 1800000000000 ns | 2 - 60 minutes |
| | Nighttime Duration | 720000000000 ns | 2 - 60 minutes |
| **Death and Respawn** | Tombstone Mode | "AddBackpackMaterials" | AddBackpackMaterials/Everything/NoTombstone |

## Enable user to run docker
```_
sudo usermod -aG docker $(whoami)
```

## Enable user to run docker
```_
sudo usermod -aG docker $(whoami)
```

## GameServer Config

Firewall
```_
apt install ufw
ufw enable
ufw allow from 10.0.0.0/8
ufw allow from {Your IP}
ufw allow 15636:15637/tcp
ufw allow 15636:15637/udp
sudo ufw status verbose
sudo ufw reload
