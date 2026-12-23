Shader "Illusions/fractals/Apollonian"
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
                float2 q = rot(p, t * 0.04) * 0.85;
                float s = 1.0;
                float o = 9.0;
                float b = 1.22 + 0.09 * sin(t * 0.2);
                for (int i = 0; i < 9; i++) {
                    q = -1.0 + 2.0 * frac(0.5 * q + 0.5);
                    float r2 = dot(q, q);
                    float k = b / r2;
                    q *= k;
                    s *= k;
                    o = min(o, abs(length(q) - 1.0));
                }
                float d = 0.25 * abs(q.y) / s;
                float v = pow(sat(d * 60.0), 0.25);
                return hue(o * 0.7 + 0.05 + t * 0.02) * v * (0.4 + 0.6 * exp(-o * 2.0)) + 0.05;
            }

            KI_FRAG
            ENDCG
        }
    }
}
