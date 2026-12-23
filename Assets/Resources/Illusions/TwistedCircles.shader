Shader "Illusions/stills/TwistedCircles"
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
                float3 c = float3(0.5, 0.5, 0.5);
                float r = length(p);
                float a = atan2(p.y, p.x);
                for (int i = 0; i < 4; i++) {
                    float R = 0.32 + 0.2 * float(i);
                    float n = 20.0 + 12.0 * float(i);
                    float k = floor(a / 6.28318 * n) + 0.5;
                    float b = k * 6.28318 / n;
                    float2 q = rot(p - R * float2(cos(b), sin(b)), b + (modp(float(i), 2.0) * 2.0 - 1.0) * 0.3);
                    float m = max(abs(q.x), abs(q.y));
                    float e = smoothstep(0.047, 0.044, m) * smoothstep(0.033, 0.036, m);
                    c = lerp(c, mono(modp(k - 0.5, 2.0)), e);
                }
                return c;
            }

            KI_FRAG
            ENDCG
        }
    }
}
