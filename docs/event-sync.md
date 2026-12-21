# M2.3 — Event synchronization and recovery

Quickshell retains ownership of live monitors, workspaces and toplevels. ImL observes its documented rawEvent signal and screen-list changes; no additional socket, polling loop, daemon, shell command, raw payload logging or competing data cache.

- Startup, screen topology changes, monitor add/remove, compositor config reload, workspace movement and special overlay transitions: reconcile all three models.
- Workspace create/destroy/rename: monitors and workspaces. Window movement: workspaces and toplevels.
- Ordinary focus, title, window open/close, urgency and fullscreen signals are handled by existing Quickshell model updates. Unknown events do nothing.
- A one-shot 250 ms timer merges masks. It is not restarted during a burst, so continuous events cannot starve the batch. Each requested model is refreshed at most once per flush; failure of one request does not prevent the other requests.
- Socket-path presence indicates that a request can be attempted, not that the compositor is reachable. No unbounded retry; startup/known topology events or explicit resync trigger recovery. Refresh APIs are asynchronous; counters describe submitted calls, not successful compositor reconciliation.

CLI:
```sh
bash scripts/iml-ctl --dry-run shell resync
bash scripts/iml-ctl --dry-run shell syncStatus
```

After runtime testing is authorized, omit --dry-run to schedule a full reconciliation or read diagnostics. The status JSON includes pendingMask, lastSubmittedMask (1 monitors, 2 workspaces, 4 toplevels), batches, lastBatchAt (epoch milliseconds), lastError, available and canRequest.

Static test: node tests/event_sync.test.js. Runtime deferred: repeated workspace movement, rapid events, reload/reconnection, monitor hotplug, special transitions, actual QS signal delivery and measured refresh frequency. AudioControl, Caelestia, Bridge and Hyprpaper are not modified.
