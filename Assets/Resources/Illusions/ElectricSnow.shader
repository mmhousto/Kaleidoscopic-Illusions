Shader "Illusions/neon/ElectricSnow"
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
                float2 q = p * 1.1;
                float g = 0.0;
                float s = 1.0;
                for (int i = 0; i < 5; i++) {
                    q = kaleido(q, 6.0, 0.12 * t * (modp(float(i), 2.0) * 2.0 - 1.0));
                    q.x -= 0.42;
                    q *= 1.75;
                    s *= 1.75;
                    g += 0.02 / (abs(q.y) / s * 4.0 + 0.012) * smoothstep(1.4, 0.0, abs(q.x)) * 0.35;
                }
                return tone(lerp(float3(0.35, 0.2, 1.0), float3(0.3, 1.0, 0.95), sat(length(p))) * g);
            }

            KI_FRAG
            ENDCG
        }
    }
}
