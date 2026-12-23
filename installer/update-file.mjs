// Writes latest-mac.yml, which installed copies read to find the newest version.
import {createHash} from 'node:crypto';
import {readFileSync,readdirSync,statSync,writeFileSync} from 'node:fs';
const [folder,version]=process.argv.slice(2),zips=readdirSync(folder).filter(f=>f.endsWith('.zip')).sort().reverse();
if(zips.length!==2)throw new Error('Expected two zips, found '+zips.join(', '));
const files=zips.map(url=>({url,sha512:createHash('sha512').update(readFileSync(folder+'/'+url)).digest('base64'),size:statSync(folder+'/'+url).size}));
writeFileSync(folder+'/latest-mac.yml',[`version: ${version}`,'files:',...files.flatMap(f=>[`  - url: ${f.url}`,`    sha512: ${f.sha512}`,`    size: ${f.size}`]),`path: ${files[0].url}`,`sha512: ${files[0].sha512}`,`releaseDate: '${new Date().toISOString()}'`,''].join('\n'));
