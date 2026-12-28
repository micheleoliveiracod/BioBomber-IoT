/* nativo/src/fase10_broker.cpp: FASE 10 (docs/roteiros/fase10.md, passo 2)
 * Curingas de tópico MQTT e alarme com histerese, em C++, com uma ponte em C para o Lua.
 *
 * Como ler: o C++ fica num namespace anônimo; o Lua só enxerga as 4 funções do bloco extern "C".
 *
 * TODO 10.2: dividir. Dica: procure a próxima "/" a partir da última; não perca o último pedaço.
 * TODO 10.3: topico_casa. Dica: compare nível por nível e decida o que "+" e "#" mudam. Teste o fim das duas listas.
 * TODO 10.4: class AlarmeHisterese. Dica: entre os dois limites, o estado não muda.
 * TODO 10.5: a ponte extern "C". Dica: ela só traduz tipos e protege contra NULL. Todo new precisa de um delete.
 */
