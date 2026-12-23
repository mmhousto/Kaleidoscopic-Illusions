Shader "Illusions/candy/LollipopSwirl"
{
    Properties
    {
        [HideInInspector] _MainTex ("Unused", 2D) = "white" {}
        _T ("Time", Float) = 0
        _Size ("Output size", Vector) = (9, 16, 0, 0)
    }
    SubShader
    {
        Cull Off ZWrite Off ZTest Always
        Pass
        {
            CGPROGRAM
            #pragma target 3.5
            #pragma vertex KIVert
            #pragma fragment KIFrag
            #include "../../Shaders/KICommon.cginc"

            float3 illusion(float2 p, float t)
            {
                float3 c = float3(1.0, 0.86, 0.9);
                float2 q = p * 1.15;
                float2 id = floor(q);
                float2 f = (frac(q) - 0.5) * 2.0;
                float h = hash(id);
                float s = h > 0.5 ? 1.0 : -1.0;
                float r = length(f);
                float a = atan2(f.y, f.x);
                float w = frac((a * s + r * 5.5 - t * 0.5) / 6.28318 * 3.0);
                c = lerp(c, lerp(float3(1.0, 0.94, 0.95), float3(1.0, 0.8, 0.86), step(0.5, frac((p.x + p.y) * 4.0))), 0.8);
                c = lerp(c, float3(0.75, 0.5, 0.6), 0.5 * smoothstep(0.95, 0.75, length(f + float2(-0.06, 0.09))));
                float3 b = lerp(float3(1.0, 0.98, 0.97), hue(h * 1.7 + 0.03), smoothstep(0.46, 0.54, w < 0.5 ? w * 2.0 : 2.0 - w * 2.0));
                b *= 1.0 - 0.28 * r * r;
                b += 0.35 * smoothstep(0.25, 0.0, length(f - float2(-0.35, 0.4)));
                return lerp(c, b, smoothstep(0.86, 0.84, r));
            }

            KI_FRAG
            ENDCG
        }
    }
}
