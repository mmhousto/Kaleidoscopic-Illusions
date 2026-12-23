Shader "Illusions/garden/MossCells"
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
                float2 q = p * 3.2;
                q += 0.25 * float2(sin(p.y * 3.0 + t * 0.3), cos(p.x * 3.0 - t * 0.25));
                float3 v = voronoi(q, t * 0.3);
                float3 c = lerp(float3(0.1, 0.32, 0.12), float3(0.72, 0.85, 0.28), v.z);
                c *= smoothstep(0.0, 0.14, v.y) * (1.15 - 0.75 * v.x);
                return c + float3(1.0, 0.75, 0.85) * smoothstep(0.13, 0.08, v.x) * step(0.55, v.z);
            }

            KI_FRAG
            ENDCG
        }
    }
}
