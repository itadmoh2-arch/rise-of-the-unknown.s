# rise-of-the-unknown.s

Foundations for the Roblox game RISE OF THE UNKNOWN.

## Installation

1. Open Roblox Studio and create/open your place.
2. Copy `src/Shared/*` into `ReplicatedStorage/Shared`.
3. Copy `src/ServerScriptService/*` into `ServerScriptService` (keep folder structure).
4. Ensure `DataStoreService` is enabled and the experience has API access.
5. Play test: profiles load/save via DataStoreService.

## Security

All currency and stat mutations are validated on the server. Clients can only request actions via RemoteEvents/RemoteFunctions; they cannot write data directly.
