Shader "Illusions/first_sight/CafeWall"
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
                float2 q = p * 5.0;
                float row = floor(q.y);
                float fy = frac(q.y);
                q.x += (modp(row, 2.0) - 0.5) * (0.5 + 0.5 * sin(t * 0.35)) ;
                float tile = step(0.5, frac(q.x * 0.5));
                float3 c = lerp(float3(0.05, 0.05, 0.08), float3(0.96, 0.94, 0.9), tile);
                return lerp(float3(0.5, 0.5, 0.52), c, step(0.045, fy) * step(fy, 0.955));
            }

            KI_FRAG
            ENDCG
        }
    }
}
