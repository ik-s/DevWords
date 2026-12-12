using System;
using System.IO;
using System.Text.Json;
using DevWords;

var data = File.ReadAllText(".build/terms.txt");
var engine = new Engine(data);
void Check(string typed, string expected)
{
    bool found = engine.Match(typed, out string before, out string after);
    if (found != (expected != null) || after != expected ||
        (found && !typed.EndsWith(before, StringComparison.Ordinal)))
        throw new Exception($"Input [{typed}] produced [{after}] instead of [{expected}]");
}
var examples = JsonSerializer.Deserialize<string[][]>(File.ReadAllText("Tests/examples.json"));
foreach (var row in examples) Check(row[0], row[1]);
var doubles = JsonSerializer.Deserialize<string[][]>(File.ReadAllText("Tests/DoubleSpace.json"));
foreach (var row in doubles) {
    bool found = engine.DoubleSpace(row[0], out string before, out string after);
    if (found != (row[1] != null) || after != row[1] || (found && !row[0].EndsWith(before,StringComparison.Ordinal)))
        throw new Exception("Double space: " + row[0]);
}
int words = 0, aliases = 0;
foreach (var line in data.Split('\n'))
{
    var fields = line.Split((char[])null, StringSplitOptions.RemoveEmptyEntries);
    if (fields.Length == 0 || fields[0].StartsWith("#")) continue;
    words++;
    for (int i = 1; i < fields.Length; i++)
    {
        Check(fields[i] + " ", fields[0] + " ");
        Check(fields[i] + "는 ", fields[0] + "는 ");
        if (!engine.DoubleSpace(fields[i] + "  ", out string before, out string after) ||
            before != fields[i] + "  " || after != fields[0] + " ")
            throw new Exception("Double space alias: " + fields[i]);
        aliases++;
    }
}
if (words != engine.WordCount || aliases != engine.AliasCount) throw new Exception("Dictionary count mismatch");
Console.WriteLine($"Passed {examples.Length + doubles.Length} cases, {words} entries and {aliases} aliases with particles.");
