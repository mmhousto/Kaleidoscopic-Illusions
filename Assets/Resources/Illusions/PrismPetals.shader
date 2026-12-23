Shader "Illusions/neon/PrismPetals"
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
                float3 c = float3(0.0, 0.0, 0.0);
                for (int i = 0; i < 6; i++) {
                    float k = float(i);
                    float e = 0.22 + 0.17 * k + 0.1 * cos(a * (4.0 + modp(k, 3.0)) + t * (0.3 + 0.1 * k));
                    c += hue(k * 0.16 + t * 0.04) * 0.011 / (abs(r - e) + 0.007);
                }
                return tone(c);
            }

            KI_FRAG
            ENDCG
        }
    }
}
