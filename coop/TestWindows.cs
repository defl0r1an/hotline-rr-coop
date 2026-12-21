// Only the two local test runners are ever passed to this helper.
using System;
using System.Diagnostics;
using System.Runtime.InteropServices;
using System.Text;
using System.Drawing;

public static class TestWindows
{
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    struct Startup {
        public int size;
        public string reserved, desktop, title;
        public int x, y, width, height, charsX, charsY, fill, flags;
        public short show, reservedBytes;
        public IntPtr reservedPtr, input, output, error;
    }
    [StructLayout(LayoutKind.Sequential)]
    struct Handles { public IntPtr process, thread; public int pid, tid; }
    [StructLayout(LayoutKind.Sequential)]
    struct Rect { public int left, top, right, bottom; }

    [DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
    static extern bool CreateProcess(string app, StringBuilder cmd, IntPtr pa, IntPtr ta,
        bool inherit, int flags, IntPtr env, string cwd, ref Startup startup, out Handles handles);
    [DllImport("kernel32.dll")] static extern bool CloseHandle(IntPtr handle);
    [DllImport("kernel32.dll", CharSet = CharSet.Unicode)]
    public static extern bool WritePrivateProfileString(string section, string key, string value, string file);
    [DllImport("user32.dll")] static extern bool GetWindowRect(IntPtr window, out Rect r);
    [DllImport("user32.dll")] static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr window, out int pid);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetWindowText(IntPtr window, StringBuilder text, int length);
    [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr hwnd);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    static extern IntPtr SendMessageTimeout(IntPtr window, uint message, IntPtr size, StringBuilder text, uint flags, uint timeout, out IntPtr result);
    delegate bool WindowVisitor(IntPtr hwnd, IntPtr context);
    [DllImport("user32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
    static extern IntPtr CreateDesktop(string name, IntPtr device, IntPtr settings, int flags, uint access, IntPtr attrs);
    [DllImport("user32.dll")] static extern bool CloseDesktop(IntPtr desk);
    [DllImport("user32.dll")] static extern bool EnumDesktopWindows(IntPtr desk, WindowVisitor visitor, IntPtr context);
    static string desktopName;
    static IntPtr desktop;
    public static void Close() {
        if (desktop != IntPtr.Zero) CloseDesktop(desktop);
        desktop = IntPtr.Zero;
    }
    static IntPtr RunnerWindow(Process process) {
        IntPtr found = IntPtr.Zero;
        EnumDesktopWindows(desktop, (hwnd, ctx) => {
            int pid;
            GetWindowThreadProcessId(hwnd, out pid);
            if (pid != process.Id || !IsWindowVisible(hwnd)) return true;
            var title = new StringBuilder(160);
            GetWindowText(hwnd, title, title.Capacity);
            if (!title.ToString().StartsWith("Hotline Miami")) return true;
            found = hwnd;
            return false;
        }, IntPtr.Zero);
        return found;
    }
    [DllImport("user32.dll")] static extern bool EnumChildWindows(IntPtr parent, WindowVisitor visitor, IntPtr context);
    public static string Describe(Process process)
    {
        var result = new StringBuilder();
        WindowVisitor inspect = (w, ctx) => {
            int pid;
            GetWindowThreadProcessId(w, out pid);
            if (pid != process.Id) return true;
            var title = new StringBuilder(512);
            GetWindowText(w, title, title.Capacity);
            Rect r;
            GetWindowRect(w, out r);
            // Read only a test runner's error control. Cross-process GetWindowText skips edit controls.
            if (title.Length == 0 && IsWindowVisible(w) && r.right - r.left > 300 && r.bottom - r.top > 160) {
                IntPtr ignored;
                SendMessageTimeout(w, 13, new IntPtr(title.Capacity), title, 2, 200, out ignored);
            }
            result.AppendFormat(" {0} ({1},{2})-({3},{4}) visible={5} active={6} {7}", w,
                r.left, r.top, r.right, r.bottom, IsWindowVisible(w), w == GetForegroundWindow(), title);
            return true;
        };
        EnumDesktopWindows(desktop, (w, ctx) => {
            int pid;
            GetWindowThreadProcessId(w, out pid);
            if (pid == process.Id) {
                inspect(w,ctx);
                EnumChildWindows(w, inspect, ctx);
            }
            return true;
        }, IntPtr.Zero);
        return "main=" + RunnerWindow(process) + result;
    }
    [DllImport("user32.dll")] static extern int GetWindowLong(IntPtr window, int index);
    [DllImport("user32.dll")] static extern int SetWindowLong(IntPtr window, int index, int value);
    [DllImport("user32.dll")] static extern bool SetWindowPos(IntPtr window, IntPtr after,
        int x, int y, int width, int height, int flags);

    public static Process Launch(string exe, string dir, Rectangle slot)
    {
        // Never switch the user's interactive desktop. GameMaker can request activation during startup.
        if (desktop == IntPtr.Zero) {
            desktopName = "SuperRRTest_" + Guid.NewGuid().ToString("N");
            desktop = CreateDesktop(desktopName, IntPtr.Zero, IntPtr.Zero, 0, 0xC3, IntPtr.Zero);
            if (desktop == IntPtr.Zero) throw new System.ComponentModel.Win32Exception(Marshal.GetLastWin32Error());
        }
        // STARTF_USESHOWWINDOW | STARTF_USEPOSITION | STARTF_USESIZE, SW_SHOWNOACTIVATE.
        var s = new Startup { size = Marshal.SizeOf(typeof(Startup)), desktop = desktopName, flags = 7, show = 4,
            x = slot.X, y = slot.Y, width = slot.Width, height = slot.Height };
        Handles h;
        if (!CreateProcess(exe, new StringBuilder("\"" + exe + "\""), IntPtr.Zero, IntPtr.Zero,
            false, 0, IntPtr.Zero, dir, ref s, out h))
            throw new System.ComponentModel.Win32Exception(Marshal.GetLastWin32Error());
        try { return Process.GetProcessById(h.pid); }
        finally { CloseHandle(h.thread); CloseHandle(h.process); }
    }

    public static bool Check(Process process, Rectangle slot)
    {
        process.Refresh();
        if (process.HasExited) return false;
        IntPtr hwnd = RunnerWindow(process);
        Rect r;
        if (hwnd == IntPtr.Zero || !GetWindowRect(hwnd, out r)) return false;
        const int noActivate = 0x08000000;
        int style = GetWindowLong(hwnd, -20);
        if ((style & noActivate) == 0) SetWindowLong(hwnd, -20, style | noActivate);
        if (r.left != slot.Left || r.top != slot.Top || r.right != slot.Right || r.bottom != slot.Bottom)
            SetWindowPos(hwnd, IntPtr.Zero, slot.X, slot.Y, slot.Width, slot.Height, 0x14); // NOZORDER | NOACTIVATE
        return GetWindowRect(hwnd, out r) && r.left >= slot.Left && r.top >= slot.Top &&
            r.right <= slot.Right && r.bottom <= slot.Bottom && GetForegroundWindow() != hwnd &&
            (GetWindowLong(hwnd, -20) & noActivate) != 0;
    }
}
