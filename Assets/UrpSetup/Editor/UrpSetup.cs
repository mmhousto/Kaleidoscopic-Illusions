using System;
using System.Linq;
using UnityEditor;
using UnityEngine;
using UnityEngine.Rendering;
using UnityEngine.Rendering.Universal;

public static class UrpSetup
{
    public static void Run()
    {
        try
        {
            const string package = "Packages/com.unity.render-pipelines.universal";
            if (!AssetDatabase.IsValidFolder("Assets/Settings")) AssetDatabase.CreateFolder("Assets", "Settings");
            var renderer = ScriptableObject.CreateInstance<Renderer2DData>();
            AssetDatabase.CreateAsset(renderer, "Assets/Settings/Renderer2D.asset");
            ResourceReloader.ReloadAllNullIn(renderer, package);
            var urp = UniversalRenderPipelineAsset.Create(renderer);
            AssetDatabase.CreateAsset(urp, "Assets/Settings/URP.asset");
            ResourceReloader.ReloadAllNullIn(urp, package);
            // Flat sprites and screen-filling shaders: no light, shadow, depth or HDR work.
            urp.supportsHDR = false;
            urp.msaaSampleCount = 1;
            urp.supportsCameraDepthTexture = false;
            urp.supportsCameraOpaqueTexture = false;
            var saved = new SerializedObject(urp);
            foreach (var name in new[] { "m_MainLightRenderingMode", "m_AdditionalLightsRenderingMode" })
            {
                var p = saved.FindProperty(name);
                if (p == null) Console.WriteLine("== MISSING " + name); else p.intValue = 0;
            }
            foreach (var name in new[] { "m_MainLightShadowsSupported", "m_AdditionalLightShadowsSupported", "m_SoftShadowsSupported" })
            {
                var p = saved.FindProperty(name);
                if (p == null) Console.WriteLine("== MISSING " + name); else p.boolValue = false;
            }
            saved.ApplyModifiedPropertiesWithoutUndo();

            GraphicsSettings.defaultRenderPipeline = urp;
            var current = QualitySettings.GetQualityLevel();
            for (var i = 0; i < QualitySettings.names.Length; i++)
            {
                QualitySettings.SetQualityLevel(i, false);
                QualitySettings.renderPipeline = urp;
            }
            QualitySettings.SetQualityLevel(current, false);
            AssetDatabase.SaveAssets();
            foreach (var path in AssetDatabase.FindAssets("Sprite t:Material", new[] { package }).Select(AssetDatabase.GUIDToAssetPath).Distinct())
            {
                var m = AssetDatabase.LoadAssetAtPath<Material>(path);
                AssetDatabase.TryGetGUIDAndLocalFileIdentifier(m, out var guid, out long id);
                Console.WriteLine($"== MATERIAL {path} {m.shader.name} {guid} {id}");
            }
            Console.WriteLine($"== URP {GraphicsSettings.defaultRenderPipeline.name}, current {GraphicsSettings.currentRenderPipeline}, renderer {urp.scriptableRenderer}");
            AssetDatabase.SaveAssets();
            EditorApplication.Exit(0);
        }
        catch (Exception e) { Console.WriteLine("== FAILED " + e); EditorApplication.Exit(1); }
    }
}
