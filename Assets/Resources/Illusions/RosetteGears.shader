Shader "Illusions/sacred/RosetteGears"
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
                float3 c = float3(0.05, 0.03, 0.09);
                for (int i = 0; i < 8; i++) {
                    float k = float(i);
                    float2 q = rot(p, t * 0.16 * (modp(k, 2.0) * 2.0 - 1.0));
                    float R = 1.7 * pow(0.76, k);
                    float a = atan2(q.y, q.x);
                    float d = length(q) - R * (1.0 + 0.075 * cos(a * 12.0));
                    float3 h = lerp(float3(0.98, 0.76, 0.32), float3(0.45, 0.1, 0.42), modp(k, 2.0));
                    c = lerp(c, h * (0.55 + 0.45 * sin(a * 12.0 + 1.5)), smoothstep(0.006, -0.006, d));
                }
                return c;
            }

            KI_FRAG
            ENDCG
        }
    }
}
