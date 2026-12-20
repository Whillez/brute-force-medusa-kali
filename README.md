# Ataque Brute Force de Senhas com Medusa e Kali Linux

Projeto prático do bootcamp **AWS Cibersegurança** da DIO.

> **Aviso ético:** este laboratório foi feito apenas em ambiente controlado e de minha propriedade, com uma aplicação propositalmente vulnerável (DVWA) rodando localmente. Testar senhas em sistemas de terceiros sem autorização é crime. O objetivo aqui é defensivo: entender como o ataque funciona para saber como se proteger.

## Objetivo

Simular um ataque de força bruta contra um formulário de login vulnerável usando o **Medusa** no **Kali Linux**, observar o comportamento do ataque e listar as defesas que teriam bloqueado ou dificultado a ação.

## Ambiente do laboratório

| Item | Descrição |
| --- | --- |
| Sistema atacante | Kali Linux (máquina virtual) |
| Alvo | DVWA (Damn Vulnerable Web Application) em rede local isolada |
| Ferramenta de ataque | Medusa |
| Ferramenta de reconhecimento | Nmap |
| Wordlists | Listas pequenas criadas para o laboratório (pasta `wordlists/`) |

## Passo a passo

### 1. Reconhecimento com Nmap

Antes de qualquer tentativa de login, identifiquei os serviços abertos no alvo:

```bash
nmap -sV <IP_DO_ALVO>
```

Isso confirma que o serviço web está ativo e em qual porta ele responde.

### 2. Entendendo o formulário de login

Acessei a página de login do DVWA e observei, pelo código-fonte e pelas ferramentas do navegador:

- método do formulário (`POST`);
- nomes dos campos de usuário e senha;
- mensagem exibida quando a senha está errada (isso vira o critério de "falha" do Medusa);
- comportamento do cookie de sessão.

### 3. Ataque com Medusa

Com usuário conhecido do laboratório e uma wordlist pequena de senhas comuns, rodei:

```bash
medusa -h <IP_DO_ALVO> -u admin -P wordlists/senhas-lab.txt -M http \
  -m DIR:/dvwa/login.php -m FORM:"username=^USER^&password=^PASS^&Login=Login" \
  -m "FAIL=Login failed" -t 4
```

O que cada parte faz:

- `-h`: host alvo (somente o laboratório local);
- `-u`: usuário testado;
- `-P`: arquivo com a lista de senhas;
- `-M http`: módulo HTTP do Medusa;
- `FORM`: corpo da requisição, com `^USER^` e `^PASS^` substituídos a cada tentativa;
- `FAIL`: texto que indica login recusado — quando ele some da resposta, o Medusa entende que achou a combinação;
- `-t 4`: número de threads simultâneas (baixo de propósito, para não derrubar o laboratório).

O script `scripts/ataque-medusa.sh` guarda esse comando parametrizado para repetir o teste.

### 4. Resultado

O Medusa encontrou a senha fraca do usuário de laboratório em poucos segundos, porque ela estava na wordlist de senhas comuns. A lição é direta: senha previsível não resiste a automação, mesmo com uma lista pequena.

## Defesas que teriam impedido ou dificultado o ataque

1. **Senhas fortes e únicas** — fora de qualquer wordlist conhecida, com gerenciador de senhas.
2. **MFA (autenticação de dois fatores)** — mesmo com a senha descoberta, o acesso não se completa.
3. **Bloqueio e atraso progressivo** — limitar tentativas por conta e por IP, com espera crescente a cada erro.
4. **CAPTCHA após erros repetidos** — quebra a automação simples.
5. **Monitoramento e alerta** — muitas falhas de login em pouco tempo devem gerar alerta; na AWS, é exatamente esse padrão que o Amazon GuardDuty detecta em achados como `UnauthorizedAccess:EC2/SSHBruteForce`.
6. **Não expor login administrativo à internet** — restringir por IP/VPN sempre que possível.

## Estrutura do repositório

```text
.
├── README.md
├── scripts/
│   └── ataque-medusa.sh
├── wordlists/
│   └── senhas-lab.txt
└── images/
    └── (capturas do laboratório)
```

## O que aprendi

- Como funciona, na prática, um ataque de força bruta contra formulário web;
- Por que o critério de falha (`FAIL`) é a parte mais importante da configuração do Medusa;
- Que a defesa não é uma coisa só: senha forte, MFA, limite de tentativas e monitoramento trabalham juntos;
- A ligação entre o ataque simulado aqui e a detecção defensiva que estudei no desafio do Amazon GuardDuty.

## Referências

- Kali Linux: https://www.kali.org
- DVWA: https://github.com/digininja/DVWA
- Medusa: https://foofus.net/goons/jmk/medusa/medusa.html
- Nmap: https://nmap.org/book/man.html
