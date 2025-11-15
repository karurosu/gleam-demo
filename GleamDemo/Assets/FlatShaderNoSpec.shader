Shader "Custom/FlatShaderBaker" {
	Properties {
      _ColorShadow ("Shadow", Color) = (0.0, 0.0, 0.0, 1.0)
      _ColorLight ("Light", Color) = (0.0, 0.0, 0.0, 1.0)
      _ColorThreeshold ("Threeshold", Range(0.0,1.0)) = 0.8
      _DirectThreeshold ("Direct Threeshold", Range(0.0,1.0)) = 0.8
      _SpecThreeshold ("Spec Threeshold", Range(0.0,1.0)) = 0.8
      _SpecWidth ("Spec Width", Range(0.0,1.0)) = 0.95
      _BumpMap ("Bumpmap", 2D) = "bump" {}
    }
	SubShader {
		Tags { "RenderType"="Opaque" }
		
		CGPROGRAM
		#pragma surface surf BlinnPhong3 noambient addshadow fullforwardshadows
		
		struct Input {
			float4 color: COLOR;
			float2 uv_MainTex;
        	float2 uv_BumpMap;
		};
		
		fixed4 _ColorShadow;
		fixed4 _ColorLight;
		fixed _ColorThreeshold;
		fixed _DirectThreeshold;
		fixed _SpecThreeshold;
		fixed _SpecWidth;
		sampler2D _BumpMap;
		
		half4 LightingBlinnPhong3 (SurfaceOutput s, fixed3 lightDir, half3 viewDir, fixed atten)
		{
			fixed4 c;
			
			#if defined(SPOT)
			fixed mult = 1.2;
			bool r = false;
			#elif defined(DIRECTIONAL)
			fixed mult = 1;
			bool r = true;
			#else
			fixed mult = atten * 20;
			bool r = false;
			#endif

			fixed diff = max(0.0, dot(s.Normal, lightDir)) * mult;

			if (atten > 0 && (diff > _ColorThreeshold) ) {
				#ifdef DIRECTIONAL
					if (diff > _DirectThreeshold) {
						c.rgb =  _LightColor0.rgb;
					} else {
						c.rgb = _ColorShadow.rgb;
					}
				#else
					c.rgb = _LightColor0.rgb;
				#endif
				
			} else {
				//fixed angle = max(0.0, dot(s.Normal, viewDir));

				//if (atten > 0.1 && angle < _SpecThreeshold && angle > _SpecWidth ) {
				//	#ifdef DIRECTIONAL
				//		c.rgb = _ColorLight.rgb;
				//	#else
				//		c.rgb = _LightColor0.rgb;
				//	#endif
				//}
				//else {
				//	c.rgb = _ColorShadow.rgb;
				//}
			}

			c.a = 1.0;
			return c;
		}
		
		void surf (Input IN, inout SurfaceOutput o) {
			//o.Albedo = 0;
			o.Specular = 0.5;
			o.Gloss = 0.5;
			o.Normal = UnpackNormal (tex2D (_BumpMap, IN.uv_BumpMap));
		}

		ENDCG
	} 
	Fallback "Off"
}