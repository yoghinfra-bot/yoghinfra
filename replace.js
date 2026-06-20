const fs = require('fs');
const path = require('path');

const replacements = [
  { regex: /YOGH INFRA \& Alloys/gi, replace: 'YOGH INFRA' },
  { regex: /YOGH INFRA and Alloys/gi, replace: 'YOGH INFRA' },
  { regex: /ANGEL METAL \&amp; ALLOYS/g, replace: 'YOGH INFRA' },
  { regex: /ANGEL METAL \& ALLOYS/g, replace: 'YOGH INFRA' },
  { regex: /YOGH INFRA/gi, replace: 'Yogh Infra' },
  { regex: /yogh-infra-alloys/g, replace: 'yogh-infra' },
  { regex: /angelalloys\.com/g, replace: 'yoghinfra.com' }, // just in case
  { regex: /info@angelalloys\.com/g, replace: 'yoghinfra@gmail.com' },
  { regex: /sales@angelmetalalloys\.com/g, replace: 'yoghinfra@gmail.com' },
  { regex: /admin@angelmetalalloys\.com/g, replace: 'yoghinfra@gmail.com' },
  { regex: /inquiries@angelmetalalloys\.com/g, replace: 'yoghinfra@gmail.com' },
  { regex: /\+91 9974334455/g, replace: '+91 9662679224' },
  { regex: /\+91-9974334455/g, replace: '+91-9662679224' },
  { regex: /9974334455/g, replace: '9662679224' },
  { regex: /Manufacturer \& exporter of premium Stainless Steel\/Carbon Steel pipe fittings, flanges \& forged components\./g, replace: 'Manufacturer of High-Quality Flanges, Pipe Fittings & Industrial Grade Metal Products' },
  { regex: /Proprietor: <span className="text-silver\/80">Mahendra Mehta<\/span>/g, replace: 'Proprietor: <span className="text-silver/80">YOGH INFRA</span>' }, // Remove old proprietor name if needed, but not specified. We can just leave it or replace with Yogh Infra. Wait, let's keep it safe.
];

const walkDir = (dir, callback) => {
  if (!fs.existsSync(dir)) return;
  fs.readdirSync(dir).forEach(f => {
    let dirPath = path.join(dir, f);
    if (fs.statSync(dirPath).isDirectory()) {
      if (!['node_modules', '.next', '.git'].includes(f)) {
        walkDir(dirPath, callback);
      }
    } else {
      callback(dirPath);
    }
  });
};

const processFile = (filePath) => {
  // Only process text files
  const ext = path.extname(filePath);
  if (!['.js', '.ts', '.tsx', '.css', '.md', '.json', '.sql', '.mjs', '.html'].includes(ext) && ext !== '') return;
  if (filePath.endsWith('package-lock.json')) return;
  if (filePath.endsWith('replace.js')) return;
  
  let content = fs.readFileSync(filePath, 'utf8');
  let newContent = content;
  
  for (const { regex, replace } of replacements) {
    newContent = newContent.replace(regex, replace);
  }
  
  if (newContent !== content) {
    fs.writeFileSync(filePath, newContent, 'utf8');
    console.log(`Updated ${filePath}`);
  }
};

walkDir('.', processFile);
console.log('Replacement complete.');
