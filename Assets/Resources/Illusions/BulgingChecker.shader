Shader "Illusions/op_art/BulgingChecker"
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
                float b = 1.0 + 0.55 * sin(t * 0.6);
                float2 q = p / (1.0 + b * exp(-r * r * 2.6)) * 6.0;
                q += float2(t * 0.15, 0.0);
                return mono(aas(sin(q.x * 3.14159) * sin(q.y * 3.14159), 0.05));
            }

            KI_FRAG
            ENDCG
        }
    }
}
