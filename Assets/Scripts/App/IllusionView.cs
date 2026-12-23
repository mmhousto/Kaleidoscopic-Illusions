using UnityEngine;
using UnityEngine.UI;

namespace KI
{
    /// <summary>
    /// Renders a shader illusion into a texture shown by a RawImage. Lowers its
    /// resolution when the device cannot keep up.
    /// </summary>
    [RequireComponent(typeof(RawImage))]
    public sealed class IllusionView : MonoBehaviour
    {
        const float MaxShortSide = 1080f;
        const float SlowFrame = 1f / 40f;
        const float LowestQuality = 0.4f;
        // Every illusion is composed to look good from this moment on.
        const float StartTime = 20f;

        static readonly int TimeId = Shader.PropertyToID("_T");
        static readonly int SizeId = Shader.PropertyToID("_Size");
        static readonly int VariantId = Shader.PropertyToID("_Variant");

        RawImage image;
        RenderTexture target;
        Material material;
        float time;
        float quality = 1f;
        float slowSeconds;

        /// <summary>1 is normal; gentle motion uses a lower value.</summary>
        public static float Speed = 1f;

        public Illusion Current { get; private set; }

        public void Show(Illusion illusion)
        {
            Clear();
            Current = illusion;
            if (illusion == null) return;
            material = CreateMaterial(illusion);
            time = StartTime;
            Render();
        }

        public void Clear()
        {
            Current = null;
            if (material != null) Destroy(material);
            if (target != null) { target.Release(); Destroy(target); }
            material = null;
            target = null;
        }

        public static Material CreateMaterial(Illusion illusion)
        {
            var shader = Resources.Load<Shader>(illusion.ShaderPath);
            if (shader == null)
            {
                Debug.LogError("Missing shader " + illusion.ShaderPath);
                return null;
            }
            var made = new Material(shader);
            made.SetFloat(VariantId, illusion.Variant);
            return made;
        }

        /// <summary>Draws one frame of an illusion, used for menu tiles.</summary>
        public static void RenderStill(Illusion illusion, RenderTexture into, float atTime = StartTime)
        {
            var still = CreateMaterial(illusion);
            if (still == null) return;
            Blit(still, into, atTime);
            Destroy(still);
        }

        static void Blit(Material material, RenderTexture into, float atTime)
        {
            material.SetFloat(TimeId, atTime);
            material.SetVector(SizeId, new Vector4(into.width, into.height));
            var previous = RenderTexture.active;
            Graphics.Blit(null, into, material);
            RenderTexture.active = previous;
        }

        void Update()
        {
            if (material == null) return;
            time += App.FrameSeconds * Speed;
            slowSeconds = App.RecordingFrame <= 0 && Time.unscaledDeltaTime > SlowFrame ? slowSeconds + Time.unscaledDeltaTime : 0f;
            if (slowSeconds > 0.75f && quality > LowestQuality)
            {
                quality = Mathf.Max(LowestQuality, quality * 0.8f);
                slowSeconds = 0f;
            }
            Render();
        }

        void Render()
        {
            if (material == null) return;
            if (image == null) image = GetComponent<RawImage>();
            var pixels = RectTransformUtility.PixelAdjustRect(image.rectTransform, image.canvas).size * image.canvas.scaleFactor;
            if (pixels.x < 1f || pixels.y < 1f) return;

            var scale = Mathf.Min(1f, MaxShortSide / Mathf.Min(pixels.x, pixels.y)) * quality;
            var width = Mathf.Max(16, Mathf.RoundToInt(pixels.x * scale));
            var height = Mathf.Max(16, Mathf.RoundToInt(pixels.y * scale));
            if (target == null || target.width != width || target.height != height)
            {
                if (target != null) { target.Release(); Destroy(target); }
                target = new RenderTexture(width, height, 0) { filterMode = FilterMode.Bilinear };
                image.texture = target;
            }
            Blit(material, target, time);
        }

        void OnDestroy() => Clear();
    }
}
