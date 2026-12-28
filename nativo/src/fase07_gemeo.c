/* nativo/src/fase07_gemeo.c: FASE 7 (docs/roteiros/fase07.md, passo 3)
 * O gêmeo digital: a cópia do estado de um sensor, mantida do lado do servidor.
 *
 * Como ler: a função recebe o ENDEREÇO do gêmeo. "g->campo" acessa o original, não uma cópia.
 *
 * TODO 7.3: bb_gemeo_iniciar. Dica: que valor cada campo tem antes da primeira leitura?
 * TODO 7.4: bb_gemeo_atualizar. Dica: receber uma leitura também prova que o sensor está online.
 * TODO 7.5: bb_gemeo_precisa_enviar. Dica: a mudança pode ser para mais ou para menos.
 * TODO 7.6: bb_gemeo_marcar_enviado. Dica: qual campo guarda o que o painel já sabe?
 * TODO 7.7: bb_gemeo_verificar_online. Dica: compare o tempo sem notícias com o limite.
 */
