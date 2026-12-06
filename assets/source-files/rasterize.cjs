// npm install @resvg/resvg-js@2.6.2 in a local tool directory; set RESVG_MODULE if needed.
const fs=require('fs'),path=require('path');
let resvg;
try { resvg=require(process.env.RESVG_MODULE || '@resvg/resvg-js'); }
catch(e) { resvg=require(path.join(process.env.TEMP,'be-art-tools/node_modules/@resvg/resvg-js')); }
const {Resvg}=resvg;
const jobs=JSON.parse(fs.readFileSync(process.argv[2],'utf8'));
for(const job of jobs){const svg=fs.readFileSync(job.source,'utf8');const renderer=new Resvg(svg,{font:{loadSystemFonts:false,fontFiles:['C:/Windows/Fonts/ariblk.ttf','C:/Windows/Fonts/arial.ttf'],defaultFontFamily:'Arial'},fitTo:{mode:'width',value:job.width}});fs.writeFileSync(job.output,renderer.render().asPng());}
console.log(`Rasterized ${jobs.length} vector exports`);
