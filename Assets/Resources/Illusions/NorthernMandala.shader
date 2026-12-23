Shader "Illusions/frost/NorthernMandala"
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
                float2 q = kaleido(p, 12.0, t * 0.05);
                float g = 0.0;
                for (int i = 1; i < 7; i++) {
                    float k = float(i);
                    float2 o = q - float2(0.16 * k, 0.0);
                    float d = abs(o.x) * 0.9 + abs(o.y) * (1.4 + 0.5 * sin(t * 0.4 + k)) - 0.065 * (1.0 + 0.15 * k);
                    g += 0.0055 / (abs(d) + 0.005) + 0.12 * smoothstep(0.0, -0.05, d);
                }
                return tone(lerp(float3(0.1, 0.95, 0.75), float3(0.55, 0.45, 1.0), 0.5 + 0.5 * sin(r * 5.0 - t * 0.5)) * g + float3(0.0, 0.03, 0.08));
            }

            KI_FRAG
            ENDCG
        }
    }
}
