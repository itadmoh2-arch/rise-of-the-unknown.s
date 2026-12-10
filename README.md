# rise-of-the-unknown.s

Foundations for the Roblox game RISE OF THE UNKNOWN.

## Installation

1. Open Roblox Studio and create/open your place.
2. Copy `src/Shared/*` into `ReplicatedStorage/Shared`.
3. Copy `src/ServerScriptService/*` into `ServerScriptService` (keep folder structure).
4. Ensure `DataStoreService` is enabled and the experience has API access.
5. Play test: profiles load/save via DataStoreService.

## Déploiement

1. `rojo build default.project.json -o build.rbxlx`
2. Publier via Open Cloud avec la clé API dans les secrets GitHub.
3. Ne jamais stocker la clé dans les fichiers.
