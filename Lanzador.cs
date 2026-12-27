// GirarPantalla.exe: abre GirarPantalla.ps1 sin ventana.
// Existe para que Windows muestre "GirarPantalla" y su ícono en Aplicaciones de arranque,
// en vez de "Windows PowerShell". Lo compila Instalar.ps1 (C# 5, el compilador que trae Windows).

using System;
using System.Diagnostics;
using System.IO;
using System.Reflection;
using System.Windows.Forms;

[assembly: AssemblyTitle("GirarPantalla")]
[assembly: AssemblyProduct("GirarPantalla")]
[assembly: AssemblyCompany("Arcanos")]
[assembly: AssemblyVersion("1.0.0.0")]

internal static class Lanzador
{
    [STAThread]
    private static int Main()
    {
        string carpeta = AppDomain.CurrentDomain.BaseDirectory;
        string script = Path.Combine(carpeta, "GirarPantalla.ps1");
        try
        {
            if (!File.Exists(script)) throw new FileNotFoundException("No se encontró " + script);

            ProcessStartInfo inicio = new ProcessStartInfo();
            inicio.FileName = Path.Combine(Environment.SystemDirectory, @"WindowsPowerShell\v1.0\powershell.exe");
            inicio.Arguments = "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File \"" + script + "\"";
            inicio.WorkingDirectory = carpeta;
            inicio.UseShellExecute = false;
            inicio.CreateNoWindow = true;
            using (Process.Start(inicio)) { }
            return 0;
        }
        catch (Exception e)
        {
            MessageBox.Show(e.Message, "GirarPantalla", MessageBoxButtons.OK, MessageBoxIcon.Error);
            return 1;
        }
    }
}
