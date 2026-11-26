# Trabalho Final — Shader de Dissolução com Borda Emissiva e Fresnel

**Aluno:** Lais Domingos
**Versão do Unity:** 6.3 LTS
**Pipeline de renderização:** Universal Render Pipeline (URP)
**Cena principal:** Assets/Scenes/SampleScene.unity
**Shader:** Assets/Shaders/DissolucaoHolograficaURP.shader (nome no Inspector: `Aluno/DissolucaoHolograficaURP`)
**Material:** MatDissolucao

## Como abrir e testar
1. Abra o projeto no Unity 6.3 LTS e carregue `Assets/Scenes/SampleScene.unity`.
2. Aperte **Play** e observe a aba **Game**. A esfera se dissolve e reaparece continuamente.
3. Selecione o material no Project e altere os parâmetros no Inspector.
   Para controlar a dissolução manualmente, desmarque *Animar dissolução automaticamente* e mexa em *Limite de dissolução*.
4. (Opcional) O brilho da borda fica mais forte com HDR ativado no URP Asset e um Volume com Bloom, já configurados na cena.

## Descrição do efeito
Um objeto sólido se desfaz usando uma textura de ruído como máscara. Onde o valor do ruído fica abaixo de um limite, o pixel é descartado (`clip`). Perto desse limite aparece uma borda emissiva brilhante que acompanha o contorno da dissolução. Um brilho de borda (Fresnel) destaca a silhueta do objeto, dando um aspecto holográfico. O ruído desliza com o tempo e o limite oscila automaticamente, fazendo o objeto sumir e reaparecer em ciclo.

## Estrutura do shader
- **Includes e SRP Batcher:** usa `Core.hlsl` da URP; as propriedades ficam dentro de `CBUFFER_START(UnityPerMaterial)`.
- **Properties:** textura base e cor; textura de ruído, escala e velocidade do ruído; limite de dissolução, animação automática e sua velocidade; largura, cor e intensidade da borda; cor, expoente e intensidade do Fresnel.
- **Vertex shader:** converte a posição para clip space e repassa UV, normal e posição no mundo, que são interpolados para o fragment shader.
- **Fragment shader:** desloca a UV do ruído com `_Time.y`, compara o ruído com o limite, descarta pixels com `clip`, calcula a borda emissiva e o Fresnel e soma tudo à cor da textura base.

## Recursos adicionais implementados (mínimo exigido: dois)
1. Recorte de pixels com `clip`, usando o ruído como máscara.
2. Aparência emissiva (borda com cor HDR).
3. Efeito dependente do ângulo de visão (Fresnel).
4. Movimento de UV (o ruído desliza com o tempo) e segunda textura usada como máscara.

## Parâmetros principais do material
| Parâmetro | O que faz |
|---|---|
| Limite de dissolução | Quanto do objeto já foi dissolvido (0 = inteiro, 1 = sumiu) |
| Animar dissolução automaticamente | Faz o limite oscilar com uma senoide do tempo |
| Largura / Cor / Intensidade da borda | Aparência da borda brilhante |
| Escala / Velocidade do ruído | Tamanho e movimento das manchas da dissolução |
| Cor / Expoente / Intensidade do Fresnel | Brilho na silhueta do objeto |

## Créditos e referências
- Textura base: https://www.magnific.com/premium-photo/pink-smoke-frame-border-effect-background_430465281.htm#fromView=keyword&page=5&position=11&uuid=250abd4c-8ee3-490c-963e-1671393ae2e0&track=ais_hybrid&query=Pink+flames+png
- Textura de ruído (`RuidoDissolucao.png`): gerada proceduralmente (ruído de valor em várias oitavas) para este trabalho.
- Documentação do Unity: ShaderLab, Built-in shader variables, URP: writing shaders.
- Referência de sintaxe HLSL: Microsoft HLSL reference.
- O código foi desenvolvido com auxílio de uma ferramenta de IA (Claude, da Anthropic), e depois testado e estudado por mim.
