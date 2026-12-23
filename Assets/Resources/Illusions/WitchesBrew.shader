Shader "Illusions/haunted/WitchesBrew"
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
                float r = length(p);
                float2 q = rot(p, 1.1 * exp(-r * 1.2) * sin(t * 0.2) + 2.2 * exp(-r));
                float n = fbm(q * 2.4 + float2(t * 0.09, -t * 0.12));
                float m = fbm(q * 2.6 + 3.0 * n + t * 0.07);
                float bands = 0.5 + 0.5 * sin(m * 24.0 - t * 0.5);
                float3 c = lerp(float3(0.16, 0.02, 0.26), float3(0.35, 0.95, 0.22), smoothstep(0.25, 0.9, bands) * (0.35 + 0.65 * m));
                c += float3(0.9, 1.0, 0.45) * smoothstep(0.82, 1.0, bands) * 0.4;
                for (int i = 0; i < 12; i++) {
                    float k = float(i);
                    float ph = frac(t * 0.13 + k * 0.37);
                    float2 o = float2(1.0 * sin(k * 2.7), 1.5 * cos(k * 1.9));
                    float R = 0.05 + 0.13 * ph;
                    float d = length(p - o);
                    float al = smoothstep(0.0, 0.2, ph) * smoothstep(1.0, 0.75, ph);
                    c = lerp(c, float3(0.55, 1.0, 0.35), al * 0.45 * smoothstep(R, R - 0.02, d));
                    c += al * float3(0.8, 1.0, 0.6) * smoothstep(0.02, 0.0, abs(d - R)) * 0.6;
                    c += al * smoothstep(0.03, 0.015, length(p - o - R * float2(-0.4, 0.45)));
                }
                return c;
            }

            KI_FRAG
            ENDCG
        }
    }
}
