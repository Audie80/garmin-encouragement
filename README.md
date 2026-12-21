# Garmin Encouragement

## Contexte du projet

Garmin Encouragement est un widget Garmin Connect IQ pour cyclistes. Il propose des encouragements locaux pendant les périodes d'effort élevé, sans modèle de langage, sans accès réseau et sans service payant.

L'application utilise un catalogue statique de phrases pré-rédigées et validées. Une phrase est choisie pseudo-aléatoirement parmi les entrées valides du contexte détecté et de la langue configurée sur l'appareil. Les trois contextes pris en charge sont :

- `EFFORT_TIME` : effort soutenu pendant une durée configurée
- `SLOPE` : effort élevé lié à une pente
- `SPEED` : effort élevé lié à la vitesse

Le catalogue contient actuellement 300 phrases :

- Anglais (`en`) : 50 phrases par contexte
- Français (`fr`) : 50 phrases par contexte
- Le français est utilisé lorsque la langue système est le français; l'anglais est utilisé pour l'anglais et toute autre langue système.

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

Le widget sélectionne uniquement des phrases locales acceptées pour être affichées. Le catalogue français est choisi uniquement lorsque la langue système est le français; dans tous les autres cas, le catalogue anglais est utilisé. Le widget doit rester discret et ne doit pas masquer les informations normales d'entraînement lorsqu'un catalogue est manquant, incompatible, non disponible ou dépourvu d'une correspondance exacte de contexte.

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

## Tester manuellement l'interface du simulateur

Cette procédure lance le binaire de production dans le simulateur. Elle nécessite
deux terminaux : le premier sert à compiler et à garder le simulateur ouvert; le
second charge l'application.

### Terminal 1 — compiler et lancer le simulateur

Depuis la racine du dépôt, compiler le binaire de production :

```sh
monkeyc \
  -d edgeexplore \
  -f monkey.jungle \
  -o build/offline-encouragement.prg \
  -y build/developer-key.der
```

Une fois la compilation terminée, lancer le simulateur dans le même terminal et
le laisser ouvert :

```sh
connectiq
```

### Terminal 2 — charger le binaire dans le simulateur

Dans un autre terminal, depuis la racine du dépôt, exécuter :

```sh
monkeydo build/offline-encouragement.prg edgeexplore
```

### Manipulation des menus de l'interface du simulateur

Le simulateur s'ouvre dans une nouvelle fenêtre, avec un visuel du compteur Edge Explore et le widget ouvert et vide.

Via le menu Settings->Language choisir la langue de l'interface, par exemple French.

Via le menu simulation->Activity Data sélectionner un fichier GPX valide (avec des données de vitesse instantanée élevées).

Lancer la lecture du fichier GPX.

Le widget va alors afficher des phrases d'encouragement si les conditions d'effort sont remplies.

## Exécuter les tests automatisés

`test-monkey.jungle` inclut les sources de production ainsi que les tests unitaires
et d'intégration. Ces tests sont distincts du lancement manuel de l'interface.

Dans le premier terminal, compiler le binaire de test puis lancer le simulateur :

```sh
monkeyc \
  -d edgeexplore \
  -f test-monkey.jungle \
  -t \
  -o build/offline-encouragement-test.prg \
  -y build/developer-key.der

connectiq
```

Dans un second terminal, exécuter les tests :

```sh
monkeydo build/offline-encouragement-test.prg edgeexplore -t
```

Les tests vérifient notamment que :

- `Rez.JsonData.PhraseCatalog` peut être chargé
- `catalogVersion` vaut `1`
- le catalogue contient 300 phrases
- une phrase apparaît dès le premier contexte éligible, disparaît après 10 secondes, puis le délai de 60 secondes commence

Résultat attendu :

```text
PASSED (passed=13, failed=0, errors=0)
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
2. Paramétrer le compteur sur `fr`, `en` ou une autre langue.
3. Produire un contexte d'effort éligible.
4. Vérifier qu'une phrase française apparaît pour `fr` et qu'une phrase anglaise apparaît pour `en` ou toute autre langue, en moins de deux secondes.
5. Vérifier la priorité du contexte lorsque plusieurs signaux sont actifs.
6. Vérifier que chaque phrase disparaît après 10 secondes et que le délai de 60 secondes avant la suivante commence lorsqu'elle disparaît.
7. Vérifier qu'une même phrase consécutive n'est pas répétée lorsqu'une alternative existe.
8. Vérifier qu'une langue système autre que `fr` utilise le catalogue anglais et qu'une correspondance de contexte absente ne provoque pas de sélection dans une autre catégorie.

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
