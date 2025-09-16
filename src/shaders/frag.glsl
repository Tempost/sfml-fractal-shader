#define PI 3.14159

mat2 rot(float t){return mat2(cos(t),-sin(t),sin(t),cos(t));}

void mainImage( out vec4 fragColor, in vec2 fragCoord )
{
    vec2 uv0 = fragCoord/iResolution.xy;

    // lil blur so things remain mostly linear
    float blurSize = 2.0 / iResolution.y; // or y
    vec4 tx = vec4(0.0);
    for(int x=-1;x<=1;x++){
      for(int y=-1;y<=1;y++){
        vec2 offs = vec2(x,y)*blurSize;
        tx += texture(iChannel0, uv0+offs);
      }
    }
    tx /= 9.0;
    //tx = texture(iChannel0,uv0);

#if 0
    float whaamix = .5;
    vec3 blueRef   = normalize(vec3(0.0, 0.0, 1.0));   // pure blue
    vec3 yellowRef = normalize(vec3(1.0, 1.0, 0.0));   // pure yellow
    vec3 c = normalize(tx.rgb);
    vec2 whaa = vec2(
        max(dot(c, blueRef), 0.0),
        max(dot(c, yellowRef), 0.0)
    );
#else
    float whaamix = 1.;
    float BminusY = tx.b - 0.5*(tx.r+tx.g);
    vec2 whaa = vec2(
        clamp( BminusY * 2.0, 0.0, 1.0), // blueness
        clamp(-BminusY * 2.0, 0.0, 1.0)  // yellowness
    );
#endif

    vec2 uv = (fragCoord-.5*iResolution.xy)/iResolution.y;
    uv*=4.;

    vec2 p = uv;
    //Number of turbulence waves
    #define TURB_NUM 20.0
    //Turbulence wave amplitude
    #define TURB_AMP 0.7
    //Turbulence wave speed
    #define TURB_SPEED 0.3
    //Turbulence frequency
    #define TURB_FREQ 2.0
    //Turbulence frequency multiplier
    #define TURB_EXP 1.4

    //Turbulence starting scale
    float freq = TURB_FREQ;

    //Turbulence rotation matrix
    mat2 rot = mat2(0.6, -0.8, 0.8, 0.6);

    //Loop through turbulence octaves
    for(float i=0.0; i<TURB_NUM; i++)
    {
        //Scroll along the rotated y coordinate
        float phase = freq * (p * rot).y + TURB_SPEED*iTime + i;
        //Add a perpendicular sine wave offset
        p += TURB_AMP * rot[0] * sin(phase) / freq;

        //Rotate for the next octave
        rot *= mat2(0.6, -0.8, 0.8, 0.6);
        //Scale down for the next octave
        freq *= TURB_EXP; //+length(whaa)*0.01;
    }

    p += whaa*whaamix;
    //Subtle blue and yellow gradient
    vec3 col = 0.5*exp(0.1*sin(p.x*PI*4.)*vec3(2,0,-1));
    //Vary brightness
    col /= dot(cos(p*10.+TURB_SPEED*iTime),sin(-p.yx*10.*.618-TURB_SPEED*iTime))+2.0;
    //Exponential tonemap
    col = 1.0 - exp(-col);
    if (iMouse.z>.5) col = tx.rgb;
    fragColor = vec4(col,1);
}
