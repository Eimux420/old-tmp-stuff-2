param([long]$Handle, [string]$Out)
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @'
using System; using System.Drawing; using System.Drawing.Imaging; using System.Runtime.InteropServices;
public static class Shot {
  public struct RECT { public int L, T, R, B; }
  [DllImport("user32.dll")] static extern bool SetProcessDPIAware();
  [DllImport("user32.dll")] static extern bool GetWindowRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] static extern bool PrintWindow(IntPtr h, IntPtr dc, uint flags);
  public static string Take(long handle, string file) {
    SetProcessDPIAware(); IntPtr h = new IntPtr(handle); RECT r; GetWindowRect(h, out r);
    using (Bitmap b = new Bitmap(r.R - r.L, r.B - r.T)) {
      using (Graphics g = Graphics.FromImage(b)) { IntPtr dc = g.GetHdc(); PrintWindow(h, dc, 2); g.ReleaseHdc(dc); }
      b.Save(file, ImageFormat.Png); return b.Width + "x" + b.Height;
    }
  }
}
'@
[Shot]::Take($Handle, $Out)
