/* nativo/src/fase06_estatistica.c: FASE 6 (docs/roteiros/fase06.md, passo 2)
 * Média, desvio padrão e a regra dos 3 sigmas, para achar uma leitura fora do padrão.
 *
 * Como ler: "const double *v" é o endereço do primeiro elemento. O vetor não sabe o próprio tamanho, por isso há o "n".
 *
 * TODO 6.2: bb_media. Dica: acumule numa variável double; trate n <= 0 antes de dividir.
 * TODO 6.3: bb_desvio_padrao. Dica: duas passadas; o divisor não é n. Por quê?
 * TODO 6.4: bb_fora_3sigma. Dica: reaproveite as duas anteriores e pense no caso de desvio zero.
 */
