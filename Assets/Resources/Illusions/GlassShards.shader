Shader "Illusions/neon/GlassShards"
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
                float2 q = kaleido(p, 7.0, -t * 0.05) * 3.0 + float2(t * 0.12, sin(t * 0.2));
                float3 v = voronoi(q, t * 0.35);
                return hue(v.z + t * 0.02) * (0.35 + 0.75 * v.x) + 0.02 / (v.y + 0.03) * float3(0.6, 0.9, 1.0);
            }

            KI_FRAG
            ENDCG
        }
    }
}
