# Garmin Encouragement

## Contexte du projet

Garmin Encouragement est un widget Garmin Connect IQ pour cyclistes. Il propose des encouragements locaux pendant les périodes d'effort élevé, sans modèle de langage, sans accès réseau et sans service payant.

L'application utilise un catalogue statique de phrases pré-rédigées et validées. La sélection dépend du contexte d'effort détecté et de la langue configurée sur l'appareil. Les trois contextes pris en charge sont :

- `EFFORT_TIME` : effort soutenu pendant une durée configurée
- `SLOPE` : effort élevé lié à une pente
- `SPEED` : effort élevé lié à la vitesse

Le catalogue contient actuellement 300 phrases :

- Anglais (`en`) : 50 phrases par contexte
- Français (`fr`) : 50 phrases par contexte
- `en` est la langue par défaut documentée

La vitesse instantanée et la vitesse moyenne peuvent alimenter le contexte `SPEED`. La priorité des contextes est effort soutenu, pente, puis vitesse.

### Configuration des seuils

Le futur widget doit proposer les profils prédéfinis `low`, `standard` et `high`, ainsi qu’un profil `custom`. Les réglages couvrent la durée d’effort soutenu, le pourcentage de pente, la vitesse instantanée et la vitesse moyenne. Les durées disponibles sont 30, 60 et 120 secondes; les pentes prédéfinies sont 3 %, 5 % et 8 %. Les vitesses utilisent l’unité configurée sur le compteur. Les préférences sont locales, disponibles hors ligne et modifiables uniquement à l’arrêt ou hors entraînement actif. Toutes les données d'effort proviennent du compteur; la fréquence cardiaque n'est pas utilisée. Une phrase immédiatement précédente est évitée lorsqu'une autre entrée valide est disponible.

Les données d'activité restent sur l'appareil. Le widget ne transmet ni mesure d'effort, ni identifiant de demande, ni texte sélectionné vers un service externe.

### Cible prise en charge

- Appareil : Garmin Edge Explore
- Identifiant Connect IQ : `edgeexplore`
- Connect IQ SDK : 9.3.1
- API minimale : 3.1

## Fonctionnement attendu

Le widget sélectionne uniquement des phrases locales acceptées pour être affichées. Il doit rester discret et ne doit pas masquer les informations normales d'entraînement lorsqu'un catalogue est manquant, incompatible, non disponible ou dépourvu d'une correspondance exacte.

Les textes ne doivent contenir aucune revendication médicale ou de performance non étayée, aucun langage culpabilisant ni aucun élément fondé sur la peur.

## Prérequis

- Linux, macOS ou Windows avec le SDK Garmin Connect IQ installé
- SDK Connect IQ 9.3.1
- Profil appareil Edge Explore installé
- Java disponible pour les outils `monkeyc` et `monkeydo`
- OpenSSL pour générer une clé de développement locale

Le SDK officiel peut être installé avec Garmin SDK Manager. Dans cet environnement, le compilateur est disponible à :

```text
~/.Garmin/ConnectIQ/Sdks/connectiq-sdk-lin-9.3.1-2026-12-07-7ab200325/bin/monkeyc
```

## Mise en route

### 1. Cloner le dépôt

```sh
git clone <URL_DU_DEPOT>
cd garmin-encouragement
```

### 2. Vérifier les fichiers principaux

```text
manifest.xml                         Déclaration de l'application Edge Explore
monkey.jungle                        Sources et ressources du projet
src/EncouragementApp.mc              Entrée de l'application
src/EncouragementCatalog.mc          Chargement et sélection du catalogue
src/EncouragementValidator.mc        Validation des phrases
src/EffortContext.mc                 Éligibilité et priorité des efforts
src/Widget.mc                        Affichage du widget
resources/jsonData/                  Catalogue JSON embarqué
specs/004-on-device-llm-encouragement/  Spécification et guide de validation
```

### 3. Générer une clé de développement locale

Une clé est nécessaire pour compiler les binaires Connect IQ. Conservez-la hors du suivi Git.

```sh
mkdir -p build
openssl genrsa -traditional -out build/developer-key.pem 4096
openssl pkcs8 -topk8 -inform PEM -outform DER \
  -in build/developer-key.pem -out build/developer-key.der -nocrypt
```

Le fichier `*.der` est un artefact local. Ne le partagez pas et ne l'ajoutez pas au dépôt.

## Construire pour Edge Explore

Depuis la racine du dépôt :

```sh
monkeyc \
  -d edgeexplore \
  -f monkey.jungle \
  -o build/offline-encouragement.prg \
  -y build/developer-key.der \
  -l 2
```

La compilation doit produire `build/offline-encouragement.prg`.

### Tester l'affichage avec une activité simulée

Ce binaire de test séparé injecte une vitesse actuelle et moyenne de 8 m/s
(28,8 km/h) et 10 secondes d'activité. Il doit afficher une phrase du contexte
`SPEED`, même si le simulateur ne fournit aucune donnée d'activité. Le widget de
production n'utilise pas ces valeurs simulées.

```sh
monkeyc \
  -d edgeexplore \
  -f simulator-test.jungle \
  -o build/offline-encouragement-simulator-test.prg \
  -y build/developer-key.der \
  -l 2

monkeydo build/offline-encouragement-simulator-test.prg edgeexplore
```

Le pied de l'écran indique `TEST` lorsque ces données simulées sont actives.

## Tester dans le simulateur

### Créer une jungle de test

Le fichier temporaire suivant doit exposer les sources de production et le test d'intégration :

```text
project.manifest = /chemin/absolu/vers/garmin-encouragement/manifest.xml
base.sourcePath = /chemin/absolu/vers/garmin-encouragement/src;/chemin/absolu/vers/garmin-encouragement/tests/integration
base.resourcePath = /chemin/absolu/vers/garmin-encouragement/resources
```

Dans ce dépôt, une copie locale peut être placée dans `build/test-monkey.jungle`.

### Compiler puis lancer le test

```sh
monkeyc \
  -d edgeexplore \
  -f build/test-monkey.jungle \
  -t \
  -o build/offline-encouragement-test.prg \
  -y build/developer-key.der \
  -l 2

connectiq
monkeydo build/offline-encouragement-test.prg edgeexplore -t
```

Le test d'intégration vérifie que :

- `Rez.JsonData.PhraseCatalog` peut être chargé
- `catalogVersion` vaut `1`
- le catalogue contient 300 phrases

### Résultat attendu

```text
PASSED (passed=1, failed=0, errors=0)
```

## Valider le catalogue

Le catalogue peut être vérifié localement avec Node.js :

```sh
node -e '
const fs = require("fs");
const catalog = JSON.parse(fs.readFileSync("resources/jsonData/phrase-catalog.json", "utf8"));
const languages = ["en", "fr"];
const contexts = ["EFFORT_TIME", "SLOPE", "SPEED"];
if (catalog.catalogVersion !== 1 || catalog.phrases.length !== 300) process.exit(1);
for (const language of languages) {
  for (const context of contexts) {
    const matches = catalog.phrases.filter((phrase) =>
      phrase.language === language && phrase.context === context
    );
    if (matches.length !== 50) process.exit(1);
  }
}
console.log("catalog ok: 300 entries, en/fr x EFFORT_TIME/SLOPE/SPEED, 50 each");
'
```

## Scénarios hors ligne

1. Désactiver l'accès réseau.
2. Paramétrer le compteur sur `en` ou `fr`.
3. Produire un contexte d'effort éligible.
4. Vérifier qu'une phrase correspondante apparaît en moins de deux secondes.
5. Vérifier la priorité du contexte lorsque plusieurs signaux sont actifs.
6. Vérifier le rafraîchissement limité à 60 secondes.
7. Vérifier qu'une même phrase consécutive n'est pas répétée lorsqu'une alternative existe.
8. Vérifier qu'une langue ou une correspondance absente ne provoque aucun remplacement dans une autre langue ou catégorie.

Pour les scénarios complets, consulter [quickstart.md](specs/004-on-device-llm-encouragement/quickstart.md).

## Maintenance de la documentation

Toute modification du catalogue, du SDK, de l'appareil cible, des langues ou contextes, des commandes de build/test, des contraintes ou du comportement visible doit être appliquée aux spécifications concernées et à ce README dans la même modification.

Après chaque mise à jour de spécification ou de catalogue, exécuter :

```sh
.specify/scripts/bash/check-readme-sync.sh
```

Le contrôle vérifie les valeurs principales du manifeste, du catalogue, les liens Markdown et la présence des sections documentées du README.

## Structure du dépôt

```text
src/                 Code Monkey C du widget
resources/           Ressources, icônes, chaînes et catalogue JSON
tests/unit/          Tests unitaires futurs
tests/integration/   Tests d'intégration
tests/contract/      Tests de contrat futurs
specs/               Spécifications, plans, données et tâches Speckit
build/               Artefacts locaux de compilation et clé de développement ignorés
```

## Documentation associée

- [Spécification](specs/004-on-device-llm-encouragement/spec.md)
- [Plan d'implémentation](specs/004-on-device-llm-encouragement/plan.md)
- [Modèle de données](specs/004-on-device-llm-encouragement/data-model.md)
- [Guide de validation](specs/004-on-device-llm-encouragement/quickstart.md)
- [Décisions techniques](specs/004-on-device-llm-encouragement/research.md)
- [Liste des tâches](specs/004-on-device-llm-encouragement/tasks.md)
