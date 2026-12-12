using System;
using System.Diagnostics;
using System.Drawing;
using System.IO;
using System.Reflection;
using System.Text;
using System.Threading;
using System.Windows.Forms;
using Microsoft.Win32;

namespace DevWords
{
    internal static class Program
    {
        static readonly string Folder = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "DevWords");
        static readonly string Exe = Path.Combine(Folder, "DevWords.exe");
        static readonly string Terms = Path.Combine(Folder, "terms.txt");
        static string Resource(string name)
        {
            using (var reader = new StreamReader(Assembly.GetExecutingAssembly().GetManifestResourceStream(name)))
                return reader.ReadToEnd();
        }
        static void WriteDefault()
        {
            if (!File.Exists(Terms)) File.WriteAllText(Terms, Resource("terms.txt"), Encoding.UTF8);
            File.WriteAllText(Path.Combine(Folder, "LICENSE.txt"), Resource("LICENSE"), Encoding.UTF8);
        }
        static void Install()
        {
            Directory.CreateDirectory(Folder);
            File.Copy(Application.ExecutablePath, Exe, true);
            WriteDefault();
            string menu = Environment.GetFolderPath(Environment.SpecialFolder.Programs);
            dynamic shell = Activator.CreateInstance(Type.GetTypeFromProgID("WScript.Shell"));
            dynamic shortcut = shell.CreateShortcut(Path.Combine(menu, "DevWords.lnk"));
            shortcut.TargetPath = Exe;
            shortcut.WorkingDirectory = Folder;
            shortcut.Save();
            Process.Start(Exe);
        }
        [STAThread]
        static int Main(string[] args)
        {
            Application.EnableVisualStyles();
            if (args.Length == 1 && args[0] == "--self-test")
            {
                var test = new Engine(Resource("terms.txt"));
                return test.Match("피포는 ", out _, out var output) && output == "fifo는 " &&
                    test.Match("랴래 ", out _, out output) && output == "fifo " ? 0 : 1;
            }
            try
            {
                if (!string.Equals(Application.ExecutablePath, Exe, StringComparison.OrdinalIgnoreCase))
                {
                    if (args.Length == 0 && MessageBox.Show(
                        "현재 사용자 계정에 DevWords를 설치하고 실행할까요?\n기존 사전은 유지됩니다.\n" + Folder,
                        "DevWords", MessageBoxButtons.YesNo) != DialogResult.Yes) return 0;
                    if (args.Length > 0 && (args.Length != 1 || args[0] != "--install")) return 2;
                    Install();
                    return 0;
                }
                using (var mutex = new Mutex(true, "Local\\DevWords.Notion.Tray", out bool first))
                {
                    if (!first) return 0;
                    WriteDefault();
                    RunTray();
                }
                return 0;
            }
            catch (Exception e)
            {
                MessageBox.Show("기존 DevWords를 종료하고 다시 시도하세요.\n" + e.Message, "DevWords");
                return 1;
            }
        }
        static void RunTray()
        {
            using (var settings = Registry.CurrentUser.CreateSubKey(@"Software\DevWords"))
            using (var editor = new Editor(new Engine(File.ReadAllText(Terms)),
                Equals(settings.GetValue("Paused"), 1), Equals(settings.GetValue("NotionOnly"), 1)))
            using (var menu = new ContextMenuStrip())
            using (var icon = new NotifyIcon { Icon = SystemIcons.Application, Text = "DevWords · 한영 변환" })
            {
                var info = menu.Items.Add("");
                info.Enabled = false;
                menu.Opening += (s,e) => info.Text = $"표제어 {editor.Dictionary.WordCount}개 · 별칭 {editor.Dictionary.AliasCount}개";
                var pause = menu.Items.Add("");
                var universal = new ToolStripMenuItem("여러 앱 · 스페이스 두 번");
                var legacy = new ToolStripMenuItem("노션 전용 · 공백 한 번 또는 문장부호");
                menu.Items.Add(universal);
                menu.Items.Add(legacy);
                menu.Items.Add(new ToolStripSeparator());
                void RefreshMode()
                {
                    pause.Text = editor.Paused ? "변환 켜기" : "변환 끄기";
                    universal.Checked = !editor.NotionOnly;
                    legacy.Checked = editor.NotionOnly;
                    icon.Text = "DevWords · " + (editor.Paused ? "꺼짐" : editor.NotionOnly ? "노션 전용" : "스페이스 두 번");
                    settings.SetValue("Paused",editor.Paused ? 1 : 0);
                    settings.SetValue("NotionOnly",editor.NotionOnly ? 1 : 0);
                }
                pause.Click += (s,e) => { editor.Paused = !editor.Paused; RefreshMode(); };
                universal.Click += (s,e) => { editor.NotionOnly = false; RefreshMode(); };
                legacy.Click += (s,e) => { editor.NotionOnly = true; RefreshMode(); };
                RefreshMode();
                menu.Items.Add("용어 사전 편집", null, (s,e) => Process.Start("notepad.exe", "\"" + Terms + "\""));
                menu.Items.Add("사전 다시 읽기", null, (s,e) => {
                    try { editor.Dictionary = new Engine(File.ReadAllText(Terms)); }
                    catch (IOException) { MessageBox.Show("terms.txt를 읽을 수 없습니다."); }
                });
                menu.Items.Add("기본 사전 복원", null, (s,e) => {
                    if (MessageBox.Show("현재 사전을 백업하고 이 버전의 기본 사전으로 바꿀까요?", "DevWords",
                        MessageBoxButtons.YesNo) != DialogResult.Yes) return;
                    try {
                        File.Copy(Terms, Terms + "." + DateTime.Now.Ticks + ".bak");
                        File.WriteAllText(Terms, Resource("terms.txt"), Encoding.UTF8);
                        editor.Dictionary = new Engine(File.ReadAllText(Terms));
                    } catch (IOException) { MessageBox.Show("사전 파일을 확인하세요."); }
                });
                menu.Items.Add("종료", null, (s,e) => Application.Exit());
                icon.ContextMenuStrip = menu;
                icon.Visible = true;
                icon.ShowBalloonTip(4000, "DevWords 실행 중", icon.Text, ToolTipIcon.Info);
                Application.Run();
                icon.Visible = false;
            }
        }
    }
}
