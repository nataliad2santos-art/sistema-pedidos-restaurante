programa
{
	// ==================================================================
	// SISTEMA DE PEDIDOS DE RESTAURANTE - VERSAO 5.1
	// Grupo: Natalia Ferreira, Sara Macedo e Victor Mouta
	// Algoritmos e Programacao - UNIFACS
	//
	// Correcao da Versao 5.1: digitar letras onde o programa espera um
	// numero encerrava o programa com erro. Agora todas as leituras de
	// numero usam a funcao lerInteiro(), que avisa e pergunta de novo.
	//
	// Novidades da Versao 5 (em relacao a Versao 4):
	// - forma de pagamento, observacoes e tempo estimado (Etapa 1)
	// - 4 fases do pedido: Recebido, Em preparo, Pronto, Entregue (Etapa 2)
	// - nome do cliente tambem na mesa
	// - numero de pedido sequencial e busca pelo numero
	// - relatorio de vendas do dia (salao + delivery) com ranking de pratos
	// - perguntas S/N e pagamento repetem ate a resposta ser valida
	// - tamanhos dos vetores usam as constantes
	// - funcoes de itens reaproveitadas pela mesa e pelo delivery
	// - menu com escolha-caso
	// ==================================================================

	inclua biblioteca Tipos --> tp

	// ---------- Constantes: regras do restaurante ----------
	const inteiro NUM_MESAS = 4
	const inteiro NUM_PRATOS = 5
	const inteiro MAX_DELIVERY = 10
	const inteiro NUM_FASES = 4
	const inteiro NUM_PAGAMENTOS = 3
	const inteiro ENTREGUE = 3              // indice da ultima fase do pedido
	const real TAXA_SERVICO = 0.10
	const real TAXA_ENTREGA = 8.0
	const real TAXA_FORA_AREA = 5.0
	const real MINIMO_FRETE_GRATIS = 80.0
	const inteiro TEMPO_ENTREGA = 20        // minutos de deslocamento
	const inteiro TEMPO_FORA_AREA = 10      // minutos extras fora da area

	// ---------- Cardapio: vetores paralelos (mesma posicao = mesmo prato) ----------
	cadeia pratos[NUM_PRATOS] = {"Prato feito", "Lasanha", "Hamburguer", "Salada", "Refrigerante"}
	real precos[NUM_PRATOS] = {25.0, 38.5, 32.0, 22.0, 7.0}
	inteiro tempos[NUM_PRATOS] = {15, 30, 20, 10, 2}     // minutos de preparo

	// ---------- Tabelas fixas (modelagem da Etapa 2) ----------
	cadeia fases[NUM_FASES] = {"Recebido", "Em preparo", "Pronto", "Entregue"}
	cadeia formasPagamento[NUM_PAGAMENTOS] = {"Dinheiro", "Cartao", "PIX"}

	// ---------- Salao: uma linha por mesa ----------
	inteiro pedidosMesa[NUM_MESAS][NUM_PRATOS]      // [mesa][prato] = quantidade
	cadeia clienteMesa[NUM_MESAS]                   // "" = mesa livre
	cadeia obsMesa[NUM_MESAS]

	// ---------- Delivery: uma posicao (vaga) por pedido ----------
	inteiro numeroDel[MAX_DELIVERY]                 // numero do pedido
	cadeia clienteDel[MAX_DELIVERY]
	cadeia enderecoDel[MAX_DELIVERY]
	cadeia obsDel[MAX_DELIVERY]
	inteiro pagamentoDel[MAX_DELIVERY]              // indice em formasPagamento
	inteiro tempoDel[MAX_DELIVERY]                  // tempo estimado em minutos
	real totalDel[MAX_DELIVERY]
	inteiro statusDel[MAX_DELIVERY]                 // indice em fases
	inteiro itensDel[MAX_DELIVERY][NUM_PRATOS]      // [vaga][prato] = quantidade
	inteiro qtdDelivery = 0                         // vagas ja usadas
	inteiro proximoNumero = 1                       // numero do proximo pedido

	// ---------- Vendas do dia ----------
	real vendasSalao = 0.0
	inteiro contasFechadas = 0
	real vendasDelivery = 0.0
	inteiro deliveriesEntregues = 0
	real vendasPorPagamento[NUM_PAGAMENTOS]
	inteiro vendidosPrato[NUM_PRATOS]

	funcao inicio()
	{
		inteiro opcao

		iniciarDia()

		// o menu repete ate o usuario digitar 0
		faca
		{
			mostrarMenu()
			opcao = lerInteiro()

			escolha (opcao)
			{
				caso 1:
					pedidoMesa()
					pare
				caso 2:
					mostrarCardapio()
					pare
				caso 3:
					fecharMesa()
					pare
				caso 4:
					novoDelivery()
					pare
				caso 5:
					listarDeliveries()
					pare
				caso 6:
					atualizarStatus()
					pare
				caso 7:
					relatorioDia()
					pare
				caso 0:
					escreva("\nSistema encerrado. Bom trabalho!\n")
					pare
				caso contrario:
					escreva("\nOpcao invalida!\n")
			}
		}
		enquanto (opcao != 0)
	}

	// Deixa mesas livres e zera as vendas do dia
	funcao iniciarDia()
	{
		inteiro m, p

		para (m = 0; m < NUM_MESAS; m++)
		{
			para (p = 0; p < NUM_PRATOS; p++)
			{
				pedidosMesa[m][p] = 0
			}
			clienteMesa[m] = ""
			obsMesa[m] = ""
		}
		para (p = 0; p < NUM_PRATOS; p++)
		{
			vendidosPrato[p] = 0
		}
		para (p = 0; p < NUM_PAGAMENTOS; p++)
		{
			vendasPorPagamento[p] = 0.0
		}
	}

	funcao mostrarMenu()
	{
		escreva("\n=========== RESTAURANTE ===========\n")
		escreva("1 - Pedido na mesa\n")
		escreva("2 - Ver cardapio\n")
		escreva("3 - Fechar conta da mesa\n")
		escreva("4 - Novo pedido DELIVERY\n")
		escreva("5 - Listar pedidos delivery\n")
		escreva("6 - Atualizar status do delivery\n")
		escreva("7 - Relatorio de vendas do dia\n")
		escreva("0 - Sair\n")
		escreva("Escolha: ")
	}

	funcao mostrarCardapio()
	{
		inteiro p

		escreva("\n------------ CARDAPIO ------------\n")
		para (p = 0; p < NUM_PRATOS; p++)
		{
			// o usuario ve 1..5, o indice guardado e 0..4
			escreva(p + 1, " - ", pratos[p], "   ", moeda(precos[p]), "   (preparo: ", tempos[p], " min)\n")
		}
	}

	// ================= FERRAMENTAS =================

	// verdadeiro se o valor estiver entre minimo e maximo
	funcao logico opcaoValida(inteiro valor, inteiro minimo, inteiro maximo)
	{
		retorne valor >= minimo e valor <= maximo
	}

	// V5.1: le um numero inteiro como texto. Se o usuario digitar letras
	// (ou so apertar Enter), avisa e pergunta de novo, em vez de encerrar
	// o programa com erro e perder os pedidos do dia.
	funcao inteiro lerInteiro()
	{
		cadeia texto

		faca
		{
			leia(texto)
			se (nao tp.cadeia_e_inteiro(texto, 10))
			{
				escreva("Digite apenas numeros: ")
			}
		}
		enquanto (nao tp.cadeia_e_inteiro(texto, 10))

		retorne tp.cadeia_para_inteiro(texto, 10)
	}

	// repete a pergunta ate a resposta ser S ou N
	funcao logico lerSimNao(cadeia pergunta)
	{
		caracter resp

		faca
		{
			escreva(pergunta, " (S/N): ")
			leia(resp)
			se (resp != 'S' e resp != 's' e resp != 'N' e resp != 'n')
			{
				escreva("Resposta invalida! Digite S ou N.\n")
			}
		}
		enquanto (resp != 'S' e resp != 's' e resp != 'N' e resp != 'n')

		retorne resp == 'S' ou resp == 's'
	}

	// repete a pergunta ate escolher 1, 2 ou 3; devolve o indice (0 a 2)
	funcao inteiro lerPagamento()
	{
		inteiro opcao

		faca
		{
			escreva("Forma de pagamento (1 - Dinheiro, 2 - Cartao, 3 - PIX): ")
			opcao = lerInteiro()
			se (nao opcaoValida(opcao, 1, NUM_PAGAMENTOS))
			{
				escreva("Forma de pagamento invalida! Tente de novo.\n")
			}
		}
		enquanto (nao opcaoValida(opcao, 1, NUM_PAGAMENTOS))

		retorne opcao - 1
	}

	// soma quantidade x preco de todos os itens
	funcao real calcularSubtotal(inteiro itens[])
	{
		inteiro p
		real soma = 0.0

		para (p = 0; p < NUM_PRATOS; p++)
		{
			soma = soma + itens[p] * precos[p]
		}
		retorne soma
	}

	// conta quantas unidades foram pedidas (inteiro: comparacao segura com zero)
	funcao inteiro contarItens(inteiro itens[])
	{
		inteiro p
		inteiro total = 0

		para (p = 0; p < NUM_PRATOS; p++)
		{
			total = total + itens[p]
		}
		retorne total
	}

	// a cozinha prepara os pratos ao mesmo tempo: vale o prato mais demorado
	funcao inteiro tempoPreparo(inteiro itens[])
	{
		inteiro p
		inteiro maior = 0

		para (p = 0; p < NUM_PRATOS; p++)
		{
			se (itens[p] > 0 e tempos[p] > maior)
			{
				maior = tempos[p]
			}
		}
		retorne maior
	}

	// frete gratis: (subtotal alto OU fidelidade) E dentro da area
	funcao real calcularTaxaEntrega(real subtotal, logico fidelidade, logico foraDaArea)
	{
		logico freteGratis
		real taxa = 0.0

		freteGratis = (subtotal >= MINIMO_FRETE_GRATIS ou fidelidade) e nao foraDaArea

		se (nao freteGratis)
		{
			taxa = TAXA_ENTREGA
		}
		se (foraDaArea)
		{
			taxa = taxa + TAXA_FORA_AREA
		}
		retorne taxa
	}

	// transforma 38.5 em "R$ 38,50"
	funcao cadeia moeda(real valor)
	{
		inteiro centavos = tp.real_para_inteiro(valor * 100.0 + 0.5)
		inteiro reais = centavos / 100
		inteiro resto = centavos % 100

		se (resto < 10)
		{
			retorne "R$ " + reais + ",0" + resto
		}
		retorne "R$ " + reais + "," + resto
	}

	// traduz o codigo da fase (0 a 3) para texto
	funcao cadeia nomeStatus(inteiro s)
	{
		retorne fases[s]
	}

	// soma os itens no ranking e o valor na forma de pagamento
	funcao registrarVenda(inteiro itens[], real valor, inteiro pagamento)
	{
		inteiro p

		para (p = 0; p < NUM_PRATOS; p++)
		{
			vendidosPrato[p] = vendidosPrato[p] + itens[p]
		}
		vendasPorPagamento[pagamento] = vendasPorPagamento[pagamento] + valor
	}

	// busca linear: devolve a vaga do pedido com esse numero, ou -1
	funcao inteiro buscarPedido(inteiro numero)
	{
		inteiro d

		para (d = 0; d < qtdDelivery; d++)
		{
			se (numeroDel[d] == numero)
			{
				retorne d
			}
		}
		retorne -1
	}

	// vaga nova; se nao houver, reaproveita a de um pedido entregue; senao -1
	funcao inteiro encontrarVaga()
	{
		inteiro d

		se (qtdDelivery < MAX_DELIVERY)
		{
			retorne qtdDelivery
		}
		para (d = 0; d < MAX_DELIVERY; d++)
		{
			se (statusDel[d] == ENTREGUE)
			{
				retorne d
			}
		}
		retorne -1
	}

	// ================= SALAO =================

	funcao pedidoMesa()
	{
		inteiro mesa, prato, qtd
		cadeia obs

		escreva("\nNumero da mesa (1 a ", NUM_MESAS, "): ")
		mesa = lerInteiro()

		se (nao opcaoValida(mesa, 1, NUM_MESAS))
		{
			escreva("Mesa invalida! Pedido nao registrado.\n")
		}
		senao
		{
			mostrarCardapio()
			escreva("Numero do prato: ")
			prato = lerInteiro()

			se (nao opcaoValida(prato, 1, NUM_PRATOS))
			{
				escreva("Prato invalido! Pedido nao registrado.\n")
			}
			senao
			{
				escreva("Quantidade: ")
				qtd = lerInteiro()

				se (qtd <= 0)
				{
					escreva("Quantidade invalida! Pedido nao registrado.\n")
				}
				senao
				{
					// mesa livre: pergunta o nome do cliente uma vez
					se (clienteMesa[mesa - 1] == "")
					{
						escreva("Nome do cliente: ")
						leia(clienteMesa[mesa - 1])
					}
					escreva("Observacao (ou - para nenhuma): ")
					leia(obs)

					pedidosMesa[mesa - 1][prato - 1] = pedidosMesa[mesa - 1][prato - 1] + qtd
					se (obs != "-")
					{
						// separa as observacoes com "; " a partir da segunda
						se (obsMesa[mesa - 1] != "")
						{
							obsMesa[mesa - 1] = obsMesa[mesa - 1] + "; "
						}
						obsMesa[mesa - 1] = obsMesa[mesa - 1] + pratos[prato - 1] + ": " + obs
					}
					escreva("Adicionado: ", qtd, "x ", pratos[prato - 1], " na mesa ", mesa, " (", clienteMesa[mesa - 1], ")\n")
					escreva("Tempo estimado de preparo: ", tempos[prato - 1], " min\n")
				}
			}
		}
	}

	funcao fecharMesa()
	{
		inteiro mesa, p, pagamento
		inteiro itens[NUM_PRATOS]
		real subtotal, servico, total

		escreva("\nNumero da mesa (1 a ", NUM_MESAS, "): ")
		mesa = lerInteiro()

		se (nao opcaoValida(mesa, 1, NUM_MESAS))
		{
			escreva("Mesa invalida!\n")
		}
		senao
		{
			// copia a linha da mesa para reaproveitar as funcoes de itens
			para (p = 0; p < NUM_PRATOS; p++)
			{
				itens[p] = pedidosMesa[mesa - 1][p]
			}

			se (contarItens(itens) == 0)
			{
				escreva("A mesa ", mesa, " nao tem pedidos.\n")
			}
			senao
			{
				subtotal = calcularSubtotal(itens)
				servico = subtotal * TAXA_SERVICO
				total = subtotal + servico
				pagamento = lerPagamento()

				escreva("\n-------- CONTA DA MESA ", mesa, " --------\n")
				escreva("Cliente: ", clienteMesa[mesa - 1], "\n")
				para (p = 0; p < NUM_PRATOS; p++)
				{
					se (itens[p] > 0)
					{
						escreva(itens[p], "x ", pratos[p], "   ", moeda(itens[p] * precos[p]), "\n")
					}
				}
				se (obsMesa[mesa - 1] != "")
				{
					escreva("Obs.: ", obsMesa[mesa - 1], "\n")
				}
				escreva("Subtotal:      ", moeda(subtotal), "\n")
				escreva("Servico (10%): ", moeda(servico), "\n")
				escreva("TOTAL:         ", moeda(total), "\n")
				escreva("Pagamento:     ", formasPagamento[pagamento], "\n")

				registrarVenda(itens, total, pagamento)
				vendasSalao = vendasSalao + total
				contasFechadas = contasFechadas + 1

				// libera a mesa para os proximos clientes
				para (p = 0; p < NUM_PRATOS; p++)
				{
					pedidosMesa[mesa - 1][p] = 0
				}
				clienteMesa[mesa - 1] = ""
				obsMesa[mesa - 1] = ""
			}
		}
	}

	// ================= DELIVERY =================

	funcao novoDelivery()
	{
		inteiro prato, qtd, p, vaga, pagamento, tempo
		inteiro itens[NUM_PRATOS]
		cadeia nome, endereco, obs
		logico fidelidade, foraDaArea
		real subtotal, taxa

		vaga = encontrarVaga()

		se (vaga == -1)
		{
			escreva("\nTodos os ", MAX_DELIVERY, " pedidos estao em andamento. Entregue algum antes de abrir outro.\n")
		}
		senao
		{
			// o pedido e montado em variaveis locais e so e gravado no final
			para (p = 0; p < NUM_PRATOS; p++)
			{
				itens[p] = 0
			}

			escreva("\nNome do cliente: ")
			leia(nome)
			escreva("Endereco: ")
			leia(endereco)

			// adiciona itens ate o usuario digitar 0
			faca
			{
				mostrarCardapio()
				escreva("Numero do prato (0 para finalizar): ")
				prato = lerInteiro()

				se (opcaoValida(prato, 1, NUM_PRATOS))
				{
					escreva("Quantidade: ")
					qtd = lerInteiro()
					se (qtd > 0)
					{
						itens[prato - 1] = itens[prato - 1] + qtd
					}
					senao
					{
						escreva("Quantidade invalida!\n")
					}
				}
				senao se (prato != 0)
				{
					escreva("Prato invalido!\n")
				}
			}
			enquanto (prato != 0)

			se (contarItens(itens) == 0)
			{
				escreva("Pedido vazio. Delivery cancelado.\n")
			}
			senao
			{
				escreva("Observacao (ou - para nenhuma): ")
				leia(obs)
				fidelidade = lerSimNao("Cliente fidelidade?")
				foraDaArea = lerSimNao("Endereco fora da area de entrega?")
				pagamento = lerPagamento()

				subtotal = calcularSubtotal(itens)
				taxa = calcularTaxaEntrega(subtotal, fidelidade, foraDaArea)
				tempo = tempoPreparo(itens) + TEMPO_ENTREGA
				se (foraDaArea)
				{
					tempo = tempo + TEMPO_FORA_AREA
				}

				// grava o pedido na vaga (substitui um entregue, se for o caso)
				numeroDel[vaga] = proximoNumero
				proximoNumero = proximoNumero + 1
				clienteDel[vaga] = nome
				enderecoDel[vaga] = endereco
				se (obs == "-")
				{
					obsDel[vaga] = ""
				}
				senao
				{
					obsDel[vaga] = obs
				}
				pagamentoDel[vaga] = pagamento
				tempoDel[vaga] = tempo
				para (p = 0; p < NUM_PRATOS; p++)
				{
					itensDel[vaga][p] = itens[p]
				}
				totalDel[vaga] = subtotal + taxa
				statusDel[vaga] = 0

				// so aumenta o contador quando usou uma vaga nova
				se (vaga == qtdDelivery)
				{
					qtdDelivery = qtdDelivery + 1
				}

				imprimirComprovante(vaga, subtotal, taxa)
			}
		}
	}

	// so mostra o comprovante; e chamada depois de todos os calculos
	funcao imprimirComprovante(inteiro d, real subtotal, real taxa)
	{
		inteiro p

		escreva("\n====== COMPROVANTE DELIVERY - PEDIDO #", numeroDel[d], " ======\n")
		escreva("Cliente:   ", clienteDel[d], "\n")
		escreva("Endereco:  ", enderecoDel[d], "\n")
		para (p = 0; p < NUM_PRATOS; p++)
		{
			se (itensDel[d][p] > 0)
			{
				escreva(itensDel[d][p], "x ", pratos[p], "   ", moeda(itensDel[d][p] * precos[p]), "\n")
			}
		}
		se (obsDel[d] != "")
		{
			escreva("Obs.:      ", obsDel[d], "\n")
		}
		escreva("Subtotal:  ", moeda(subtotal), "\n")
		se (taxa == 0.0)
		{
			escreva("Entrega:   GRATIS\n")
		}
		senao
		{
			escreva("Entrega:   ", moeda(taxa), "\n")
		}
		escreva("TOTAL:     ", moeda(totalDel[d]), "\n")
		escreva("Pagamento: ", formasPagamento[pagamentoDel[d]], "\n")
		escreva("Status:    ", nomeStatus(statusDel[d]), "\n")
		escreva("Tempo estimado: ", tempoDel[d], " min\n")
	}

	funcao listarDeliveries()
	{
		inteiro d
		real emAndamento = 0.0

		se (qtdDelivery == 0)
		{
			escreva("\nNenhum pedido delivery ainda.\n")
		}
		senao
		{
			escreva("\n-------- PEDIDOS DELIVERY --------\n")
			para (d = 0; d < qtdDelivery; d++)
			{
				escreva("#", numeroDel[d], " | ", clienteDel[d], " | ", moeda(totalDel[d]), " | ", formasPagamento[pagamentoDel[d]], " | ", nomeStatus(statusDel[d]), "\n")
				// os entregues ja estao somados em vendasDelivery
				se (statusDel[d] != ENTREGUE)
				{
					emAndamento = emAndamento + totalDel[d]
				}
			}
			escreva("Em andamento:     ", moeda(emAndamento), "\n")
			escreva("Entregues no dia: ", deliveriesEntregues, " pedido(s), ", moeda(vendasDelivery), "\n")
		}
	}

	funcao atualizarStatus()
	{
		inteiro num, d, p
		inteiro itens[NUM_PRATOS]

		listarDeliveries()
		se (qtdDelivery > 0)
		{
			escreva("Numero do pedido para avancar o status: ")
			num = lerInteiro()
			d = buscarPedido(num)

			se (d == -1)
			{
				escreva("Pedido nao encontrado!\n")
			}
			senao se (statusDel[d] < ENTREGUE)
			{
				// avanca uma fase por vez, sem pular nenhuma
				statusDel[d] = statusDel[d] + 1
				escreva("Pedido #", num, " agora esta: ", nomeStatus(statusDel[d]), "\n")

				// entregue: a venda entra no caixa e a vaga fica livre
				se (statusDel[d] == ENTREGUE)
				{
					para (p = 0; p < NUM_PRATOS; p++)
					{
						itens[p] = itensDel[d][p]
					}
					registrarVenda(itens, totalDel[d], pagamentoDel[d])
					vendasDelivery = vendasDelivery + totalDel[d]
					deliveriesEntregues = deliveriesEntregues + 1
					escreva("Venda registrada. Vaga liberada para um novo pedido.\n")
				}
			}
			senao
			{
				escreva("Esse pedido ja foi entregue.\n")
			}
		}
	}

	// ================= RELATORIO =================

	funcao relatorioDia()
	{
		inteiro p, i, j, aux, d
		inteiro ordem[NUM_PRATOS]
		real emAndamento = 0.0

		escreva("\n========= RELATORIO DE VENDAS DO DIA =========\n")

		se (contasFechadas + deliveriesEntregues == 0)
		{
			escreva("Nenhuma venda concluida ainda.\n")
		}
		senao
		{
			para (d = 0; d < qtdDelivery; d++)
			{
				se (statusDel[d] != ENTREGUE)
				{
					emAndamento = emAndamento + totalDel[d]
				}
			}

			escreva("Salao:    ", contasFechadas, " conta(s) fechada(s), ", moeda(vendasSalao), "\n")
			escreva("Delivery: ", deliveriesEntregues, " pedido(s) entregue(s), ", moeda(vendasDelivery), "\n")
			escreva("TOTAL VENDIDO: ", moeda(vendasSalao + vendasDelivery), "\n")
			escreva("Delivery em andamento (ainda nao somado): ", moeda(emAndamento), "\n")

			escreva("\nPor forma de pagamento:\n")
			para (p = 0; p < NUM_PAGAMENTOS; p++)
			{
				escreva("  ", formasPagamento[p], ": ", moeda(vendasPorPagamento[p]), "\n")
			}

			// ranking: ordena as posicoes dos pratos pela quantidade vendida (bubble sort)
			para (p = 0; p < NUM_PRATOS; p++)
			{
				ordem[p] = p
			}
			para (i = 0; i < NUM_PRATOS - 1; i++)
			{
				para (j = 0; j < NUM_PRATOS - 1 - i; j++)
				{
					se (vendidosPrato[ordem[j]] < vendidosPrato[ordem[j + 1]])
					{
						aux = ordem[j]
						ordem[j] = ordem[j + 1]
						ordem[j + 1] = aux
					}
				}
			}

			escreva("\nPratos mais vendidos:\n")
			para (i = 0; i < NUM_PRATOS; i++)
			{
				escreva("  ", i + 1, ". ", pratos[ordem[i]], ": ", vendidosPrato[ordem[i]], " unidade(s)\n")
			}
		}
	}
}
