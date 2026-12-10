// node globals.js original.lua patched.lua  -> prints globals present in patched but not in original
const fs=require('fs'); const lp=require('luaparse');
const pre=require('./pre.js');
function globs(f){ const ast=lp.parse(pre(fs.readFileSync(f,'utf8')),{luaVersion:'5.2',scope:true,comments:false});
  return new Set(ast.globals.map(g=>g.name)); }
const a=globs(process.argv[2]), b=globs(process.argv[3]);
const ROBLOX=new Set('bit32 buffer utf8 game workspace script plugin shared Instance Vector2 Vector3 CFrame Color3 ColorSequence ColorSequenceKeypoint NumberSequence NumberSequenceKeypoint NumberRange UDim UDim2 Rect Ray RaycastParams OverlapParams TweenInfo Enum task typeof tick time wait delay spawn os math string table coroutine debug pairs ipairs next select type tostring tonumber print warn error pcall xpcall assert require setmetatable getmetatable rawget rawset rawequal rawlen unpack _G DateTime Random BrickColor PhysicalProperties Font Region3 Axes Faces Path2DControlPoint SharedTable'.split(' '));
const added=[...b].filter(x=>!a.has(x) && !ROBLOX.has(x));
console.log(added.length? 'NEW GLOBALS: '+added.join(', ') : 'no new globals');
process.exit(added.length?1:0);
