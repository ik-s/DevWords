using System;
using System.Diagnostics;
using System.Runtime.InteropServices;
using System.Threading;
using System.Windows.Automation;
using System.Windows.Automation.Text;

namespace DevWords
{
    // UI Automation calls run on one MTA worker, separate from the tray's UI thread.
    internal sealed class NotionEditor : IDisposable
    {
        [DllImport("user32.dll")] static extern IntPtr GetForegroundWindow();
        [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr window, out int pid);
        [DllImport("user32.dll")] static extern short GetAsyncKeyState(int key);
        [DllImport("user32.dll")] static extern bool GetLastInputInfo(ref InputStamp stamp);
        [DllImport("user32.dll")] static extern uint SendInput(uint count, Input[] inputs, int size);
        [StructLayout(LayoutKind.Sequential)]
        struct InputStamp { public uint Size, Time; }
        // The union must accommodate MOUSEINPUT on both x86 and x64.
        [StructLayout(LayoutKind.Sequential)]
        struct Mouse { public int X,Y; public uint Data,Flags,Time; public UIntPtr Extra; }
        [StructLayout(LayoutKind.Sequential)]
        struct Keyboard { public ushort Key,Scan; public uint Flags,Time; public UIntPtr Extra; }
        [StructLayout(LayoutKind.Explicit)]
        struct Payload { [FieldOffset(0)] public Mouse Mouse; [FieldOffset(0)] public Keyboard Keyboard; }
        [StructLayout(LayoutKind.Sequential)]
        struct Input { public uint Type; public Payload Payload; }

        static readonly int[] Separators = { 32, 188, 190, 191, 186, 49, 57, 48, 219, 221 };
        static bool Down(int key) => (GetAsyncKeyState(key) & 0x8000) != 0;
        static bool Modified() => Down(17) || Down(18) || Down(91) || Down(92) || Down(1) || Down(2);
        static uint Stamp()
        {
            var s = new InputStamp { Size = (uint)Marshal.SizeOf(typeof(InputStamp)) };
            return GetLastInputInfo(ref s) ? s.Time : 0;
        }

        public volatile Engine Dictionary;
        public volatile bool Paused;
        readonly Thread worker;
        volatile bool stop;
        public NotionEditor(Engine engine)
        {
            Dictionary = engine;
            worker = new Thread(Watch) { IsBackground = true };
            worker.SetApartmentState(ApartmentState.MTA);
            worker.Start();
        }
        public void Dispose() { stop = true; worker.Join(250); }

        void Watch()
        {
            int previous = 0;
            bool target = false, pressed = false;
            while (!stop)
            {
                Thread.Sleep(target && !Paused ? 10 : 100);
                try
                {
                    var window = GetForegroundWindow();
                    GetWindowThreadProcessId(window, out int pid);
                    if (pid != previous)
                    {
                        previous = 0;
                        pressed = target = false;
                        if (pid == 0) continue;
                        using (var p = Process.GetProcessById(pid))
                            target = string.Equals(p.ProcessName, "Notion", StringComparison.OrdinalIgnoreCase);
                        previous = pid;
                    }
                    if (Paused || !target) continue;
                    bool now = Array.Exists(Separators, Down);
                    bool released = pressed && !now;
                    pressed = now;
                    if (!released || Modified()) continue;
                    var stamp = Stamp();
                    Thread.Sleep(30);
                    if (stamp != 0 && stamp == Stamp() && !Paused && !stop && window == GetForegroundWindow())
                        Correct(window, stamp);
                }
                catch (Exception) { /* A Notion window or its text provider may have been destroyed. */ }
            }
        }

        static bool SameEditor(AutomationElement element, IntPtr window, uint stamp)
        {
            return window == GetForegroundWindow() && !Modified() && stamp == Stamp()
                && Automation.Compare(element, AutomationElement.FocusedElement);
        }

        void Correct(IntPtr window, uint stamp)
        {
            var element = AutomationElement.FocusedElement;
            if (element == null || element.Current.IsPassword || !element.Current.HasKeyboardFocus) return;
            var type = element.Current.ControlType;
            if (type != ControlType.Edit && type != ControlType.Document) return;
            if (!element.TryGetCurrentPattern(TextPattern.Pattern, out object value)) return;
            var pattern = (TextPattern)value;
            var current = pattern.GetSelection();
            if (current.Length != 1) return;
            var caret = current[0];
            if (caret.CompareEndpoints(TextPatternRangeEndpoint.Start, caret, TextPatternRangeEndpoint.End) != 0) return;
            var prefix = caret.Clone();
            prefix.MoveEndpointByUnit(TextPatternRangeEndpoint.Start, TextUnit.Character, -48);
            var text = prefix.GetText(128);
            if (!Dictionary.Match(text, out string before, out string after)) return;
            var range = caret.Clone();
            range.MoveEndpointByUnit(TextPatternRangeEndpoint.Start, TextUnit.Character, -before.Length);
            if (range.GetText(-1) != before || !SameEditor(element, window, stamp) || Paused || stop) return;
            range.Select();
            // Chromium can publish the new selection a few milliseconds later.
            for (int attempt = 0; attempt < 10; attempt++)
            {
                if (Paused || stop || !SameEditor(element, window, stamp)) return;
                var selected = pattern.GetSelection();
                if (selected.Length == 1 && selected[0].Compare(range) && selected[0].GetText(-1) == before)
                {
                    if (!SameEditor(element,window,stamp)) return;
                    var input = new Input[2 * after.Length];
                    for (int i = 0; i < input.Length; i++)
                    {
                        input[i].Type = 1;
                        input[i].Payload.Keyboard.Scan = after[i / 2];
                        input[i].Payload.Keyboard.Flags = (uint)(4 | (i % 2 == 1 ? 2 : 0));
                    }
                    if (SendInput((uint)input.Length, input, Marshal.SizeOf(typeof(Input))) == 0
                        && SameEditor(element,window,stamp)) caret.Select();
                    return;
                }
                Thread.Sleep(5);
            }
            var last = pattern.GetSelection();
            if (last.Length == 1 && last[0].Compare(range) && SameEditor(element, window, stamp)) caret.Select();
        }
    }
}
