// Run from the Grid project root with Fengari installed or GRID_FENGARI set.
const fs = require('fs');
const {lua, lauxlib, lualib, to_luastring} = require(process.env.GRID_FENGARI || 'fengari');
function runtime() {
  const L = lauxlib.luaL_newstate();
  lualib.luaL_openlibs(L);
  function code(source, results = 0) {
    if (lauxlib.luaL_loadstring(L, to_luastring(source)) !== lua.LUA_OK ||
        lua.lua_pcall(L, 0, results, 0) !== lua.LUA_OK) {
      throw Error(lua.lua_tojsstring(L, -1));
    }
  }
  return {
    code,
    file(path, global) {
      code(fs.readFileSync(path, 'utf8'), global ? 1 : 0);
      if (global) lua.lua_setglobal(L, to_luastring(global));
    },
    value(name, text) {
      lua.lua_pushstring(L, to_luastring(text));
      lua.lua_setglobal(L, to_luastring(name));
    }
  };
}
const profiles = runtime();
for (const [name, path] of [
  ['PICKUP_SOURCE', 'src/shared/pickup.lua'], ['PO_SOURCE', 'src/po16/po16.lua'],
  ['P1_SOURCE', 'src/pfb4-1/pfb4-1.lua'], ['P2_SOURCE', 'src/pfb4-2/pfb4-2.lua']
]) profiles.value(name, fs.readFileSync(path, 'utf8'));
profiles.file('tests/pickup.lua');
const vsn = runtime();
vsn.code('gpc=function() return 0 end');
for (const name of ['screen_header', 'keyboard_view']) {
  vsn.code(`package.preload["/00/${name}"]=function() return dofile("src/vsn1/${name}.lua") end`);
}
vsn.file('src/vsn1/plaits_monitor.lua', 'MONITOR_TEST');
vsn.code('gpc=function() return 0 end; package.preload["/00/plaits_monitor"]=function() return MONITOR_TEST end');
for (const name of ['vsn_saver', 'disting_monitor', 'orbit']) {
  vsn.code(`package.preload["/00/${name}"]=function() return dofile("src/vsn1/${name}.lua") end`);
}
vsn.file('src/vsn1/vsn1.lua', 'VSN1');
for (const name of ['vsn1_keyboard', 'disting_monitor', 'vsn1_saver', 'orbit', 'po16_monitor']) vsn.file(`tests/${name}.lua`);
