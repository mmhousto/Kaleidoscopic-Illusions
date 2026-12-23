Shader "Illusions/stills/GhostTriangles"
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
                float2 g = p * 1.1;
                float3 bg = float3(0.93, 0.9, 0.84);
                float3 c = bg;
                for (int i = 0; i < 6; i++) {
                    float a = float(i) * 1.0472 + 1.5708;
                    float2 o = 0.78 * float2(cos(a), sin(a));
                    float2 q = rot(g - o, -(a + 3.14159));
                    float wedge = step(abs(atan2(q.y, q.x)), 0.5236);
                    float d = length(q);
                    float disc = smoothstep(0.32, 0.315, d);
                    c = lerp(c, lerp(float3(0.1, 0.08, 0.3), bg, wedge), disc);
                }
                return c;
            }

            KI_FRAG
            ENDCG
        }
    }
}
