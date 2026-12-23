Shader "Illusions/op_art/MoireTwins"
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
                float2 o = float2(0.22 * sin(t * 0.37), 0.16 * cos(t * 0.29));
                float a = aas(sin(length(p - o) * 62.0), 0.4);
                float b = aas(sin(length(p + o) * 62.0), 0.4);
                return mono(abs(a - b));
            }

            KI_FRAG
            ENDCG
        }
    }
}
