## TP 07

### Étapes 4 et 5 — durée du job `build`

| Run     | Heure            | Durée  | Lien du run |
| ------- | ---------------- | ------ | ----------- |
| prévu   | 2026-12-15 11:07 | ~1 min | —           |
| 1er run | 2026-12-15 11:07 | 26 s   | https://github.com/Hugomlle05/demo-cicd-maille/actions/runs/49515016810/attempts/1 |
| 2e run  | 2026-12-15 11:08 | 13 s   | https://github.com/Hugomlle05/demo-cicd-maille/actions/runs/49515016810/attempts/2 |

- Écart au pari : prévu ~1 min, réel 26 s puis 13 s ; j'avais surestimé, le JDK 25 est déjà dans le tool-cache du runner.
- 1er run, `setup-java` : `maven cache is not found`
- 2e run, `setup-java` : `Cache restored from key: setup-java-Linux-x64-maven-d487742443d557c93d7fb93a80484cbf4450c57ce808688bc68ea41629cddc6f`
- Cause : le 1er run a téléchargé toutes les dépendances Maven puis sauvé `~/.m2/repository` en cache (clé = hash du `pom.xml`) ; le 2e, même `pom.xml`, l'a restauré au lieu de tout retélécharger.

### Étape 7 — `maven.compiler.release` à 25 sur la matrice 21/25

- Prédiction (2026-12-15 11:09) : seule `build (25)` compile encore ; `build (21)` échoue, un JDK 21 ne sait pas produire du bytecode Java 25.
- Erreur exacte de `build (21)` (https://github.com/Hugomlle05/demo-cicd-maille/actions/runs/49515400825) : `[ERROR] Failed to execute goal org.apache.maven.plugins:maven-compiler-plugin:3.15.0:compile (default-compile) on project demo-cicd: Fatal error compiling: error: release version 25 not supported -> [Help 1]`
- Écart : aucun, `build (25)` est verte et `build (21)` rouge ; sans `fail-fast: false`, la 25 aurait été annulée et on n'aurait pas su qu'elle passait.

### Étape 10 — upload sans fichier, sans `if-no-files-found: error`

- Prédiction (2026-12-15 11:10) : job `build (25)` vert, l'étape d'upload n'affiche qu'un avertissement, et le run ne contient aucun artifact.
- Ligne de l'étape d'upload (https://github.com/Hugomlle05/demo-cicd-maille/actions/runs/49515681281) : `##[warning]No files were found with the provided path: dossier-inexistant/. No artifacts will be uploaded.`
- Écart : aucun, les deux jobs sont verts et le run a 0 artifact ; sans `if-no-files-found: error`, un jar manquant passerait inaperçu.
