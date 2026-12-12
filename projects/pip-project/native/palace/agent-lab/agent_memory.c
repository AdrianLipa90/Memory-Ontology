/* Local operational experiment: original PNStore media + finite PNCS TRACE/GUIDE.
 * Not a canonical PNCAP admission, live AUX, or general command executor. */
#define _GNU_SOURCE
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <fcntl.h>
#include <unistd.h>
#include <sys/file.h>
#include <sys/stat.h>
#include <openssl/sha.h>
#include <errno.h>
extern int pnstore_format(void*,uint64_t),pnstore_verify_super(void*,uint64_t),pnstore_validate_extent(void*,uint32_t);
extern uint64_t pnstore_recover(void*),pnstore_publish_head(void*,uint64_t,uint32_t);
extern void prepare(void*,const void*,const void*,const void*,uint64_t,uint64_t*);
static unsigned char media[65536];
static const char *ops[]={"field","palace","path","orbit","store"};
static const char *routes[]={"a-pnterm","b-direct"};
/* Local immutable receipt: no semantic phase encoding, no actual checkpoint ID. */
struct event {uint64_t id,op,route,result; unsigned char receipt[32];};
_Static_assert(sizeof(struct event)==64,"ABI");
static void fail(void){fputs("BLOCKED: local evidence or media invalid\n",stderr);exit(23);}
static uint64_t load64(const void*p){uint64_t n;memcpy(&n,p,8);return n;}
static uint32_t load32(const void*p){uint32_t n;memcpy(&n,p,4);return n;}
static int zero(const void*p,size_t n){const unsigned char*q=p;while(n--)if(*q++)return 0;return 1;}
static uint64_t num(const char*s){char*e;errno=0;unsigned long long n=strtoull(s,&e,10);if(errno||!*s||*e||*s=='-')fail();return n;}
static int signed_clue(const char*s){char*e;errno=0;long n=strtol(s,&e,10);if(errno||!*s||*e||n< -100||n>100)fail();return (int)n;}
static uint64_t lookup(const char*s,const char**v,size_t n){for(size_t i=0;i<n;i++)if(!strcmp(s,v[i]))return i;fail();return 0;}
static void digest(const void*p,size_t n,unsigned char d[32]){if(!SHA256(p,n,d))fail();}
static void eventid(uint64_t id,unsigned char d[32]){memset(d,0,32);memcpy(d,"LOCAL-PNAML-EVENT",17);memcpy(d+24,&id,8);}
static void valid(const struct event*e){if(!e->id||e->op>=5||e->route>=2||e->result>255||zero(e->receipt,32))fail();}
static void syncwrite(int fd,size_t off,size_t n){if(pwrite(fd,media+off,n,off)!=(ssize_t)n||fsync(fd))fail();}
int main(int argc,char**argv){
 if(argc<2)fail();const char*cmd=argv[1];int init=!strcmp(cmd,"init"),append=!strcmp(cmd,"append"),guide=!strcmp(cmd,"guide"),review=!strcmp(cmd,"review"),foresight=!strcmp(cmd,"foresight");
 if((init&&argc!=2)||(append&&argc!=7)||(guide&&(argc!=3&&argc!=4))||(review&&argc!=5)||(foresight&&argc!=15&&argc!=19)||(!init&&!append&&!guide&&!review&&!foresight))fail();
 int fd=open("agent-observations.pns",O_NOFOLLOW|O_CLOEXEC|(init?(O_WRONLY|O_CREAT|O_EXCL):append?O_RDWR:O_RDONLY),0600);if(fd<0||flock(fd,LOCK_EX))fail();
 if(init){if(!pnstore_format(media,sizeof media))fail();syncwrite(fd,0,sizeof media);return 0;}
 struct stat st;if(fstat(fd,&st)||!S_ISREG(st.st_mode)||st.st_size!=sizeof media||pread(fd,media,sizeof media,0)!=sizeof media||!pnstore_verify_super(media,sizeof media))fail();
 uint64_t g=pnstore_recover(media);if(g>15||(!g&&!zero(media+512,1024)))fail();
 struct event events[15];
 for(uint64_t i=1;i<=g;i++){
  unsigned char*p=media+4096*i,d[32],id[32];if(!pnstore_validate_extent(media,4096*i)||load64(p+8)!=i||load64(p+16)!=i-1||load32(p+88)!=sizeof(struct event))fail();
  memcpy(&events[i-1],p+96,sizeof(struct event));valid(&events[i-1]);digest(&events[i-1],sizeof(struct event),d);eventid(events[i-1].id,id);if(memcmp(p+24,id,32)||memcmp(p+56,d,32))fail();
  for(uint64_t j=0;j<i-1;j++)if(events[j].id==events[i-1].id)fail();
 }
 /* WISDOM v0.1: a clue may justify a read-only proposal, not a receipt.
  * The caller classifies probe safety; this is not production authorization. */
 if(review){
  uint64_t op=lookup(argv[2],ops,5);
  const char *clues[]={"none","changed","stale","conflict"};
  const char *risks[]={"safe","unsafe"};
  uint64_t clue=lookup(argv[3],clues,4),risk=lookup(argv[4],risks,2);
  int score[2]={0,0},failed[2]={0,0};
  for(uint64_t i=0;i<g;i++)if(events[i].op==op){
   unsigned r=events[i].route;score[r]+=events[i].result==0?1:-1;
   if(events[i].result!=0)failed[r]=1;
  }
  unsigned preferred=score[1]>score[0],alternate=1-preferred;
  const char *decision="KEEP_GUIDE",*candidate="none";
  if(clue&&failed[alternate]){
   candidate=routes[alternate];decision=risk?"HOLD_PROBE":"PROPOSE_PROBE";
  }
  printf("WISDOM=%s GUIDE=%s CANDIDATE=%s OP=%s CLUE=%s RISK=%s SCORE=%d,%d GENERATION=%lu WRITE=NONE\n",decision,routes[preferred],candidate,ops[op],clues[clue],risks[risk],score[0],score[1],(unsigned long)g);
  return 0;
 }
 /* FORESIGHT: bounded robust projection of caller-supplied future vectors.
  * All quantities are integer utility units (0..100); never observations.
  * Candidate = progress lower/upper, cost upper, risk upper, reversibility.
  * Unknown inputs disqualify a candidate, not the other independent route. */
 if(foresight){
  uint64_t op=lookup(argv[2],ops,5),budget=num(argv[3]),riskcap=num(argv[4]);
  if(budget>100||riskcap>100)fail();
  int score[2]={0,0},eligible[2]={0,0},known[2]={0,0},lower[2]={0,0},upper[2]={0,0};
  const char *why[2]={"UNKNOWN","UNKNOWN"};
  for(uint64_t i=0;i<g;i++)if(events[i].op==op)score[events[i].route]+=events[i].result==0?1:-1;
  /* Each route: low high cost risk reversible (0/1). '-' denotes unknown. */
  for(int r=0;r<2;r++){
   int k=5+r*5,unknown=0;uint64_t v[5]={0};
   for(int j=0;j<5;j++){if(!strcmp(argv[k+j],"-")){unknown=1;continue;}v[j]=num(argv[k+j]);if(v[j]>(j==4?1:100))fail();}
   if(unknown)continue;
   if(v[0]>v[1])fail();
   known[r]=1;lower[r]=(int)v[0]-(int)v[2];upper[r]=(int)v[1];
   if(v[2]>budget){why[r]="OVER_BUDGET";continue;}
   if(v[3]>riskcap){why[r]="OVER_RISK";continue;}
   if(!v[4]){why[r]="IRREVERSIBLE";continue;}
   if(lower[r]<=0){why[r]="NO_ROBUST_GAIN";continue;}
   eligible[r]=1;why[r]="ELIGIBLE";
  }
  /* Optional scoped clue: signed potential, not a fact or risk reduction.
   * Bounded utility shift (+/-20); uncalibrated caller strength, not probability.
   * The negative potential gradient ranks evidence probes only. */
  int shift[2]={0,0},matched=0,probe=-1;
  if(argc==19){
   uint64_t clue_op=lookup(argv[15],ops,5),strength=num(argv[18]);
   int a=signed_clue(argv[16]),b=signed_clue(argv[17]);
   if(strength>100)fail();
   if(clue_op==op){matched=1;shift[0]=a*(int)strength/500;shift[1]=b*(int)strength/500;}
  }
  int preferred=score[1]>score[0],selected=-1;
  if(eligible[0]&&eligible[1]){
   if(lower[0]>upper[1])selected=0;
   else if(lower[1]>upper[0])selected=1;
   else if(lower[0]==upper[0]&&lower[1]==upper[1]&&lower[0]==lower[1])selected=preferred;
  }else if(eligible[0])selected=0;else if(eligible[1])selected=1;
  const char *decision=selected>=0?"PROPOSE_ROUTE":eligible[0]&&eligible[1]?"PROPOSE_EVIDENCE_CHECK":"HOLD";
  /* Only ambiguous eligible routes may get a clue-directed probe. The
   * base utility intervals and eligibility are never changed by a clue. */
  if(selected<0&&eligible[0]&&eligible[1]&&shift[0]!=shift[1])
   probe=shift[1]>shift[0];
  char interval[2][32];for(int r=0;r<2;r++){if(known[r])snprintf(interval[r],sizeof interval[r],"%d:%d",lower[r],upper[r]);else strcpy(interval[r],"UNKNOWN");}
  printf("FORESIGHT=%s ROUTE=%s GUIDE=%s OP=%s A=%s B=%s NET=%s,%s GENERATION=%lu STATUS=HYPOTHESIS WRITE=NONE",decision,selected>=0?routes[selected]:"none",routes[preferred],ops[op],why[0],why[1],interval[0],interval[1],(unsigned long)g);
  if(argc==19)printf(" CLUE_MATCH=%d POTENTIAL=%d,%d PROBE=%s",matched,-shift[0],-shift[1],probe>=0?routes[probe]:"none");
  putchar('\n');return 0;
 }
 if(guide){uint64_t op=lookup(argv[2],ops,5);int ignore=argc==4&&!strcmp(argv[3],"archive-only");if(argc==4&&!ignore)fail();double w[2]={0,0};unsigned n=0;
  int score[2]={0,0};
  for(uint64_t i=0;i<g;i++)if(events[i].op==op){n++;if(!ignore)score[events[i].route]+=events[i].result==0?1:-1;}
  w[0]=score[0]*.1;w[1]=score[1]*.1;
  printf("ROUTE=%s OP=%s WEIGHTS=%.17g,%.17g MATCHED=%u GENERATION=%lu MODE=%s\n",routes[score[1]>score[0]],ops[op],w[0],w[1],n,(unsigned long)g,ignore?"archive-only":"guide");return 0;
 }
 struct event e={.id=num(argv[2]),.op=lookup(argv[3],ops,5),.route=lookup(argv[4],routes,2),.result=num(argv[5])};
 if(strlen(argv[6])!=64)fail();for(int i=0;i<32;i++){char a=argv[6][2*i],b=argv[6][2*i+1];if(!((a>='0'&&a<='9')||(a>='a'&&a<='f'))||!((b>='0'&&b<='9')||(b>='a'&&b<='f')))fail();e.receipt[i]=(unsigned char)((a<='9'?a-'0':a-'a'+10)*16+(b<='9'?b-'0':b-'a'+10));}valid(&e);
 for(uint64_t i=0;i<g;i++)if(events[i].id==e.id){if(memcmp(&e,&events[i],sizeof e))fail();puts("ALREADY_COMMITTED");return 0;}
 if(g==15||!zero(media+4096*(g+1),4096))fail();unsigned char id[32],d[32];eventid(e.id,id);digest(&e,sizeof e,d);uint64_t res[3];prepare(media,id,d,&e,sizeof e,res);
 if(res[0]!=g+1||res[1]!=4096*(g+1)||res[2]!=1)fail();syncwrite(fd,res[1],4096);if(pnstore_publish_head(media,res[0],res[1])!=res[0])fail();syncwrite(fd,(res[0]&1)?512:1024,512);printf("COMMITTED generation=%lu event=%lu\n",(unsigned long)res[0],(unsigned long)e.id);return 0;
}
