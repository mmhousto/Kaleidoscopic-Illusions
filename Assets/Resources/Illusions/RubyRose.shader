Shader "Illusions/jewels/RubyRose"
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
                float a = atan2(p.y, p.x);
                float3 c = float3(0.1, 0.0, 0.03);
                for (int i = 0; i < 12; i++) {
                    float k = float(i);
                    float R = 1.65 * pow(0.8, k);
                    float n = 5.0;
                    float b = modp(a + k * 1.9 + 0.12 * sin(t * 0.4 + k * 0.6), 6.28318 / n) - 3.14159 / n;
                    float d = r * cos(b) - R * 0.8;
                    float s = 0.5 + 0.5 * sin(floor((a + k * 1.9) / 6.28318 * n) * 2.3 + k * 1.3 + t * 0.35);
                    float3 f = lerp(float3(0.42, 0.0, 0.08), float3(1.0, 0.16, 0.3), s) * (0.62 + 0.5 * sat(r / R));
                    f += float3(1.0, 0.6, 0.65) * 0.55 * smoothstep(0.018, 0.0, abs(d + 0.012));
                    f += 0.2 * smoothstep(0.02, 0.0, abs(b) * r);
                    c = lerp(c, f, smoothstep(0.004, -0.004, d));
                }
                return c;
            }

            KI_FRAG
            ENDCG
        }
    }
}
