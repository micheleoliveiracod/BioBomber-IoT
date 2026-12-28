/* nativo/src/fase05_sensor.c: FASE 5 (docs/roteiros/fase05.md, passo 2)
 * Converte a leitura do ADC em valor, o valor em leitura, e calcula o crescimento da colônia.
 *
 * TODO 5.7: a constante do maior valor do ADC. Dica: quantos valores cabem em 12 bits?
 * TODO 5.8: bb_adc_valido. Dica: uma única expressão lógica já resulta em 0 ou 1.
 * TODO 5.9: bb_adc_para_valor. Dica: valide primeiro; cuidado com a divisão entre inteiros.
 * TODO 5.10: bb_valor_para_adc. Dica: limite o valor à faixa antes de converter; arredonde, não trunque.
 * TODO 5.11: bb_colonia_tamanho. Dica: a cada tempo de duplicação, o total dobra. Que função de <math.h> faz isso?
 */
