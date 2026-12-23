Shader "Illusions/frost/IceCrystals"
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
                float2 q = kaleido(p, 6.0, 0.03 * t);
                float3 v = voronoi(q * 3.4 + float2(t * 0.06, 0.0), 0.0);
                float3 w = voronoi(q * 8.0 - float2(t * 0.05, 0.0), 0.0);
                float e = 0.018 / (v.y + 0.018) + 0.35 * 0.02 / (w.y + 0.02);
                return lerp(float3(0.05, 0.2, 0.42), float3(0.45, 0.78, 0.95), v.z * 0.6 + 0.3 * w.z) * (0.55 + 0.45 * sin(v.z * 20.0 + t * 0.5)) + float3(0.85, 0.97, 1.0) * e * 0.8;
            }

            KI_FRAG
            ENDCG
        }
    }
}
