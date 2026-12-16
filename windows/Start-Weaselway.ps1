# Starts the Weaselway session and the viewer with two windows, one per
# monitor, then fills its monitor with each: Virtual-1 on the left, Virtual-2
# on the right. Safe to run again: it only starts what is missing and puts the
# windows back.

$ErrorActionPreference = "Stop"
# The shortcut hides this window, so this is the only trace of a failed start.
Start-Transcript -Path "$env:TEMP\weaselway-launch.log" -Force | Out-Null
$distro = "Weaselway"
$windowCount = 2

Add-Type -AssemblyName System.Windows.Forms
Add-Type @'
using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;
[StructLayout(LayoutKind.Sequential, Pack = 4)]
public struct PropertyKey { public Guid Format; public uint Id; }
[StructLayout(LayoutKind.Sequential)]
public struct PropVariant { public ushort Type; public ushort R1, R2, R3; public IntPtr Value; public IntPtr Extra; }
[ComImport, Guid("886D8EEB-8CF2-4446-8D02-CDBA1DBDCF99"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
public interface IPropertyStore {
    void GetCount(out uint count);
    void GetAt(uint index, out PropertyKey key);
    void GetValue(ref PropertyKey key, out PropVariant value);
    void SetValue(ref PropertyKey key, ref PropVariant value);
    void Commit();
}
public static class WeaselwayWindows {
    [DllImport("shell32.dll")] static extern int SHGetPropertyStoreForWindow(IntPtr hwnd, ref Guid iid, out IPropertyStore store);
    // The taskbar groups windows under the pin that has the same app id.
    public static void SetAppId(IntPtr hwnd, string appId) {
        Guid iid = typeof(IPropertyStore).GUID;
        IPropertyStore store;
        Marshal.ThrowExceptionForHR(SHGetPropertyStoreForWindow(hwnd, ref iid, out store));
        PropertyKey key = new PropertyKey { Format = new Guid("9F4C2855-9F79-4B39-A8D0-E1D42DE1D5F3"), Id = 5 };
        PropVariant value = new PropVariant { Type = 31, Value = Marshal.StringToCoTaskMemUni(appId) };
        store.SetValue(ref key, ref value);
        Marshal.FreeCoTaskMem(value.Value);
        Marshal.ReleaseComObject(store);
    }
    delegate bool EnumProc(IntPtr hwnd, IntPtr param);
    [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
    [DllImport("user32.dll")] static extern bool EnumWindows(EnumProc proc, IntPtr param);
    [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr hwnd);
    [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr hwnd, out uint pid);
    [DllImport("user32.dll")] static extern bool ShowWindow(IntPtr hwnd, int cmd);
    [DllImport("user32.dll")] static extern bool SetWindowPos(IntPtr hwnd, IntPtr after, int x, int y, int w, int h, uint flags);
    [StructLayout(LayoutKind.Sequential)] struct Rect { public int Left, Top, Right, Bottom; }
    [DllImport("user32.dll")] static extern bool GetWindowRect(IntPtr hwnd, out Rect rect);
    // The viewer's visible windows, left to right as they are now: it opens
    // them side by side in monitor order, and once placed they keep it.
    public static IntPtr[] FindAll(uint wanted) {
        var found = new List<IntPtr>();
        EnumWindows((hwnd, param) => {
            uint pid;
            GetWindowThreadProcessId(hwnd, out pid);
            if (pid == wanted && IsWindowVisible(hwnd)) found.Add(hwnd);
            return true;
        }, IntPtr.Zero);
        found.Sort((a, b) => { Rect ra, rb; GetWindowRect(a, out ra); GetWindowRect(b, out rb); return ra.Left.CompareTo(rb.Left); });
        return found.ToArray();
    }
    // The whole monitor, not maximized: that would stop at the taskbar.
    public static void Fill(IntPtr hwnd, int x, int y, int width, int height) {
        ShowWindow(hwnd, 9);                                        // SW_RESTORE
        System.Threading.Thread.Sleep(300);                         // or the restore undoes the move
        SetWindowPos(hwnd, IntPtr.Zero, x, y, width, height, 0x0014);  // no z-order or activation
    }
}
'@

function Get-ViewerPid {
    # WMI can fail for a moment while Windows and WSL start. That must not end
    # the launch without the viewer, so give it a few tries.
    for ($try = 0; $try -lt 5; $try++) {
        try {
            $viewer = Get-CimInstance Win32_Process -Filter "Name = 'sdl-freerdp.exe'" |
                Where-Object { $_.CommandLine -match "vsock://" } |
                Select-Object -First 1
            if ($viewer) { return [uint32]$viewer.ProcessId }
            return $null
        } catch {
            Write-Warning "Could not list the viewers: $_"
            Start-Sleep -Seconds 1
        }
    }
    return $null
}

# Right after Shut down, Linux takes a minute or two to stop. A session started
# in that time dies with it and the viewers come back to an empty new instance,
# so wait until systemd is up in an instance that is not going away.
for ($try = 0; $try -lt 75; $try++) {
    $state = "$(& wsl.exe -d $distro -- systemctl is-system-running 2>$null)".Trim()
    if ($state -match '^(running|degraded|starting|initializing|maintenance)$') { break }
    if ($try -eq 0) { Write-Output "Waiting for Weaselway to finish shutting down ($state)" }
    Start-Sleep -Seconds 2
}
if ($try -eq 75) { Write-Warning "Weaselway still says '$state' after 150 s; starting anyway" }

& wsl.exe -d $distro -- bash -lc "systemctl is-active --quiet weaselway-session || ww-start-session"

function Start-Viewer {
    # The viewer's stdout dies with this wsl.exe, so FreeRDP also logs to a
    # Windows file (one per start) to keep the reason for any disconnect.
    # ~/.config/weaselway/viewer.env, if there, can export WEASELWAY_VIEWER to
    # run another build of the viewer.
    $logDir = "$env:LOCALAPPDATA\Weaselway\logs"
    New-Item -ItemType Directory -Force -Path $logDir | Out-Null
    $logName = "viewer-$(Get-Date -Format yyyyMMdd-HHmmss).log"
    & wsl.exe -d $distro -- bash -lc "export WLOG_APPENDER=FILE WLOG_FILEAPPENDER_OUTPUT_FILE_PATH='$logDir' WLOG_FILEAPPENDER_OUTPUT_FILE_NAME='$logName' WSLENV=`"`$WSLENV:WLOG_APPENDER:WLOG_FILEAPPENDER_OUTPUT_FILE_PATH:WLOG_FILEAPPENDER_OUTPUT_FILE_NAME`"; [ -f ~/.config/weaselway/viewer.env ] && . ~/.config/weaselway/viewer.env; ww-start-viewer /sdl-windows:$windowCount -decorations -grab-keyboard +auto-reconnect"
}

if (-not (Get-ViewerPid)) { Start-Viewer }

# Keeps the Windows taskbars hidden.
Start-Process powershell.exe -WindowStyle Hidden -ArgumentList "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", "`"$PSScriptRoot\Weaselway-Taskbar.ps1`""
Start-Sleep -Seconds 1

# The monitors, not the laptop's own screen when it is open: with three screens
# the primary one is left out.
[void][WeaselwayWindows]::SetProcessDPIAware()
$screens = @([System.Windows.Forms.Screen]::AllScreens)
if ($screens.Count -gt 2) { $screens = @($screens | Where-Object { -not $_.Primary }) }
$screens = @($screens | Sort-Object { $_.Bounds.X })

# The viewer opens its windows one after the other; wait until all are up.
$windows = @()
for ($i = 0; $i -lt 60 -and $windows.Count -lt $windowCount; $i++) {
    $viewerPid = Get-ViewerPid
    if ($viewerPid) {
        $windows = @([WeaselwayWindows]::FindAll($viewerPid))
    } elseif ($i % 10 -eq 9) {
        # A viewer started right after the session can exit without a word.
        Start-Viewer
    }
    if ($windows.Count -lt $windowCount) { Start-Sleep -Milliseconds 500 }
}
if ($windows.Count -lt $windowCount) {
    Write-Warning "The viewer shows $($windows.Count) of $windowCount windows"
}
# One window's trouble must not leave the other one unplaced.
for ($n = 0; $n -lt $windows.Count; $n++) {
    $screen = $screens[[Math]::Min($n, $screens.Count - 1)]
    try {
        [WeaselwayWindows]::Fill($windows[$n], $screen.Bounds.X, $screen.Bounds.Y, $screen.Bounds.Width, $screen.Bounds.Height)
        [WeaselwayWindows]::SetAppId($windows[$n], "Tkuipers.Weaselway")
    } catch {
        Write-Warning "Could not place viewer window $($n + 1): $_"
    }
}
