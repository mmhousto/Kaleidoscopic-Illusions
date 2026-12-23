Shader "Illusions/space/GalaxySpin"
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
                float2 q = float2(p.x, p.y * 1.5);
                q = rot(q, 0.5);
                float r = length(q);
                float a = atan2(q.y, q.x);
                float arm = pow(0.5 + 0.5 * cos(2.0 * a + 7.0 * log(r + 0.08) - t * 0.35), 2.0);
                float d = fbm(rot(q, -t * 0.1 / (r + 0.4)) * 4.0);
                float3 c = lerp(float3(0.25, 0.4, 1.0), float3(1.0, 0.55, 0.75), d) * arm * d * 1.9 * exp(-r * 1.3);
                c += float3(1.0, 0.85, 0.6) * 0.035 / (r * r + 0.035);
                return tone(c + stars(p * 10.0, t));
            }

            KI_FRAG
            ENDCG
        }
    }
}
