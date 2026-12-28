/* nativo/src/fase09_pacote.c: FASE 9 (docs/roteiros/fase09.md, passo 2)
 * O cabeçalho do pacote MQTT PUBLISH, montado byte a byte.
 *
 * Como ler: faça a conta no papel com 321 antes de programar. O resultado está na tabela do roteiro.
 *
 * TODO 9.2: bb_mqtt_codificar_comprimento. Dica: 7 bits por volta; o bit 7 avisa que há mais um byte.
 * TODO 9.3: bb_mqtt_decodificar_comprimento. Dica: o caminho inverso; nunca leia além de n nem de 4 bytes.
 * TODO 9.4: bb_mqtt_cabecalho_publish. Dica: calcule o total e confira a capacidade antes de escrever.
 */
