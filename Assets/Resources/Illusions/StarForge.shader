Shader "Illusions/fractals/StarForge"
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
                float2 q = rot(p, 0.15 * sin(t * 0.06)) * 1.15 + float2(0.12 * sin(t * 0.09), 0.0);
                float3 c = float3(0.02, 0.0, 0.05);
                float2 k = float2(0.86 + 0.05 * sin(t * 0.11), 0.7 + 0.05 * cos(t * 0.09));
                float trap = 9.0;
                float ring = 9.0;
                for (int i = 0; i < 4; i++) {
                    q = abs(q) / clamp(dot(q, q), 0.25, 1.2) - k;
                    trap = min(trap, abs(q.x));
                    ring = min(ring, abs(length(q) - 0.4));
                }
                c += lerp(float3(0.15, 0.25, 1.0), float3(1.0, 0.2, 0.7), 0.5 + 0.5 * sin(q.x * 2.5)) * exp(-trap * 12.0) + float3(1.0, 0.65, 0.3) * 0.012 / (ring + 0.012);
                return tone(c);
            }

            KI_FRAG
            ENDCG
        }
    }
}
