Shader "Illusions/frost/Snowflake"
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
                float2 q = kaleido(p, 6.0, t * 0.06);
                float d = abs(q.y);
                float g = smoothstep(1.02, 0.98, q.x) * glow(d);
                for (int i = 1; i < 6; i++) {
                    float k = float(i);
                    float L = 0.34 * (0.55 + 0.45 * sin(k * 2.1 + t * 0.35)) ;
                    float2 b = float2(0.17 * k, 0.0);
                    g += glow(seg(float2(q.x, abs(q.y)), b, b + L * float2(0.5, 0.866)));
                }
                return tone(lerp(float3(0.02, 0.07, 0.2), float3(0.1, 0.25, 0.45), exp(-length(p))) + float3(0.7, 0.92, 1.0) * g * 0.7);
            }

            KI_FRAG
            ENDCG
        }
    }
}
