## TP 07

### Étapes 4 et 5

| Run     | Heure | Durée | Lien du run |
| ------- | ----- | ----- | ----------- |
| prévu   | 11h07 | 1 min | —           |
| 1er run | 11h07 | 26s   | https://github.com/Hugomlle05/demo-cicd-maille/actions/runs/49515016810/attempts/1 |
| 2e run  | 11h08 | 13s   | https://github.com/Hugomlle05/demo-cicd-maille/actions/runs/49515016810/attempts/2 |

- j'avais mis 1 min, c'était plus rapide que prévu
- 1er run : `maven cache is not found`
- 2e run : `Cache restored successfully`
- au 1er run il a fallu tout télécharger depuis maven central et ça a été mis en cache, au 2e il a juste récupéré le cache donc 2x plus rapide

### Étape 7

- pari : seul build (25) passe, le jdk 21 peut pas compiler en release 25
- erreur sur build (21) : `[ERROR] Failed to execute goal org.apache.maven.plugins:maven-compiler-plugin:3.15.0:compile (default-compile) on project demo-cicd: Fatal error compiling: error: release version 25 not supported -> [Help 1]`
- c'est bien ça, 21 rouge et 25 vert

### Étape 10

- pari : job vert avec juste un warning, et pas d'artifact dans le run
- ligne de l'upload : `No files were found with the provided path: dossier-inexistant/. No artifacts will be uploaded.`
- c'est ça, tout vert et 0 artifact

## TP 08

### Étape 7

- pari (10h41) : ça passe
- `[WARNING] Rule violated for class org.sebsy.cicd.Version: instructions covered ratio is 0.75, but expected minimum is 0.80`
- raté, 75 % : aucun test appelait nextPatch() (0 % dans le rapport)

### Étape 12

- `[ERROR] Low: Comparison of String objects using == or != in org.sebsy.cicd.App.health(HttpExchange) [org.sebsy.cicd.App] At App.java:[line 38] ES_COMPARING_STRINGS_WITH_EQ`
- run rouge : https://github.com/Hugomlle05/demo-cicd-maille/actions/runs/50023621689
- == compare les références et pas le contenu des String, donc HEALTH=down passerait jamais et /health dirait jamais DOWN
- en local pareil, build rouge sur la même règle (juste le message est en français)

### Étape 18

- verdict sur la PR #5 : `[WARNING] Rule violated for class org.sebsy.cicd.Version: instructions covered ratio is 0.75, but expected minimum is 0.80`
- zone de fusion : « Some checks were not successful — 2 failing, 2 successful checks », build (21) et build (25) en Required, bouton « Merge pull request » grisé

## TP 09

### Étape 4

- pari (17h08) : `COPY pom.xml .` sera la 1re instruction plus en CACHED
- c'est bien ça, et tout ce qui est en dessous est refait aussi, le go-offline a repris 33s

build après modif de App.java :

```
#8 [build 2/6] WORKDIR /app
#8 CACHED
#9 [build 3/6] COPY pom.xml .
#9 CACHED
#10 [build 4/6] RUN mvn -B dependency:go-offline
#10 CACHED
#11 [build 5/6] COPY src ./src
#11 DONE 0.0s
#12 [build 6/6] RUN mvn -B clean package -DskipTests
#12 DONE 3.8s
```

build après modif de pom.xml :

```
#8 [build 2/6] WORKDIR /app
#8 CACHED
#9 [build 3/6] COPY pom.xml .
#9 DONE 0.0s
#10 [build 4/6] RUN mvn -B dependency:go-offline
#10 DONE 33.5s
#11 [build 5/6] COPY src ./src
#11 DONE 0.0s
#12 [build 6/6] RUN mvn -B clean package -DskipTests
#12 DONE 2.6s
```

### Étape 7

- pari (17h14) : oui il y aura des couches CACHED, grâce au cache gha
- c'est ça : pom.xml et go-offline sont CACHED, il récupère juste les couches depuis le cache (~9s au lieu de 25s de go-offline sans cache), seuls COPY src et le package sont refaits

2e run (commit qui touche que App.java) : https://github.com/Hugomlle05/demo-cicd-maille/actions/runs/50098385599

```
#11 [build 3/6] COPY pom.xml .
#11 CACHED
#12 [build 2/6] WORKDIR /app
#12 CACHED
#13 [build 4/6] RUN mvn -B dependency:go-offline
#13 CACHED
#13 [build 4/6] RUN mvn -B dependency:go-offline
#13 DONE 6.1s
#13 [build 4/6] RUN mvn -B dependency:go-offline
#13 DONE 7.4s
#13 [build 4/6] RUN mvn -B dependency:go-offline
#13 DONE 8.0s
#13 [build 4/6] RUN mvn -B dependency:go-offline
#13 DONE 8.9s
#14 [build 5/6] COPY src ./src
#14 DONE 4.1s
#15 [build 6/6] RUN mvn -B clean package -DskipTests
#15 DONE 3.7s
```
