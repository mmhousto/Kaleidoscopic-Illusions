Shader "Illusions/classics/Classic"
{
    Properties
    {
        [HideInInspector] _MainTex ("Unused", 2D) = "white" {}
        _T ("Time", Float) = 0
        _Size ("Output size", Vector) = (9, 16, 0, 0)
        _Variant ("Variant", Float) = 0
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

            float _Variant;

            float3 illusion(float2 p, float t)
            {
                float2 q = abs(p);
                float d = q.x + q.y;
                float2 g = abs(frac(p * 0.8 + 0.5) - 0.5);
                float k = _Variant;
                float s = lerp(g.x + g.y, d, modp(k, 2.0));
                return hue(k * 0.143 + 0.33) * step(0.5, frac(s * (7.0 + k) - t * 0.4));
            }

            KI_FRAG
            ENDCG
        }
    }
}
