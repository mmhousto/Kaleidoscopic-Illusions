Shader "Illusions/fractals/MandelDive"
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
                float w = 0.5 - 0.5 * cos(t * 0.1);
                float zoom = exp(-w * 6.5);
                float2 c0 = float2(-0.745, 0.113) + rot(p, t * 0.03) * 1.3 * zoom;
                float2 z = float2(0.0, 0.0);
                float n = 0.0;
                float m = 0.0;
                for (int i = 0; i < 96; i++) {
                    z = float2(z.x * z.x - z.y * z.y, 2.0 * z.x * z.y) + c0;
                    m = dot(z, z);
                    if (m > 64.0) break;
                    n += 1.0;
                }
                float s = n - log2(max(log2(max(m, 1.001)), 0.001)) + 2.0;
                return n > 95.0 ? float3(0.01, 0.0, 0.03) : float3(0.5, 0.5, 0.5) + 0.5 * cos(6.28318 * (sqrt(s) * 0.21 + float3(0.55, 0.65, 0.8)) );
            }

            KI_FRAG
            ENDCG
        }
    }
}
