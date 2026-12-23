Shader "Illusions/candy/JellyBeans"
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
                float2 q = p * 2.4;
                float3 c = float3(0.98, 0.93, 0.82);
                float a = t * 0.2;
                for (int y = -1; y <= 1; y++) {
                    for (int x = -1; x <= 1; x++) {
                        float2 i = floor(q) + float2(float(x), float(y));
                        float h = hash(i);
                        float2 d = q - i - 0.5;
                        d = rot(d, h * 6.283 + a * (h > 0.5 ? 1.0 : -1.0));
                        d.y += 0.55 * d.x * d.x - 0.03;
                        float k = length(float2(max(abs(d.x) - 0.2, 0.0), d.y)) - 0.22;
                        float3 b = hue(h * 3.3) * 0.72 + 0.24;
                        b *= 1.05 - 1.3 * sat(-d.y);
                        b += 0.7 * smoothstep(0.06, 0.02, length(float2(max(abs(d.x + 0.02) - 0.12, 0.0), d.y - 0.11)));
                        c = lerp(c, c * 0.72, smoothstep(0.08, 0.0, k) * 0.7);
                        c = lerp(c, b, smoothstep(0.012, -0.012, k));
                    }
                }
                return c;
            }

            KI_FRAG
            ENDCG
        }
    }
}
