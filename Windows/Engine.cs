using System;
using System.Collections.Generic;
using System.Text;
using System.Text.RegularExpressions;

namespace DevWords
{
    // Keep the mapping and suffixes in sync with Sources/Terms.swift.
    public sealed class Engine
    {
        readonly Dictionary<string, string> words = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
        readonly Dictionary<string, string> aliases = new Dictionary<string, string>();
        const string Initial = "rRseEfaqQtTdwWczxvg";
        static readonly string[] Vowels = "k o i O j p u P h hk ho hl y n nj np nl b m ml l".Split(' ');
        static readonly string[] Finals = " r R rt s sw sg e f fr fa fq ft fx fv fg a q qt t T d w c z x v g".Split(' ');
        static readonly string[] Consonants = "r R rt s sw sg e E f fr fa fq ft fx fv fg a q Q qt t T d w W c z x v g".Split(' ');
        static readonly string[] Suffixes = "으로는 에서는 으로부터 에게서 이라는 이라고 이다 입니다 이면 이란 이며 인데 이고 에서 으로 로는 라는 라고 라면 란 보다 까지 부터 처럼 에게 에는 에도 에만 이나 과는 와는 이 가 은 는 을 를 의 로 에 도 만 와 과 인 다".Split(' ');
        public int WordCount => words.Count;
        public int AliasCount => aliases.Count;

        public Engine(string data)
        {
            foreach (string line in data.Split('\n'))
            {
                var parts = line.Split((char[])null, StringSplitOptions.RemoveEmptyEntries);
                if (parts.Length == 0 || !Regex.IsMatch(parts[0], @"^[A-Za-z_][A-Za-z0-9_]{0,38}$")) continue;
                words[parts[0]] = parts[0];
                for (int i = 1; i < parts.Length; i++) aliases[parts[i]] = parts[0];
            }
        }

        string Lookup(string word)
        {
            if (aliases.TryGetValue(word, out var result)) return result;
            if (word.Length < 2) return null;
            var keys = new StringBuilder();
            bool hangul = false;
            foreach (char c in word)
            {
                if (c == '_' || (c >= '0' && c <= '9')) { keys.Append(c); continue; }
                hangul = true;
                if (c >= '가' && c <= '힣')
                {
                    int n = c - '가';
                    keys.Append(Initial[n / 588]).Append(Vowels[n / 28 % 21]).Append(Finals[n % 28]);
                }
                else if (c >= 'ㄱ' && c <= 'ㅎ') keys.Append(Consonants[c - 'ㄱ']);
                else if (c >= 'ㅏ' && c <= 'ㅣ') keys.Append(Vowels[c - 'ㅏ']);
                else return null;
            }
            return hangul && words.TryGetValue(keys.ToString(), out result) ? result : null;
        }

        public bool DoubleSpace(string prefix, out string before, out string after)
        {
            before = after = null;
            if (string.IsNullOrEmpty(prefix) || prefix.Length < 3) return false;
            var suffix = prefix.Substring(prefix.Length - 2);
            if (" .\u00a0".IndexOf(suffix[0]) < 0 || " \u00a0".IndexOf(suffix[1]) < 0) return false;
            if (!Match(prefix.Substring(0, prefix.Length - 1), out string source, out string replacement)) return false;
            before = source + suffix[1];
            after = replacement.Substring(0, replacement.Length - 1);
            return true;
        }

        public bool Match(string prefix, out string before, out string after)
        {
            before = after = null;
            if (string.IsNullOrEmpty(prefix)) return false;
            int end = prefix.Length - 1;
            char separator = prefix[end];
            if (" \u00a0.,!?()[]{}:;/".IndexOf(separator) < 0) return false;
            int start = end;
            while (start > 0 && (char.IsLetterOrDigit(prefix[start-1]) || prefix[start-1] == '_')) start--;
            if (start == end || end - start >= 40) return false;
            string word = prefix.Substring(start, end - start);
            string replacement = Lookup(word);
            if (replacement == null)
            {
                foreach (string suffix in Suffixes)
                {
                    if (!word.EndsWith(suffix, StringComparison.Ordinal)) continue;
                    string stem = Lookup(word.Substring(0, word.Length - suffix.Length));
                    if (stem != null) { replacement = stem + suffix; break; }
                }
            }
            if (replacement == null) return false;
            before = word + separator;
            after = replacement + separator;
            return true;
        }
    }
}
