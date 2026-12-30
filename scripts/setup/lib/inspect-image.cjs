const sharp = require('sharp');
(async () => {
  const [file,w,h] = process.argv.slice(2);
  const im=sharp(file); const m=await im.metadata(); const s=await im.stats();
  const variation=Math.max(...s.channels.slice(0,3).map(c=>c.stdev));
  if(m.width!==Number(w)||m.height!==Number(h)||variation<5) throw Error('Image dimensions or variation failed');
  console.log(JSON.stringify({file,width:m.width,height:m.height,format:m.format,variation,channels:s.channels}));
})().catch(e=>{console.error(e.message);process.exit(1)});
