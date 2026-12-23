Shader "Illusions/space/WarpDrive"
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
                float3 c = float3(0.01, 0.01, 0.04);
                float a = atan2(p.y, p.x);
                float r = length(p);
                for (int i = 0; i < 4; i++) {
                    float k = float(i);
                    float n = 40.0 + 17.0 * k;
                    float id = floor((a / 6.28318 + 0.5) * n);
                    float h = hash(float2(id, k * 7.0));
                    float z = frac(h * 9.0 + t * (0.12 + 0.12 * h));
                    float d = z * z * 2.2;
                    float w = abs(frac((a / 6.28318 + 0.5) * n) - 0.5) * 6.28318 * r / n;
                    c += lerp(float3(0.6, 0.75, 1.0), float3(1.0, 0.75, 0.9), h) * smoothstep(0.009, 0.0, w) * smoothstep(0.05 + 0.3 * z, 0.0, abs(r - d)) * z;
                }
                return c + float3(0.12, 0.08, 0.3) * exp(-r * 4.0);
            }

            KI_FRAG
            ENDCG
        }
    }
}
