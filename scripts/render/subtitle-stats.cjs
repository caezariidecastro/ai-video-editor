// Analyze rendered subtitle-boundary images; this does not listen to or verify speech.
const fs=require('node:fs');
const path=require('node:path');
const sharp=require('sharp');
(async()=>{
 const dir=process.argv[2],plan=JSON.parse(fs.readFileSync(path.join(dir,'plan.json'),'utf8'));
 const results=[];
 for(let index=0;index<plan.frames.length;index++){
  const file=path.join(dir,`boundary-${String(index+1).padStart(3,'0')}.png`);
  const {data,info}=await sharp(file).extract({left:110,top:437,width:740,height:58}).removeAlpha().raw().toBuffer({resolveWithObject:true});
  let dark=0;
  for(let p=0;p<data.length;p+=info.channels)if(data[p]<90&&data[p+1]<90&&data[p+2]<90)dark++;
  const darkRatio=dark/(info.width*info.height);
  results.push({frame:plan.frames[index],time:plan.frames[index]/24,file,darkRatio,captionDetected:darkRatio>0.04});
 }
 const cues=plan.cues.map(cue=>({...cue,samples:cue.samples.map(sample=>({...sample,...results.find(r=>r.frame===sample.frame)}))}));
 const findings=[];
 for(const cue of cues)for(const sample of cue.samples){
  if(sample.expected!==sample.captionDetected)findings.push({cue:cue.id,kind:sample.kind,frame:sample.frame,expected:sample.expected,detected:sample.captionDetected,darkRatio:sample.darkRatio});
 }
 const report={method:'Rendered lower-caption-area dark-pixel presence at discrete 24 FPS cue boundaries; not OCR, speech alignment or semantic proof',threshold:0.04,cues,findings};
 fs.writeFileSync(path.join(dir,'results.json'),JSON.stringify(report,null,2));
 console.log(JSON.stringify({cueCount:cues.length,frames:results.length,findings:findings.length,report:path.join(dir,'results.json')}));
})().catch(error=>{console.error(error.message);process.exit(1)});
