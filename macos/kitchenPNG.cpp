// CPU rasterizer for the ASCII STL from macos/kitchen.sh.
#include <algorithm>
#include <cmath>
#include <fstream>
#include <iostream>
#include <string>
#include <vector>
using namespace std;

struct Vec { double x, y, z; };
struct Face { Vec normal, vertex[3]; };
struct RGB { unsigned char r, g, b; };
struct View {
    int width, height;
    // Orbit around (1600,0,1210) mm. Positive yaw looks from the right.
    double yaw, elevation, distance, focal, panX, panY, centerX, centerY;
    Vec light;
};

// Fitted to cabinet corners and drawer handles. Focal length and principal
// point are in pixels at 370 px width, so cropped views can be off center.
// World-space diffuse light calibrated against front, side and top panels.
const View views[] = {
    {1920,1200, 20.14,0.06,8149,584.54,-185,-97,185,115, {-.345,-.74,.58}},
    {1920,1200,-20.39,0.70,8692,631.82,-6,-96,185,115, {-.74,-.345,.58}},
    {1920,1200,-19.23,1.48,2479,514.78,-943,-699,185,115, {-.74,-.345,.58}},
    {1327,978,-29.41,11.09,6800,665,-20,101,187.4,135.4, {-.72,-.078,.66}},
    {1047,935, 20.04,8.26,7436,832,-399,291,210,181.83, {-.365,-.67,.68}},
    {3407,1945,18.18,6.26,1303,454.16,239,549,181.8,95.18, {-.365,-.67,.68}}
};

RGB shade(const Face &face, Vec light) {
    // STL loses SCAD colors. Match the planes in front.scad boards()
    // and the handles projecting beyond the relief on each cabinet.
    double x=0, y=0, z=0;
    for (auto v : face.vertex) { x+=v.x/3; y+=v.y/3; z+=v.z/3; }
    bool wall = y>=683.49 || x>=3222.49;
    bool bench = z>=950 && z<=999.5 && x>=439 && (y>=-20 || x>=2619);
    bool handle = (y < -34 && x<2500 && z<950)
        || (x<439 && y < -34 && z>950)
        || (x>480 && x<2770 && y>200 && y<266 && z>=1620)
        || (x>2560 && x<2605 && y < -90 && y > -510 && z<950)
        || (x>2760 && x<2805 && y<0 && y > -220 && z>2020);
    auto n=face.normal;
    bool wood = x<0.01 || z<0.01 || z>2419.99
        || (abs(z-1620)<.01 && y>280) || (abs(z-2020)<.01 && y> -500);
    Vec base = wall ? Vec{255,255,255} : bench || handle ? Vec{25,25,25}
             : wood ? Vec{212,204,191} : Vec{250,216,44};
    // Opposed key and fill lights illuminate both sides of the recesses.
    double k=.2+abs( n.x*light.x+n.y*light.y+n.z*light.z);
    auto channel=[k](double v){return (unsigned char)min(255.,round(k*v));};
    return {channel(base.x),channel(base.y),channel(base.z)};
}

void render(const vector<Face>& faces, const View &v, string path) {
    int w=v.width*2, h=v.height*2;
    vector<RGB> pixels(w*h, {255,255,229});
    vector<float> depth(w*h);
    double a=v.yaw*M_PI/180, b=v.elevation*M_PI/180, scale=w/370.;
    auto project=[&](Vec p) {
        p.x-=1600; p.z-=1210;
        double forward=p.x*sin(a)-p.y*cos(a);
        double inv=1/(v.distance-forward*cos(b)-p.z*sin(b));
        return Vec{scale*(v.centerX+v.focal*inv*(p.x*cos(a)+p.y*sin(a)+v.panX)),
                   scale*(v.centerY-v.focal*inv*(p.z*cos(b)-forward*sin(b)+v.panY)), inv};
    };
    for (const auto &face:faces) {
        Vec p=project(face.vertex[0]), q=project(face.vertex[1]), r=project(face.vertex[2]);
        double area=(q.x-p.x)*(r.y-p.y)-(q.y-p.y)*(r.x-p.x);
        if (area>=0) continue; // Back faces in screen coordinates (Y down).
        int left=max(0,int(min({p.x,q.x,r.x}))), right=min(w-1,int(max({p.x,q.x,r.x})));
        int top=max(0,int(min({p.y,q.y,r.y}))), bottom=min(h-1,int(max({p.y,q.y,r.y})));
        RGB color=shade(face,v.light);
        // Perspective-correct visibility via interpolated reciprocal depth.
        for(int y=top;y<=bottom;y++) for(int x=left;x<=right;x++) {
            double dx=x+.5-p.x, dy=y+.5-p.y;
            double u=(dx*(r.y-p.y)-dy*(r.x-p.x))/area;
            double t=(dy*(q.x-p.x)-dx*(q.y-p.y))/area;
            if(u<0 || t<0 || u+t>1) continue;
            float z=p.z+u*(q.z-p.z)+t*(r.z-p.z);
            int i=y*w+x;
            if(z>depth[i]) {depth[i]=z; pixels[i]=color;}
        }
    }
    ofstream out(path,ios::binary);
    out.exceptions(ios::failbit|ios::badbit);
    out<<"P6\n"<<w<<" "<<h<<"\n255\n";
    out.write(reinterpret_cast<const char*>(pixels.data()),pixels.size()*sizeof(RGB));
    out.close();
}

int main(int argc,char **argv) {
    if(argc!=3) return 1;
    ifstream input(argv[1]);
    vector<Face> faces;
    string token;
    while(input>>token && token!="endsolid") {
        if(token!="facet") continue;
        Face f;
        input>>token>>f.normal.x>>f.normal.y>>f.normal.z>>token>>token;
        for(auto &p:f.vertex) input>>token>>p.x>>p.y>>p.z;
        if(!input) break;
        faces.push_back(f);
    }
    if(faces.empty() || token!="endsolid") {
        cerr<<"Expected a complete OpenSCAD ASCII STL\n";
        return 1;
    }
    int index=0;
    for(const View &view:views)
        render(faces,view,string(argv[2])+"/kitchen"+to_string(++index)+".ppm");
}
