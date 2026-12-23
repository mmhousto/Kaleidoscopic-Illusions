Shader "Illusions/neon/PlasmaMirror"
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
                float2 q = abs(rot(p, t * 0.07));
                q = abs(rot(q - 0.45, 0.785));
                float v = 0.0;
                float2 w = q * 3.0;
                for (int i = 0; i < 4; i++) {
                    w += float2(sin(w.y * 1.6 + t * 0.35), cos(w.x * 1.5 - t * 0.3)) * 0.7;
                    v += sin(w.x + w.y);
                }
                return hue(v * 0.16 + 0.65) * (0.25 + 0.75 * pow(0.5 + 0.5 * sin(v * 2.0), 2.0));
            }

            KI_FRAG
            ENDCG
        }
    }
}
