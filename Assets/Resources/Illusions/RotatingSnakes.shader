Shader "Illusions/stills/RotatingSnakes"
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
                float2 g = p * 1.35;
                float row = floor(g.y);
                g.x += 0.5 * modp(row, 2.0);
                float2 id = floor(g);
                float2 f = frac(g) - 0.5;
                float r = length(f);
                float a = atan2(f.y, f.x) / 6.28318;
                float dir = modp(id.x + id.y, 2.0) * 2.0 - 1.0;
                float ring = floor(log2(max(r, 0.004) / 0.5) * 2.4);
                float u = frac(dir * a * 12.0 + ring * 0.5);
                float3 c = u < 0.18 ? float3(0.03, 0.03, 0.04) : (u < 0.5 ? float3(0.12, 0.25, 0.85) : (u < 0.68 ? float3(1.0, 1.0, 1.0) : float3(0.93, 0.85, 0.16)));
                return r > 0.49 || r < 0.03 ? float3(0.52, 0.55, 0.5) : c;
            }

            KI_FRAG
            ENDCG
        }
    }
}
