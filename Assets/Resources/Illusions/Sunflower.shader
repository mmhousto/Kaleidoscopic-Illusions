Shader "Illusions/garden/Sunflower"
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
                float3 c = float3(0.25, 0.5, 0.75);
                float a = atan2(p.y, p.x);
                float r = length(p);
                for (int i = 0; i < 3; i++) {
                    float k = float(i);
                    float n = 17.0 - 2.0 * k;
                    float b = abs(frac((a + k * 0.17 + 0.03 * sin(t * 0.5 + k)) / 6.28318 * n) - 0.5);
                    float e = 1.08 - 0.13 * k - 0.95 * b * b * 4.0 * 0.42;
                    c = lerp(c, lerp(float3(0.92, 0.5, 0.04), float3(1.0, 0.86, 0.15), sat(r - 0.3 + 0.12 * k)) * (1.05 - 0.6 * b), smoothstep(0.008, -0.008, r - e));
                }
                c = lerp(c, float3(0.18, 0.09, 0.04), smoothstep(0.53, 0.51, r));
                for (int j = 1; j < 100; j++) {
                    float k = float(j);
                    float R = 0.05 * sqrt(k);
                    float2 o = R * float2(cos(k * 2.399963 + t * 0.06), sin(k * 2.399963 + t * 0.06));
                    float s = 0.017 + 0.005 * sin(k * 0.2 - t);
                    c = lerp(c, lerp(float3(0.55, 0.65, 0.15), float3(0.85, 0.5, 0.12), R * 2.0), smoothstep(s + 0.005, s - 0.004, length(p - o)));
                }
                return c;
            }

            KI_FRAG
            ENDCG
        }
    }
}
