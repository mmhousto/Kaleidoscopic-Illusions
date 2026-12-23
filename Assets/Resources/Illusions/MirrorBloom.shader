Shader "Illusions/first_sight/MirrorBloom"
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
                float2 q = kaleido(p, 6.0, t * 0.08);
                q += float2(0.35 * sin(t * 0.21), 0.3 * cos(t * 0.17));
                float v = sin(q.x * 9.0 + t * 0.6) + sin(q.y * 11.0 - t * 0.5) + sin(length(q) * 14.0 - t);
                return hue(v * 0.13 + t * 0.03) * (0.55 + 0.45 * sin(v * 2.2));
            }

            KI_FRAG
            ENDCG
        }
    }
}
