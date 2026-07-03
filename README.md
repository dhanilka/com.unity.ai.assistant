# Unity AI Assistant MCP Stale Approval Fix

Fix by Dhanilka.

This package contains a local fix for a Unity MCP issue where the Unity Project Settings UI shows an MCP client as **Accepted**, but MCP tool calls still fail with:

```text
Connection revoked. Go to Unity Editor > Project Settings > AI > Unity MCP to change approval.
```

## Problem

The MCP approval state can become stale.

In the broken state:

- `Edit > Project Settings > AI > Unity MCP` shows the client as `Accepted`.
- The saved connection record is approved.
- The active MCP transport still holds an old in-memory `Denied` state.
- MCP calls fail even though the user already approved the client.

## Fix

The fix synchronizes the live MCP transport state with the saved approved identity.

It does not remove Unity's approval gate. It does not auto-approve unknown clients. It only repairs a live transport when the same identity is already approved in Unity settings.

## Modified Files

- `Modules/Unity.AI.MCP.Editor/Bridge.cs`
- `Modules/Unity.AI.MCP.Editor/Settings/UI/ConnectionItemControl.cs`

## What Changed

`Bridge.cs` now includes `ApproveActiveTransportsByIdentity`, which marks active transports for an already-approved identity as approved.

The MCP tool-call gate now checks whether a denied live transport belongs to an identity that is already `Accepted` or `Warning` in `ConnectionStore`. If so, it repairs the stale transport state and continues.

`ConnectionItemControl.cs` now updates matching live transports when the user clicks **Accept** in Project Settings, instead of only updating the saved connection record.

## Tested Setup

- Unity Editor: `6000.3.16f1`
- Package: `com.unity.ai.assistant`
- Package version observed: `2.13.0-pre.2`
- MCP client: Codex MCP client

## Verify

After Unity recompiles this package:

1. Open `Edit > Project Settings > AI > Unity MCP`.
2. Confirm the MCP client is `Accepted`.
3. Run a lightweight MCP tool call, such as getting the Unity project root or editor state.
4. The call should succeed instead of returning `Connection revoked`.

## Notes

This is a local community fix for a stale runtime approval-state mismatch in Unity MCP.

Original Unity Assistant documentation:

https://docs.unity3d.com/Packages/com.unity.ai.assistant@latest
