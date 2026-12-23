Shader "Illusions/candy/BubblegumPop"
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
                float3 c = lerp(float3(1.0, 0.55, 0.75), float3(0.65, 0.5, 1.0), sat(p.y * 0.35 + 0.5));
                c += 0.06 * smoothstep(0.02, -0.02, sin((p.x + p.y) * 14.0));
                for (int i = 0; i < 16; i++) {
                    float k = float(i);
                    float g = 0.5 + 0.5 * sin(t * 0.45 + k * 1.9);
                    float R = 0.1 + 0.3 * g;
                    float2 o = float2(0.95 * sin(k * 2.399), 1.7 * sin(k * 1.17 + 0.6));
                    float2 d = (p - o) / R;
                    float r = length(d);
                    float m = smoothstep(1.02, 0.98, r);
                    float3 b = lerp(hue(k * 0.13 + 0.92), float3(1.0, 1.0, 1.0), 0.45);
                    float rim = smoothstep(0.55, 1.0, r);
                    b = lerp(b, b * float3(0.85, 0.6, 0.85), rim);
                    b += 0.8 * smoothstep(0.24, 0.12, length((d - float2(-0.38, 0.42)) * float2(1.0, 1.3))) + 0.25 * smoothstep(0.12, 0.0, abs(r - 0.82)) * step(d.x - d.y, -0.2 + 1.2 * step(0.0, d.x));
                    c = lerp(c, b, m * 0.92);
                }
                return c;
            }

            KI_FRAG
            ENDCG
        }
    }
}
