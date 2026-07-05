using System;
using System.IO;
using Unity.AI.MCP.Editor.Settings;
using Unity.AI.MCP.Editor.Settings.Utilities;
using UnityEditor.PackageManager;

namespace Unity.AI.MCP.Editor.Settings.Integration
{
    class McpLaunchConfig
    {
        public string Command { get; }
        public string[] Args { get; }

        McpLaunchConfig(string command, params string[] args)
        {
            Command = command;
            Args = args ?? Array.Empty<string>();
        }

        public static McpLaunchConfig Create(string relayMainFile)
        {
            if (PlatformUtils.IsWindows)
            {
                var guardScript = GetWindowsGuardScriptPath();
                if (File.Exists(guardScript))
                {
                    return new McpLaunchConfig(
                        "powershell.exe",
                        "-NoProfile",
                        "-ExecutionPolicy",
                        "Bypass",
                        "-File",
                        guardScript);
                }
            }

            return new McpLaunchConfig(relayMainFile, "--mcp");
        }

        static string GetWindowsGuardScriptPath()
        {
            var packageInfo = PackageInfo.FindForAssembly(typeof(McpLaunchConfig).Assembly);
            var packageRoot = packageInfo?.resolvedPath;

            if (string.IsNullOrEmpty(packageRoot))
                packageRoot = Path.GetFullPath($"Packages/{MCPConstants.packageName}");

            return Path.Combine(packageRoot, "Tools~", "unity-mcp-guard.ps1");
        }
    }
}
