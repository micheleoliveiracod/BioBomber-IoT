-- nativo/ponte.lua: o lado Lua da ponte com o C, feita com a FFI do LuaJIT.
--
-- Como ler: o ffi.cdef repete as declarações do header. O Lua confia nelas: um tipo errado não gera aviso, trava o jogo.
--
-- FASE 5 (docs/roteiros/fase05.md, passo 4)
-- TODO 5.15: carregar o módulo "ffi" e declarar os protótipos, sem o BB_API.
-- TODO 5.16: descobrir o caminho da biblioteca. Dica: ffi.os; e love pode não existir nos testes do CI.
-- TODO 5.17: carregar com pcall, para a falta da DLL virar mensagem, e não erro.
-- TODO 5.18: preencher os campos lib, ffi e erro, e a função disponivel().
--
-- FASES 6 a 10: acrescentar ao ffi.cdef os protótipos de cada fase (e a struct da fase 7).

local ponte = {}

return ponte
