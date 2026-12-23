#if UNITY_ANDROID
using System;
using System.IO;
using System.Linq;
using UnityEditor;
using UnityEditor.Build.Reporting;

namespace KI.EditorTools
{
    /// <summary>Unsigned test build for CI. It never touches the release keystore.</summary>
    public static class CiBuild
    {
        const string Output = "test-results/ci.apk";
        const string PluginFolder = "Assets/Plugins/Android";

        public static void Android()
        {
            try
            {
                PlayerSettings.Android.useCustomKeystore = false;
                PlayerSettings.Android.targetArchitectures = AndroidArchitecture.ARM64; // one is enough to prove it builds
                EditorUserBuildSettings.buildAppBundle = false;
                ResolveNativeSdks();
                var report = BuildPipeline.BuildPlayer(new BuildPlayerOptions
                {
                    scenes = EditorBuildSettings.scenes.Where(s => s.enabled).Select(s => s.path).ToArray(),
                    locationPathName = Output,
                    target = BuildTarget.Android
                });
                var summary = report.summary;
                Console.WriteLine($"== BUILD {summary.result}, {summary.totalErrors} errors, APK {(File.Exists(Output) ? new FileInfo(Output).Length / 1048576 : 0)} MB");
                EditorApplication.Exit(summary.result == BuildResult.Succeeded ? 0 : 1);
            }
            catch (Exception e)
            {
                Console.WriteLine("== BUILD failed: " + e);
                EditorApplication.Exit(1);
            }
        }

        // The Editor does this by itself through dialogs, which batch mode does not show.
        static void ResolveNativeSdks()
        {
            var templates = Path.Combine(BuildPipeline.GetPlaybackEngineDirectory(BuildTarget.Android, BuildOptions.None), "Tools/GradleTemplates");
            Directory.CreateDirectory(PluginFolder);
            foreach (var name in new[] { "mainTemplate.gradle", "settingsTemplate.gradle", "gradleTemplate.properties" })
                File.Copy(Path.Combine(templates, name), Path.Combine(PluginFolder, name), true);
            AssetDatabase.Refresh();

            var resolver = AppDomain.CurrentDomain.GetAssemblies()
                .Select(a => a.GetType("GooglePlayServices.PlayServicesResolver")).First(t => t != null);
            var resolved = resolver.GetMethod("ResolveSync").Invoke(null, new object[] { true });
            Console.WriteLine("== RESOLVED " + resolved);
            Console.WriteLine(string.Join("\n", File.ReadLines(Path.Combine(PluginFolder, "mainTemplate.gradle")).Where(l => l.Contains("implementation"))));
            AssetDatabase.Refresh();
        }
    }
}
#endif
