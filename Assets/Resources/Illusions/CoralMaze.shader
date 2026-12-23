Shader "Illusions/ocean/CoralMaze"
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
                float2 q = p * 3.0;
                float v = 0.0;
                q += 0.55 * float2(vnoise(q + t * 0.06), vnoise(q + 7.0 - t * 0.05));
                for (int i = 0; i < 7; i++) {
                    float a = float(i) * 0.8976 + 0.3;
                    v += cos(dot(q, float2(cos(a), sin(a))) * 5.2 + sin(a * 5.0) * 3.0 + t * 0.16 * sin(a * 3.0));
                }
                float m = smoothstep(-0.25, 0.25, v);
                float e = smoothstep(0.9, 0.0, abs(v));
                return lerp(float3(0.02, 0.16, 0.25), float3(1.0, 0.42, 0.36), m) + e * float3(0.35, 0.28, 0.15);
            }

            KI_FRAG
            ENDCG
        }
    }
}
