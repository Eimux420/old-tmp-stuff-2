param([int]$ProcessId, [string]$Folder)
$src = @'
using System; using System.Drawing; using System.Drawing.Imaging; using System.Runtime.InteropServices; using System.Text;
public static class WinShot {
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int L, T, R, B; }
  delegate bool EnumProc(IntPtr h, IntPtr p);
  [DllImport("user32.dll")] static extern bool EnumWindows(EnumProc cb, IntPtr p);
  [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll")] static extern bool IsIconic(IntPtr h);
  [DllImport("user32.dll")] static extern bool GetWindowRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] static extern bool PrintWindow(IntPtr h, IntPtr dc, uint flags);
  [DllImport("user32.dll")] static extern bool SetProcessDPIAware();
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
  public static string Shoot(uint pid, string dir) {
    SetProcessDPIAware(); var log = new StringBuilder(); int n = 0;
    EnumWindows((h, p) => { uint owner; GetWindowThreadProcessId(h, out owner);
      if (owner != pid || !IsWindowVisible(h)) return true;
      RECT r; GetWindowRect(h, out r); int w = r.R - r.L, t = r.B - r.T; var s = new StringBuilder(200); GetWindowText(h, s, 200);
      log.AppendLine(String.Format("win{0}: '{1}' size {2}x{3} minimised {4}", n, s, w, t, IsIconic(h)));
      if (w < 60 || t < 30 || IsIconic(h)) return true;
      using (var b = new Bitmap(w, t)) { using (var g = Graphics.FromImage(b)) { IntPtr dc = g.GetHdc(); PrintWindow(h, dc, 2); g.ReleaseHdc(dc); } b.Save(System.IO.Path.Combine(dir, "win" + (n++) + ".png"), ImageFormat.Png); }
      return true; }, IntPtr.Zero);
    return log.ToString(); }
}
'@
Add-Type -TypeDefinition $src -ReferencedAssemblies System.Drawing
New-Item -ItemType Directory -Force $Folder | Out-Null
[WinShot]::Shoot($ProcessId, $Folder)
