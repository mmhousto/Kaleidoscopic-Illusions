Shader "Illusions/clockwork/CogSteps"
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
                float2 q = p * 2.6 + float2(0.0, t * 0.12);
                float row = floor(q.y);
                float3 c;
                float x = q.x + row * 0.5;
                float f = frac(q.y);
                float u = frac(x);
                float tri = abs(u - 0.5);
                float top = f - 0.5 + tri * 0.5;
                if (f > 0.75 - tri * 0.5 && f > 0.25 + tri * 0.5) {
                    c = float3(0.93, 0.78, 0.5);
                }
                else if (u < 0.5) {
                    c = float3(0.62, 0.38, 0.2);
                }
                else {
                    c = float3(0.3, 0.16, 0.12);
                }
                float l = min(abs(f - 0.75 + tri * 0.5), min(abs(u - 0.5), min(u, 1.0 - u)));
                c *= 0.75 + 0.25 * smoothstep(0.0, 0.03, l);
                float g = length(float2(u - 0.5, (f - 0.78) * 1.6));
                float an = atan2((f - 0.78) * 1.6, u - 0.5) + t * 0.3 * (modp(row, 2.0) * 2.0 - 1.0);
                c = lerp(c, float3(0.45, 0.24, 0.1), smoothstep(0.01, 0.0, g - 0.12 - 0.02 * sin(an * 8.0)) * smoothstep(0.045, 0.055, g));
                return c;
            }

            KI_FRAG
            ENDCG
        }
    }
}
