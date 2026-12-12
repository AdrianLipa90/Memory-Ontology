import fs from 'node:fs';
import crypto from 'node:crypto';
import readline from 'node:readline';
import {boot,recall} from './library-sequence.mjs';
const sha=b=>crypto.createHash('sha256').update(b).digest('hex');
const cfg=JSON.parse(fs.readFileSync(process.argv[2],'utf8'));
const refs=new Map(Object.entries(cfg.files));
const reads=[];
async function readLibrary(id){if(!refs.has(id))throw Error('HOST_MATERIALIZATION_REQUIRED');const b=fs.readFileSync(refs.get(id));reads.push({file_id:id,sha256:sha(b),bytes:b.length});return b;}
let session,graph;const key=r=>JSON.stringify([r.shard,r.event_id]);
const refSchema={type:'object',properties:{shard:{type:'string'},event_id:{type:'string'}},required:['shard','event_id'],additionalProperties:false};
const defs=[{name:'pnaml_library_boot',description:'Verify the host-materialized Library index and occurrence projection. No local fallback.',inputSchema:{type:'object',properties:{},additionalProperties:false}},{name:'pnaml_library_relation',description:'Follow explicit directed source relations; not native RDSSG geometry.',inputSchema:refSchema},{name:'pnaml_library_recall',description:'Read the selected Library shard supplied by the host, verify its digest, return one occurrence.',inputSchema:refSchema},{name:"pnaml_library_review",description:"Read a real Library occurrence and propose evidence review without changing memory or GUIDE weights.",inputSchema:refSchema}];
function requireRef(a){if(!a||Object.keys(a).length!==2||typeof a.shard!=='string'||typeof a.event_id!=='string')throw Error('INVALID_OCCURRENCE_REF');if(!graph.occurrences.some(r=>key(r)===key(a)))throw Error('UNKNOWN_OCCURRENCE');}
async function call(name,a){if(name==='pnaml_library_boot'){session=undefined;graph=undefined;reads.length=0;const s=await boot({readLibrary,indexRef:cfg.index});const b=await readLibrary(cfg.projection.file_id);if(sha(b)!==cfg.projection.sha256)throw Error('PROJECTION_INTEGRITY');const g=JSON.parse(b);if(g.schema!=='PNAML_LIBRARY_OCCURRENCE_PROJECTION_V01'||g.source_index_sha256!==cfg.index.sha256||g.authority!=='LIBRARY_SOURCE_SHARDS')throw Error('PROJECTION_BINDING');const k=new Set(g.occurrences.map(key));if(k.size!==g.occurrences.length||g.edges.some(e=>!k.has(key(e.source_ref))||!k.has(key(e.target_ref))))throw Error('PROJECTION_RELATIONS');session=s;graph=g;return {status:'BOOT_OK',shards:s.index.shards.length,occurrences:g.occurrences.length,relations:g.edges.length,geometry:'NOT_BOUND_NATIVE_RDSSG',reads:[...reads]};}
 if(!session)throw Error('BOOT_REQUIRED');requireRef(a);
 if(name==='pnaml_library_relation')return {status:'EXPLICIT_RELATION_ONLY',edges:graph.edges.filter(e=>key(e.source_ref)===key(a)),geometry:'NOT_BOUND_NATIVE_RDSSG'};
 if(name==='pnaml_library_review'){
  const d=await recall(session,a.shard);const event=d.events.find(e=>(e.event_id??e.id)===a.event_id);if(!event)throw Error('OCCURRENCE_NOT_FOUND');
  const status=event.epistemic_status??'UNKNOWN';
  const correction=status==='EXECUTION_CLAIM_CORRECTION';
  const unverified=['UNKNOWN','ASSISTANT_REPORTED_ACTION','HISTORICAL_ASSISTANT_ASSERTION','HISTORICALLY_REPORTED_RESULT','ASSISTANT_REPORTED_ESTIMATE'].includes(status);
  const hypothesis=['USER_HYPOTHESIS','USER_PROPOSAL','PROPOSED_MODEL','USER_PROPOSAL_AND_MODEL','ASSISTANT_PROPOSAL','HISTORICAL_USER_PROPOSAL'].includes(status);
  return {status:'REVIEW_OK',source_ref:a,source_epistemic_status:status,archive_integrity:d.archive_integrity,decision:correction?'REQUIRE_EXECUTION_RECEIPT':unverified?'PROPOSE_EVIDENCE_CHECK':hypothesis?'HYPOTHESIS_REMAINS_UNVERIFIED':'PRESERVE_SOURCE_STATUS',source_event:event,write:'NONE',guide_weights:'NOT_BOUND',native_review:'NOT_INVOKED_SEMANTIC_ADAPTER',reads:[...reads]};
 }
 if(name==='pnaml_library_recall'){const d=await recall(session,a.shard);const event=d.events.find(e=>(e.event_id??e.id)===a.event_id);if(!event)throw Error('OCCURRENCE_NOT_FOUND');return {status:'RECALL_OK',event,archive_integrity:d.archive_integrity,reads:[...reads],geometry:'NOT_BOUND_NATIVE_RDSSG'};}
 throw Error('UNKNOWN_TOOL');}
const rl=readline.createInterface({input:process.stdin,crlfDelay:Infinity});
for await(const line of rl){let m;try{m=JSON.parse(line);if(!('id'in m))continue;let result;if(m.method==='initialize')result={protocolVersion:'2024-11-05',capabilities:{tools:{listChanged:false}},serverInfo:{name:'pnaml-library-host-port',version:'0.1.1-review-candidate'}};else if(m.method==='tools/list')result={tools:defs};else if(m.method==='tools/call'){try{const data=await call(m.params?.name,m.params?.arguments??{});result={content:[{type:'text',text:JSON.stringify(data)}],structuredContent:data,isError:false};}catch(e){result={content:[{type:'text',text:e.message}],isError:true};}}else throw Error('UNKNOWN_METHOD');console.log(JSON.stringify({jsonrpc:'2.0',id:m.id,result}));}catch(e){console.log(JSON.stringify({jsonrpc:'2.0',id:m?.id??null,error:{code:-32600,message:e.message}}));}}
