GRADLEW := ./gradlew
COMPOSE := docker compose -f dev/docker-compose.yaml
ENV_FILE := dev/local.env

.PHONY: build test clean run start docker-build docker-up docker-start docker-down docker-restart docker-logs

# Gera o jar da aplicação (build.gradle.kts -> build/libs), pulando os testes.
build:
	$(GRADLEW) clean bootJar -x test

# Executa a suíte de testes do projeto.
test:
	$(GRADLEW) test

# Remove os artefatos gerados pelo Gradle (pasta build/).
clean:
	$(GRADLEW) clean

# Sobe a aplicação localmente via Gradle (sem Docker). Carrega as variáveis de
# dev/local.env (ex.: SERVER-PORT), exigidas pelo application.yaml.
run:
	env $$(cat $(ENV_FILE)) $(GRADLEW) bootRun

# Builda o jar (target build) e executa o jar gerado, sem Docker, carregando
# as variáveis de dev/local.env.
start: build
	env $$(cat $(ENV_FILE)) java -jar build/libs/*.jar

# Builda a imagem Docker definida em dev/Dockerfile (stage de build + stage de runtime).
docker-build:
	$(COMPOSE) build

# Sobe o container da aplicação em background, expondo a porta da app (8080) e a de debug (5005).
docker-up:
	$(COMPOSE) up -d

# Builda a imagem (caso tenha mudado) e sobe o container em um único comando.
docker-start:
	$(COMPOSE) up --build -d

# Para e remove o container da aplicação.
docker-down:
	$(COMPOSE) down

# Reinicia o container (down + up), útil após alterar o Dockerfile ou o código.
docker-restart: docker-down docker-up

# Acompanha os logs do container em tempo real.
docker-logs:
	$(COMPOSE) logs -f
