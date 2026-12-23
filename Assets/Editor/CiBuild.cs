using System;
using System.Linq;
using UnityEditor;
using UnityEditor.Build.Reporting;

namespace KI.EditorTools
{
    /// <summary>Unsigned test build for CI. It never touches the release keystore.</summary>
    public static class CiBuild
    {
        public static void Android()
        {
            PlayerSettings.Android.useCustomKeystore = false;
            PlayerSettings.Android.targetArchitectures = AndroidArchitecture.ARM64; // one is enough to prove it builds
            EditorUserBuildSettings.buildAppBundle = false;
            var report = BuildPipeline.BuildPlayer(new BuildPlayerOptions
            {
                scenes = EditorBuildSettings.scenes.Where(s => s.enabled).Select(s => s.path).ToArray(),
                locationPathName = "test-results/ci.apk",
                target = BuildTarget.Android
            });
            Console.WriteLine($"== BUILD {report.summary.result}, {report.summary.totalErrors} errors, {report.summary.totalSize / 1048576} MB");
            EditorApplication.Exit(report.summary.result == BuildResult.Succeeded ? 0 : 1);
        }
    }
}
