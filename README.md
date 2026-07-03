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

## Setup

The safest install path is to remove the currently installed Unity AI Assistant package first, then install this patched package from disk.

1. Download or clone this repository.
2. Open your Unity project.
3. Open `Window > Package Manager`.
4. Select the existing `Assistant` or `com.unity.ai.assistant` package.
5. Click **Remove** to uninstall the current package.
6. In Package Manager, click the **+** button.
7. Choose **Install package from disk...**.

![Unity Package Manager install package from disk menu](Documentation~/Images/package-manager-install-from-disk.png)

8. Select this repository's `package.json` file.
9. Wait for Unity to import and compile the package.
10. Restart Unity if the MCP bridge still uses the old package state.

After installation, this package should appear as `com.unity.ai.assistant` in Package Manager, but it will be loaded from the local disk path you selected.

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
