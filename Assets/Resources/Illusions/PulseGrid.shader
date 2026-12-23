Shader "Illusions/first_sight/PulseGrid"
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
                float2 g = p * 7.0;
                float2 id = floor(g);
                float2 f = frac(g) - 0.5;
                float d = length(id) ;
                float s = 0.27 + 0.17 * sin(d * 0.75 - t * 1.5);
                return lerp(float3(0.05, 0.02, 0.12), hue(d * 0.045 - t * 0.05), smoothstep(0.03, -0.03, length(f) - s));
            }

            KI_FRAG
            ENDCG
        }
    }
}
