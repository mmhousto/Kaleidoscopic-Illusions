Shader "Illusions/op_art/RippleSheet"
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
                float y = p.y * 16.0 + 2.6 * sin(p.x * 2.4 + t * 0.6) * cos(p.y * 1.7 - t * 0.35) + 1.2 * sin(p.x * 5.0 - t * 0.5);
                return mono(aas(sin(y * 1.9), 0.18));
            }

            KI_FRAG
            ENDCG
        }
    }
}
