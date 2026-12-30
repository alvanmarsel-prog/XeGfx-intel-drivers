#include <VideoToolbox/VideoToolbox.h>
#include <dlfcn.h>
#include <stdio.h>
int main(void){
void *m=dlopen("/Library/GPUBundles/nvmtl-xe/libnmxvt.dylib",RTLD_NOW|RTLD_LOCAL);
if(!m)return 2;
int (*r)(int)=dlsym(m,"NMXVT_Register");
if(!r||r(1200))return 3;
for(int i=0;i<4;i++){
CFStringRef id=i%2?CFSTR("org.xegfx.videoencoder.hevc"):CFSTR("org.xegfx.videoencoder.avc");
CFMutableDictionaryRef d=CFDictionaryCreateMutable(0,0,&kCFTypeDictionaryKeyCallBacks,&kCFTypeDictionaryValueCallBacks);
CFDictionarySetValue(d,kVTVideoEncoderSpecification_EncoderID,id);
CFDictionarySetValue(d,kVTVideoEncoderSpecification_RequireHardwareAcceleratedVideoEncoder,kCFBooleanTrue);
VTCompressionSessionRef s=0;
int st=VTCompressionSessionCreate(NULL,1280,720,i%2?kCMVideoCodecType_HEVC:kCMVideoCodecType_H264,d,NULL,NULL,NULL,NULL,&s);
printf("create=%d\n",st);
if(st)return 4;
CFTypeRef a=0;
st=VTSessionCopyProperty(s,kVTCompressionPropertyKey_EncoderID,NULL,&a);
printf("property=%d match=%d\n",st,a&&CFEqual(a,id));
if(a){CFShow(a);CFRelease(a);}
VTCompressionSessionInvalidate(s);CFRelease(s);CFRelease(d);
}
}
