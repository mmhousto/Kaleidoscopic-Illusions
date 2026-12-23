Shader "Illusions/synthwave/LaserFan"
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
                float3 c = float3(0.03, 0.0, 0.1) + float3(0.35, 0.03, 0.3) * exp(-abs(p.y + 1.0) * 1.2);
                for (int i = 0; i < 12; i++) {
                    float k = float(i) - 5.5;
                    float a = 1.5708 + k * 0.2 * (0.75 + 0.35 * sin(t * 0.45)) + 0.16 * sin(t * 0.33 + k);
                    float2 q = p - float2(k * 0.03, -1.02);
                    float d = abs(q.x * sin(a) - q.y * cos(a));
                    c += hue(0.8 + 0.035 * k + t * 0.02) * (0.005 / (d + 0.004)) * exp(-length(q) * 0.35) * 0.8;
                }
                return tone(c);
            }

            KI_FRAG
            ENDCG
        }
    }
}
