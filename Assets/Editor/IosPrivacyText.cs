#if UNITY_IOS
using System.IO;
using UnityEditor;
using UnityEditor.Callbacks;
using UnityEditor.iOS.Xcode;

namespace KI.EditorTools
{
    /// <summary>Adds the text Apple requires before the tracking prompt may appear.</summary>
    static class IosPrivacyText
    {
        const string Reason = "This lets our ad partners show ads that match your interests. You can say no and still use everything.";

        [PostProcessBuild]
        static void AddTrackingText(BuildTarget target, string path)
        {
            if (target != BuildTarget.iOS) return;
            var file = Path.Combine(path, "Info.plist");
            var plist = new PlistDocument();
            plist.ReadFromFile(file);
            plist.root.SetString("NSUserTrackingUsageDescription", Reason);
            plist.WriteToFile(file);
        }
    }
}
#endif
