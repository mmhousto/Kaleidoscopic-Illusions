#if UNITY_IOS
using System;
using System.IO;
using System.Linq;
using UnityEditor;
using UnityEditor.Build.Reporting;

namespace KI.EditorTools
{
    /// <summary>Makes the Xcode project in CI. Signing and compiling it needs a Mac.</summary>
    public static class CiBuild
    {
        const string Output = "test-results/ios";

        public static void Ios()
        {
            try
            {
                var report = BuildPipeline.BuildPlayer(new BuildPlayerOptions
                {
                    scenes = EditorBuildSettings.scenes.Where(s => s.enabled).Select(s => s.path).ToArray(),
                    locationPathName = Output,
                    target = BuildTarget.iOS
                });
                var summary = report.summary;
                Console.WriteLine($"== BUILD {summary.result}, {summary.totalErrors} errors, version {PlayerSettings.bundleVersion} ({PlayerSettings.iOS.buildNumber})");
                foreach (var name in new[] { "Podfile", "Info.plist" })
                {
                    var path = Path.Combine(Output, name);
                    Console.WriteLine($"== {name}\n{(File.Exists(path) ? File.ReadAllText(path) : "missing")}");
                }
                EditorApplication.Exit(summary.result == BuildResult.Succeeded ? 0 : 1);
            }
            catch (Exception e)
            {
                Console.WriteLine("== BUILD failed: " + e);
                EditorApplication.Exit(1);
            }
        }
    }
}
#endif
