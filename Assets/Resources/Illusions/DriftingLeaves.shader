Shader "Illusions/stills/DriftingLeaves"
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
                float2 g = p * 4.0;
                float2 id = floor(g);
                float2 f = frac(g) - 0.5;
                float w = sin(id.x * 0.55 + 0.4) + sin(id.y * 0.55);
                float2 q = rot(f, w * 1.6);
                float d = length(q * float2(1.0, 1.7)) - 0.4;
                float e = smoothstep(0.01, -0.01, d);
                float rim = smoothstep(-0.13, -0.1, d);
                float3 edge = lerp(float3(0.02, 0.05, 0.02), float3(1.0, 1.0, 0.92), step(0.0, q.x));
                return lerp(float3(0.42, 0.62, 0.36), lerp(float3(0.2, 0.42, 0.28), edge, rim), e);
            }

            KI_FRAG
            ENDCG
        }
    }
}
