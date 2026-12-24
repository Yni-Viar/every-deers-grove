## Development

### Requirements to build

The project uses Godot 4.8.x as a base (since 0.1 alpha update).
Godot 4.7 is no longer supported anymore since 0.1 alpha (some pre-alpha versions supported that Godot version).

### Building regular version

1. Project->Export
2. Choose your platform (e.g. Windows/Linux/Android)
3. Navigate to Resource tab and type in "Filter to exclude files/folders": `*.glb, *.gltf, Assets/*.bin*` (if it is not typed).
4. Click `Export project`, choose empty folder and save the result binary.
5. After compiling, you can run the game.

### Building dedicated server version (supported since 0.4 alpha)

1. Project->Export
2. Choose your platform (e.g. Windows/Linux) (the latter is recommended)
3. Navigate to Resource tab, and...
   1. In `Export mode` dropdown choose `Export as dedicated server` (if it is not typed). Leave `Resources to override export behavior` file tree unchanged - it builds fine.
   2. Type in `Filter to exclude files/folders`: `*.glb, *.gltf, Assets/*.bin*` (if it is not typed). 
4. Click `Export project`, choose empty folder and save the result binary.
5. After compiling, you can run the game.


## Contributing

You can:
- Report a bug.
- Suggest a new feature.

### Folder structure

- 📁 All Lite folders are used ONLY by Lite/Web version
- 📁 All Optional folders are used by Full version


- 📁 Assets - Here is a place for most assets, excluding items and NPCs.
   - 📁 Chunks - Here is a place for large content
   - 📁 Scatter - Here is a place for in-editor data, not used at export
   - 📁 Terrain - Here is a place for terrain textures
   - 📁 TerrainData - Here is a place for terrain data
   - 📁 OriginalAssets - Here is a place for most first-party props, models, textures...
   - 📁 ThirdPartyAssets - Here is a place for most third-party props, models, textures...
   - 📁 VFX - VFX stuff.
- 📁 Inventory - Here is a place for inventory and items
- 📁 Minigames - Here is a place for minigames (currently only Red Riding Hood)
- 📁 MapGen - Map generator module
   - 📁 Resources - Here is a place for all room resources for map generator
- 📁 Mobs - Here is a place for all players
   - 📁 MobPrefab - Here is a place for all player model prefabs
   - 📁 MobScript - Here is a place for all player model-related code
- 📁 Scenes - Here is a place for all game scenes (such as Game, Menu, etc)
- 📁 Scripts - Here is a place for the most code
   - 📁 Interactables - Here is a place for the interactive stuff (e.g. item)
   - 📁 Resource - Here is a place for built-in resources
   - 📁 ResourceScripts - Here is a place for scripts for built-in resources.
   - 📁 SettingResource - Here is a place for the settings file and it's presets
   - 📁 Triggers - Here is a place for the triggers via Area3D
- 📁 Shaders - Here is a place for all shaders
- 📁 Sounds - Here is a place for all sounds
   - 📁 Ambient - Here is a place for all music
   - 📁 Cry - Here is a place for vocalizations
   - 📁 Generic - Here is a place for other sounds
- 📁 Translations - Here is a place for gettext translations
- 📁 UI - Here is a place for most 2D UI assets