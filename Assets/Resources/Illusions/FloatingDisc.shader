Shader "Illusions/stills/FloatingDisc"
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
                float r = length(p);
                float s = r < 0.52 ? step(0.5, frac(p.x * 7.0 + 0.5 * step(0.5, frac(p.y * 1.75)))) : step(0.5, frac(p.y * 7.0 + 0.5 * step(0.5, frac(p.x * 1.75))));
                return lerp(float3(0.04, 0.04, 0.06), float3(0.95, 0.95, 0.9), s);
            }

            KI_FRAG
            ENDCG
        }
    }
}
