# Tiny static file server for the Christmas tree page (Windows built-in PowerShell + in-box .NET, no Python needed).
# Listens on 127.0.0.1 only. Usage:
#   powershell -NoProfile -ExecutionPolicy Bypass -File serve.ps1 -Port 8123
param([int]$Port = 8123)

$ErrorActionPreference = 'Stop'
$root = (Split-Path -Parent $MyInvocation.MyCommand.Path).TrimEnd('\')

$cs = @'
using System;
using System.Collections.Generic;
using System.IO;
using System.Net;
using System.Net.Sockets;
using System.Text;
using System.Threading;

public static class MiniStaticServer
{
    static Dictionary<string, string> mime = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase)
    {
        { ".html", "text/html; charset=utf-8" },
        { ".htm",  "text/html; charset=utf-8" },
        { ".js",   "text/javascript; charset=utf-8" },
        { ".css",  "text/css; charset=utf-8" },
        { ".json", "application/json" },
        { ".txt",  "text/plain; charset=utf-8" },
        { ".svg",  "image/svg+xml" },
        { ".png",  "image/png" },
        { ".jpg",  "image/jpeg" },
        { ".jpeg", "image/jpeg" },
        { ".gif",  "image/gif" },
        { ".webp", "image/webp" },
        { ".ico",  "image/x-icon" },
        { ".ttf",  "font/ttf" },
        { ".otf",  "font/otf" },
        { ".woff", "font/woff" },
        { ".woff2","font/woff2" },
        { ".flac", "audio/flac" },
        { ".mp3",  "audio/mpeg" },
        { ".wav",  "audio/wav" },
        { ".ogg",  "audio/ogg" },
        { ".m4a",  "audio/mp4" },
        { ".webm", "audio/webm" }
    };

    public static void Run(string root, int port)
    {
        string rootFull = Path.GetFullPath(root).TrimEnd('\\');
        TcpListener listener = new TcpListener(IPAddress.Loopback, port);
        listener.Start();
        Console.WriteLine("Serving " + rootFull);
        Console.WriteLine("  http://localhost:" + port + "/   (Ctrl+C or close this window to stop)");
        while (true)
        {
            TcpClient client = listener.AcceptTcpClient();
            ThreadPool.QueueUserWorkItem(delegate(object st)
            {
                Handle((TcpClient)st, rootFull);
            }, client);
        }
    }

    static void Handle(TcpClient client, string rootFull)
    {
        try
        {
            client.ReceiveTimeout = 5000;
            client.SendTimeout = 30000;
            NetworkStream ns = client.GetStream();
            // read request headers
            MemoryStream hdrBuf = new MemoryStream();
            byte[] one = new byte[1];
            int state = 0;
            while (hdrBuf.Length < 16384)
            {
                int n = ns.Read(one, 0, 1);
                if (n <= 0) break;
                hdrBuf.WriteByte(one[0]);
                byte b = one[0];
                if ((state == 0 || state == 2) && b == 13) state++;
                else if ((state == 1 || state == 3) && b == 10) state++;
                else state = (b == 13) ? 1 : 0;
                if (state == 4) break;
            }
            string head = Encoding.ASCII.GetString(hdrBuf.ToArray());
            int eol = head.IndexOf("\r\n");
            if (eol <= 0) { client.Close(); return; }
            string reqLine = head.Substring(0, eol);
            string[] parts = reqLine.Split(' ');
            if (parts.Length < 2) { client.Close(); return; }
            string method = parts[0];
            string rawPath = parts[1];
            bool isHead = string.Equals(method, "HEAD", StringComparison.OrdinalIgnoreCase);

            int qi = rawPath.IndexOf('?');
            string path = (qi >= 0) ? rawPath.Substring(0, qi) : rawPath;
            try { path = Uri.UnescapeDataString(path); } catch (Exception) { }
            if (path == "" || path == "/") path = "/index.html";

            string rel = path.TrimStart('/').Replace('/', '\\');
            string full;
            try { full = Path.GetFullPath(Path.Combine(rootFull, rel)); }
            catch (Exception) { Send404(ns, isHead); client.Close(); return; }
            bool inside = full.StartsWith(rootFull + "\\", StringComparison.OrdinalIgnoreCase);

            if (inside && File.Exists(full))
            {
                string ext = Path.GetExtension(full);
                string ctype = "application/octet-stream";
                if (ext != null && mime.ContainsKey(ext)) ctype = mime[ext];
                using (FileStream fs = File.OpenRead(full))
                {
                    long len = fs.Length;
                    string h = "HTTP/1.1 200 OK\r\nContent-Type: " + ctype
                        + "\r\nContent-Length: " + len
                        + "\r\nCache-Control: no-cache\r\nConnection: close\r\n\r\n";
                    byte[] hb = Encoding.ASCII.GetBytes(h);
                    ns.Write(hb, 0, hb.Length);
                    if (!isHead)
                    {
                        byte[] buf = new byte[65536];
                        int n;
                        while ((n = fs.Read(buf, 0, buf.Length)) > 0) ns.Write(buf, 0, n);
                    }
                }
            }
            else
            {
                Send404(ns, isHead);
            }
            ns.Flush();
            client.Close();
        }
        catch (Exception)
        {
            try { client.Close(); } catch (Exception) { }
        }
    }

    static void Send404(NetworkStream ns, bool isHead)
    {
        byte[] msg = Encoding.UTF8.GetBytes("404 Not Found");
        string h = "HTTP/1.1 404 Not Found\r\nContent-Type: text/plain; charset=utf-8\r\nContent-Length: "
            + msg.Length + "\r\nCache-Control: no-cache\r\nConnection: close\r\n\r\n";
        byte[] hb = Encoding.ASCII.GetBytes(h);
        ns.Write(hb, 0, hb.Length);
        if (!isHead) ns.Write(msg, 0, msg.Length);
    }
}
'@

try {
  Add-Type -TypeDefinition $cs -Language CSharp
} catch {
  Write-Host ("Failed to compile built-in server: " + $_.Exception.Message)
  exit 1
}

try {
  [MiniStaticServer]::Run($root, $Port)
} catch {
  Write-Host ("Cannot listen on 127.0.0.1:" + $Port + " - " + $_.Exception.Message)
  exit 1
}
