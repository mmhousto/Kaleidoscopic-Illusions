Shader "Illusions/sacred/StarLattice"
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
                float2 q = p * 2.2 + t * 0.05;
                float2 f = abs(frac(q) - 0.5);
                float an = 0.95 + 0.25 * sin(t * 0.3);
                float2 n = float2(sin(an), cos(an));
                float2 o = float2(0.5, 0.0);
                float d1 = dot(f - o, n);
                float d2 = dot(f - o.yx, n.yx);
                float d = min(abs(d1), abs(d2));
                float d3 = abs(dot(f - float2(0.5, 0.0), float2(0.7071, 0.7071)) );
                d = min(d, d3);
                float side = step(0.0, d1 * d2);
                float3 c = lerp(float3(0.03, 0.24, 0.34), float3(0.75, 0.32, 0.12), side);
                return lerp(float3(1.0, 0.9, 0.7), c, smoothstep(0.012, 0.022, d));
            }

            KI_FRAG
            ENDCG
        }
    }
}
