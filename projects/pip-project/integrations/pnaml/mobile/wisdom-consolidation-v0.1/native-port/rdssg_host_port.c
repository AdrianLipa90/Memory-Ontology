#define _POSIX_C_SOURCE 200809L
#include <json-c/json.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <sys/wait.h>
#include <sys/types.h>
#include <poll.h>
#include <signal.h>
#include <errno.h>
#include <time.h>
#include <limits.h>
/* Host compatibility only. No PNCS/PNV interpretation or transport replacement. */
static const char *review_dir=NULL;
static char review_bin[PATH_MAX];
/* Per-session host observation; no persistent write, no invented history. */
static int last_preflight[5]={-1,-1,-1,-1,-1};
static const char *binary="./pnv-avx2-orbit";
static const char *const names[]={"field","palace","path","orbit","store"};
static const char *const commands[][7]={
 {"./pnv-avx2-orbit","--rdssg-field","RDSSG_MACHINE_FIELD_V0_1.pnv","field_fixture.bin",NULL},
 {"./pnv-avx2-orbit","--palace36","PIP_HILBERT_PALACE_36D_V0_1.pnv","palace_fixture.bin",NULL},
 {"./pnv-avx2-orbit","--palace-path","PIP_HILBERT_PALACE_PATH_V0_1.pnv","path_fixture.bin",NULL},
 {"./pnv-avx2-orbit","--palace-orbit","PIP_HILBERT_PALACE_ORBIT_V0_1.pnv","PIP_HILBERT_PALACE_36D_V0_1.pnv","orbit_fixture.bin","orbit_params.bin",NULL},
 {"/bin/bash","test_store.sh",NULL}
};
static json_object *str(const char *s){return json_object_new_string(s);}
static void put(json_object *o,const char *k,json_object *v){json_object_object_add(o,k,v);}
static json_object *get(json_object *o,const char *k){json_object *v=NULL; return o&&json_object_get_type(o)==json_type_object&&json_object_object_get_ex(o,k,&v)?v:NULL;}
static const char *string(json_object *o){return o&&json_object_get_type(o)==json_type_string?json_object_get_string(o):NULL;}
static json_object *flag(int b){return json_object_new_boolean(b);}
static int cpu_ok(void){__builtin_cpu_init();return !!__builtin_cpu_supports("avx2");}
static long long ms(void){struct timespec t;clock_gettime(CLOCK_MONOTONIC,&t);return (long long)t.tv_sec*1000+t.tv_nsec/1000000;}
static json_object *invoke_command(const char *operation,const char *scope,const char *const *command,const char *marker,const char *cwd){
 json_object *o=json_object_new_object();put(o,"operation",str(operation));put(o,"scope",str(scope));
 if(!cpu_ok()||access(command[0],X_OK)){put(o,"exit_code",json_object_new_int(126));put(o,"output",str("Native executable unavailable or AVX2 unsupported"));put(o,"pass",flag(0));return o;}
 int p[2],status=-1,failed=0;char output[32768];size_t len=0;output[0]=0;
 if(pipe(p)){put(o,"exit_code",json_object_new_int(125));put(o,"output",str("pipe failed"));put(o,"pass",flag(0));return o;}
 pid_t pid=fork();if(pid==0){setpgid(0,0);close(p[0]);if(dup2(p[1],1)<0||dup2(p[1],2)<0)_exit(125);close(p[1]);if(cwd&&chdir(cwd))_exit(126);execv(command[0],(char *const *)command);_exit(126);}
 close(p[1]);if(pid<0){close(p[0]);put(o,"exit_code",json_object_new_int(125));put(o,"output",str("fork failed"));put(o,"pass",flag(0));return o;} (void)setpgid(pid,pid);
 long long deadline=ms()+30000;
 for(;;){long long left=deadline-ms();if(left<=0){failed=124;break;}struct pollfd f={.fd=p[0],.events=POLLIN|POLLHUP};int n=poll(&f,1,(int)left);if(n<0&&errno==EINTR)continue;if(n<=0){failed=124;break;}
  char chunk[4096];ssize_t r=read(p[0],chunk,sizeof(chunk));if(r<0&&errno==EINTR)continue;if(r<0){failed=125;break;}if(!r)break;if(len+(size_t)r>=sizeof(output)){failed=125;break;}memcpy(output+len,chunk,(size_t)r);len+=(size_t)r;output[len]=0;
 }
 close(p[0]);if(failed){kill(-pid,SIGKILL);kill(pid,SIGKILL);}while(waitpid(pid,&status,0)<0&&errno==EINTR){}
 int code=failed?failed:WIFEXITED(status)?WEXITSTATUS(status):125;

 int pass=code==0&&strstr(output,marker)!=NULL;
 put(o,"exit_code",json_object_new_int(code));put(o,"output",json_object_new_string_len(output,(int)len));put(o,"pass",flag(pass));return o;
}
static json_object *invoke(int i){
 const char *marker[]={"MODES=6 PLUS=","PROPOSAL_ONLY WRITE=NONE","READ_ONLY WRITE=NONE","ORBIT_PROPOSAL_ONLY WRITE=NONE","PALACE_STORE_TEST_GROUPS=16 PASS; NEGATIVE=12 PASS"};
 return invoke_command(names[i],"packaged synthetic fixture; no live AUX or admission",commands[i],marker[i],NULL);
}
static int oneof(const char *value,const char *const *values,size_t n){for(size_t i=0;value&&i<n;i++)if(!strcmp(value,values[i]))return 1;return 0;}
static const char *tools_json="{\"tools\":[{\"name\":\"rdssg_native_status\",\"description\":\"Inspect this local native RDSSG host port. Does not report live NOEMA.\",\"inputSchema\":{\"type\":\"object\",\"properties\":{},\"additionalProperties\":false}},{\"name\":\"rdssg_native_test\",\"description\":\"Execute existing native RDSSG/PNV Hotel synthetic fixtures and return real process output; store test uses temporary media. No live state or arbitrary code.\",\"inputSchema\":{\"type\":\"object\",\"properties\":{\"operation\":{\"type\":\"string\",\"enum\":[\"field\",\"palace\",\"path\",\"orbit\",\"store\",\"all\"]}},\"required\":[\"operation\"],\"additionalProperties\":false}}]}";
static json_object *error(int code,const char *message){json_object *o=json_object_new_object();put(o,"code",json_object_new_int(code));put(o,"message",str(message));return o;}
static json_object *tool_result(json_object *data,int fail){json_object *r=json_object_new_object(),*a=json_object_new_array(),*t=json_object_new_object();put(t,"type",str("text"));put(t,"text",str(json_object_to_json_string_ext(data,JSON_C_TO_STRING_PLAIN)));json_object_array_add(a,t);put(r,"content",a);put(r,"structuredContent",data);put(r,"isError",flag(fail));return r;}
static json_object *dispatch(json_object *m){
 json_object *id=NULL;int has_id=m&&json_object_get_type(m)==json_type_object&&json_object_object_get_ex(m,"id",&id);
 const char *method=string(get(m,"method"));if(!method||!string(get(m,"jsonrpc"))||strcmp(string(get(m,"jsonrpc")),"2.0")) {json_object *r=json_object_new_object();put(r,"jsonrpc",str("2.0"));put(r,"id",NULL);put(r,"error",error(-32600,"Invalid Request"));return r;}if(!has_id)return NULL;
 json_object *r=json_object_new_object(),*params=get(m,"params"),*result=NULL,*err=NULL;put(r,"jsonrpc",str("2.0"));put(r,"id",json_object_get(id));
 if(!strcmp(method,"initialize")){const char *v=string(get(params,"protocolVersion"));result=json_tokener_parse("{\"capabilities\":{\"tools\":{\"listChanged\":false}},\"serverInfo\":{\"name\":\"rdssg-native-host-port\",\"version\":\"1.0.0\"}}");put(result,"protocolVersion",str(v&&(!strcmp(v,"2025-06-18")||!strcmp(v,"2025-03-26")||!strcmp(v,"2024-11-05"))?v:"2024-11-05"));}
 else if(!strcmp(method,"ping"))result=json_object_new_object();
 else if(!strcmp(method,"tools/list")){
 result=json_tokener_parse(tools_json);
 json_object_array_add(get(result,"tools"),json_tokener_parse("{\"name\":\"rdssg_native_review\",\"description\":\"Read-only native REVIEW of an explicitly host-bound isolated PNStore diagnostic image; no admission or execution.\",\"inputSchema\":{\"type\":\"object\",\"properties\":{\"operation\":{\"enum\":[\"field\",\"palace\",\"path\",\"orbit\",\"store\"]},\"clue\":{\"enum\":[\"none\",\"changed\",\"stale\",\"conflict\"]},\"risk\":{\"enum\":[\"safe\",\"unsafe\"]}},\"required\":[\"operation\",\"clue\",\"risk\"],\"additionalProperties\":false}}"));
 json_object_array_add(get(result,"tools"),json_tokener_parse("{\"name\":\"rdssg_native_review_auto\",\"description\":\"Derive a clue from observed recovery of static PNTERM preflight within this port session, then invoke read-only REVIEW.\",\"inputSchema\":{\"type\":\"object\",\"properties\":{\"operation\":{\"enum\":[\"field\",\"palace\",\"path\",\"orbit\",\"store\"]},\"risk\":{\"enum\":[\"safe\",\"unsafe\"]}},\"required\":[\"operation\",\"risk\"],\"additionalProperties\":false}}"));
 }
 else if(!strcmp(method,"tools/call")){
  const char *name=string(get(params,"name"));json_object *args=get(params,"arguments");
  if(name&&!strcmp(name,"rdssg_native_status")&&(!args||(json_object_get_type(args)==json_type_object&&!json_object_object_length(args)))){json_object *d=json_object_new_object();put(d,"mode",str("local stdio compatibility boundary"));put(d,"native_executable",flag(access(binary,X_OK)==0));put(d,"avx2",flag(cpu_ok()));put(d,"live_noema",str("UNVERIFIED"));put(d,"pnv_backend",str("Memory-Ontology f647280f; RDSSG-Machine-Browser ffe941ad"));result=tool_result(d,0);}
  else if(name&&!strcmp(name,"rdssg_native_review_auto")&&args&&json_object_get_type(args)==json_type_object&&json_object_object_length(args)==2){
   const char *op=string(get(args,"operation")),*risk=string(get(args,"risk"));
   const char *const risks[]={"safe","unsafe"}; int ix=-1;
   for(int i=0;op&&i<5;i++)if(!strcmp(op,names[i]))ix=i;
   if(ix<0||!oneof(risk,risks,2))err=error(-32602,"Invalid automatic REVIEW argument");
   else if(!review_dir){json_object *d=json_object_new_object();put(d,"status",str("BLOCKED_UNBOUND_STORE"));put(d,"pass",flag(0));result=tool_result(d,1);}
   else {
    const char *const check[]={"/usr/bin/sha256sum","-c","--quiet","pnterm/STATIC_SHA256SUMS",NULL};
    json_object *pre=invoke_command("pnterm-preflight","static package manifest only",check,"",NULL);
    int code=json_object_get_int(get(pre,"exit_code"));
    /* 0/1 are checksum success/failure; execution errors remain unknown. */
    int current=code==0?1:code==1?0:-1,previous=last_preflight[ix];
    const char *clue=previous==0&&current==1?"changed":"none";
    if(current!=-1)last_preflight[ix]=current;
    const char *const cmd[]={review_bin,"review",op,clue,risk,NULL};
    json_object *d=invoke_command("review-auto","isolated diagnostic PNStore; no canonical admission",cmd,"WRITE=NONE",review_dir);
    put(d,"preflight",pre);put(d,"previous_preflight",str(previous<0?"UNKNOWN":previous?"PASS":"FAIL"));put(d,"current_preflight",str(current<0?"UNKNOWN":current?"PASS":"FAIL"));put(d,"derived_clue",str(clue));
    result=tool_result(d,!json_object_get_boolean(get(d,"pass")));
   }
  }
  else if(name&&!strcmp(name,"rdssg_native_review")&&args&&json_object_get_type(args)==json_type_object&&json_object_object_length(args)==3){
   const char *op=string(get(args,"operation")),*clue=string(get(args,"clue")),*risk=string(get(args,"risk"));
   const char *const clues[]={"none","changed","stale","conflict"},*const risks[]={"safe","unsafe"};
   if(!oneof(op,names,5)||!oneof(clue,clues,4)||!oneof(risk,risks,2))err=error(-32602,"Invalid REVIEW argument");
   else if(!review_dir){json_object *d=json_object_new_object();put(d,"status",str("BLOCKED_UNBOUND_STORE"));put(d,"pass",flag(0));result=tool_result(d,1);}
   else {const char *const cmd[]={review_bin,"review",op,clue,risk,NULL};json_object *d=invoke_command("review","isolated diagnostic PNStore; no canonical admission",cmd,"WRITE=NONE",review_dir);result=tool_result(d,!json_object_get_boolean(get(d,"pass")));}
  }
  else if(name&&!strcmp(name,"rdssg_native_test")&&args&&json_object_get_type(args)==json_type_object&&json_object_object_length(args)==1){const char *op=string(get(args,"operation"));int ix=-1;for(int i=0;op&&i<5;i++)if(!strcmp(op,names[i]))ix=i;
   if(ix>=0){json_object *d=invoke(ix);result=tool_result(d,!json_object_get_boolean(get(d,"pass")));}
   else if(op&&!strcmp(op,"all")){json_object *d=json_object_new_object(),*a=json_object_new_array();int ok=1;for(int i=0;i<5;i++){json_object *v=invoke(i);ok&=json_object_get_boolean(get(v,"pass"));json_object_array_add(a,v);}put(d,"results",a);put(d,"pass",flag(ok));result=tool_result(d,!ok);}
   else err=error(-32602,"Unsupported fixture operation");
  }else err=error(-32602,"Unknown tool or invalid arguments");
 }else err=error(-32601,"Method not found");
 if(err)put(r,"error",err);else put(r,"result",result);return r;
}
int main(int argc,char **argv){if((argc!=2&&argc!=3)||chdir(argv[1])){fprintf(stderr,"RDSSG native directory unavailable\n");return 126;}if(argc==3){if(argv[2][0]!='/'||!getcwd(review_bin,sizeof review_bin)||strlen(review_bin)+sizeof("/agent_memory")>sizeof review_bin)return 126;strcat(review_bin,"/agent_memory");review_dir=argv[2];}char line[65536];while(fgets(line,sizeof(line),stdin)){size_t len=strlen(line);if(!len)continue;if(line[len-1]!='\n'&&!feof(stdin)){int c;while((c=getchar())!=EOF&&c!='\n'){}fputs("{\"jsonrpc\":\"2.0\",\"id\":null,\"error\":{\"code\":-32700,\"message\":\"Oversized message\"}}\n",stdout);fflush(stdout);continue;}json_tokener *t=json_tokener_new();json_tokener_set_flags(t,JSON_TOKENER_STRICT);json_object *m=json_tokener_parse_ex(t,line,(int)len);json_object *r=NULL;if(json_tokener_get_error(t)==json_tokener_success)r=dispatch(m);else r=json_tokener_parse("{\"jsonrpc\":\"2.0\",\"id\":null,\"error\":{\"code\":-32700,\"message\":\"Parse error\"}}");if(r){puts(json_object_to_json_string_ext(r,JSON_C_TO_STRING_PLAIN));fflush(stdout);json_object_put(r);}if(m)json_object_put(m);json_tokener_free(t);}return 0;}
