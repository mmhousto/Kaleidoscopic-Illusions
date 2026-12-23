Shader "Illusions/stills/ScintillatingGrid"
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
                float2 g = p * 4.5;
                float2 f = abs(frac(g) - 0.5);
                float ln = smoothstep(0.1, 0.09, min(f.x, f.y));
                float dot0 = smoothstep(0.15, 0.135, length(f));
                return lerp(lerp(float3(0.02, 0.02, 0.03), float3(0.47, 0.47, 0.5), ln), float3(1.0, 1.0, 1.0), dot0);
            }

            KI_FRAG
            ENDCG
        }
    }
}
