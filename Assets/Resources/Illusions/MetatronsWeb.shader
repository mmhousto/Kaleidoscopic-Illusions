Shader "Illusions/sacred/MetatronsWeb"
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
                float g = 0.0;
                float2 q = kaleido(p, 6.0, t * 0.07);
                float w = 0.55 + 0.05 * sin(t * 0.5);
                float2 A = float2(w, 0.0);
                float2 B = float2(w * 0.5, w * 0.866);
                g += glow(seg(q, float2(0.0, 0.0), A * 2.4));
                g += glow(seg(q, A, B));
                g += glow(seg(q, A * 2.0, B));
                g += glow(seg(q, A * 2.0, B * 2.0));
                g += glow(seg(q, A * 2.0, B * -1.0));
                g += glow(abs(length(q - A) - 0.17));
                g += glow(abs(length(q - A * 2.0) - 0.17));
                g += glow(abs(length(q) - 0.17));
                return tone(lerp(float3(0.2, 0.9, 0.8), float3(1.0, 0.8, 0.35), sat(length(p))) * g * 0.8);
            }

            KI_FRAG
            ENDCG
        }
    }
}
