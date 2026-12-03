<div align="center">

# 🏛️ Pipeline Microsoft Fabric : qui détient la dette de qui ?

### La carte souveraine de l'euro : la dette publique que les banques de la zone euro détiennent, pays par pays

**Rome · données réelles de la Banque centrale européenne · Microsoft Fabric Data Factory**

![Microsoft Fabric](https://img.shields.io/badge/Microsoft%20Fabric-Data%20Factory-117865?style=for-the-badge)
![Source](https://img.shields.io/badge/Source-BCE%20%C2%B7%20BSI-0B2545?style=for-the-badge)
![Donn%C3%A9es](https://img.shields.io/badge/Donn%C3%A9es-r%C3%A9elles-2BC08A?style=for-the-badge)
![Pays](https://img.shields.io/badge/Pays-21-EC7048?style=for-the-badge)
![Lignes](https://img.shields.io/badge/Lignes-23%20035-0F9ED5?style=for-the-badge)
![Guide](https://img.shields.io/badge/Guide-7%20pages-F2A93B?style=for-the-badge)

<img src="docs/images/demo.gif" alt="Démonstration du pipeline PL_Roma" width="100%">

</div>

---

## 📊 Aperçu

<img src="docs/images/couverture.png" alt="Qui détient la dette de qui ? Biais domestique des banques de la zone euro, octobre 2026" width="100%">

Rome, 2012 : presque toute la dette publique détenue par les banques italiennes est de la dette de l'État italien. Si l'État vacille, ses banques vacillent avec lui : c'est la **boucle fatale** entre un État et ses banques, au cœur de la crise des dettes de la zone euro.

Chaque mois, la Banque centrale européenne publie le bilan agrégé des banques de chaque pays (le jeu **BSI**, Balance Sheet Items). On y lit combien de dette publique elles détiennent : **celle de leur propre État**, et **celle de toute la zone euro**. Le rapport des deux s'appelle le **biais domestique**.

Ce projet construit, dans Microsoft Fabric, un pipeline qui :

1. **demande d'abord à la BCE** quel est le dernier mois publié ;
2. **charge en un seul appel** 21 pays, 3 mesures, de janvier 2008 jusqu'à ce mois ;
3. **calcule la carte** avec une vue SQL et un Script à deux jeux de résultats ;
4. **filtre et nomme** les pays dont les banques sont les plus « nationales » ;
5. **publie la carte du jour** dans un canal Microsoft Teams, en une phrase.

Aucun fichier n'est téléchargé à la main. Le mois suivant, le pipeline trouve tout seul le nouveau mois.

---

## 🎯 Résultats clés

| Indicateur | Valeur, octobre 2026 |
|---|---|
| Pays de la zone euro couverts | **21** |
| Lignes chargées en un seul appel | **23 035**, de 2008-01 à 2026-10 |
| Dette publique de la zone euro détenue par leurs banques | **2 404 Md€** |
| Part émise par leur propre État | **57,6 %** (78,1 % en 2013) |
| Plus gros portefeuille national | **Italie : 409,6 Md€** de dette italienne |
| Plus forte désintoxication | **Lituanie : de 97,5 % en 2009-03 à 28,6 %** |
| Pays au-dessus de 60 % | **SK 79,3 % · IT 74,7 % · HR 74,1 % · BG 71,9 % · FR 71,7 % · ES 63,1 %** |
| Activités du pipeline | **8**, toutes vertes |

<img src="docs/diagram/biais_domestique.svg" alt="Biais domestique des banques de 2008 à octobre 2026 : zone euro, Italie, Espagne, France, Allemagne, Portugal" width="85%">

> **Biais domestique** = dette de son propre État ÷ dette publique de la zone euro détenue par les banques du pays. À 100 %, les banques ne prêtent qu'à leur État ; à 0 %, elles ne lui prêtent rien.

<img src="docs/diagram/qui_detient_quoi.svg" alt="Dette publique de la zone euro détenue par les banques, en Md€, part nationale et part des autres États" width="85%">

---

## 💼 Impact métier

- **Une veille du risque souverain automatisée.** Le risk manager, le trésorier ou l'analyste crédit reçoit chaque mois, dans Teams, la carte des expositions souveraines des banques de la zone euro, sans ouvrir un seul fichier.
- **Toujours le dernier mois publié.** Le pipeline interroge d'abord la BCE et garde la réponse dans une variable : la copie s'arrête exactement au mois disponible, sans date à saisir.
- **Une seule adresse, toute la zone euro.** Un appel à l'API de la BCE rapporte 21 pays et 3 mesures sur près de 19 ans : pas de boucle par pays, pas de fichier intermédiaire.
- **Une logique métier lisible et versionnable.** Le calcul vit dans une vue SQL ; le Script ne fait que lire et mettre en forme. On corrige un calcul sans ouvrir le pipeline.
- **Un seuil et un périmètre ajustables.** Le paramètre `countries` choisit les pays, la condition du Filtre fixe le seuil : on change l'analyse sans toucher au SQL.

---

## 🧭 Synthèse

| Étape | Ce qui se passe |
|---|---|
| **Sonder** | `Probe ECB` (Web) demande la dernière observation publiée ; `Set as_of` lit le mois dans la réponse : `2026-10`. |
| **Charger** | `Get holdings` (Copier les données, HTTP) charge les 21 pays et les 3 mesures jusqu'à `as_of` dans la table `bsi_sov` de `LH_Roma`. |
| **Synchroniser** | `Sync LH` rend la table lisible depuis l'entrepôt. |
| **Calculer** | La vue `dbo.v_sov_map` calcule le biais domestique et le pic historique ; `Map exposures` (Script) rend deux jeux de résultats. |
| **Filtrer et nommer** | `Home bias 60` garde les pays à 60 % ou plus ; `Each flag` les parcourt dans l'ordre et `Add flag` écrit « IT 74,7 % » dans la variable `flags`. |
| **Publier** | `Post sovereign map` publie la phrase du jour et les pays signalés dans Microsoft Teams. |

---

## ⚙️ Le pipeline

<img src="docs/images/pipeline_canevas.png" alt="PL_Roma : les huit activités sur le canevas" width="100%">

<img src="docs/images/pipeline_execution.png" alt="PL_Roma après exécution : huit activités vertes" width="100%">

| # | Activité | Type dans Fabric | Rôle |
|---|---|---|---|
| 1 | `Probe ECB` | Web | Demande la dernière observation publiée (`lastNObservations=1`) |
| 2 | `Set as_of` | Définir une variable | Découpe la réponse texte et garde la colonne `TIME_PERIOD` |
| 3 | `Get holdings` | Copier les données, HTTP, texte délimité | Charge 21 pays, 3 mesures, de 2008-01 à `as_of`, dans `bsi_sov` |
| 4 | `Sync LH` | Actualiser le point de terminaison SQL | Rend `bsi_sov` lisible depuis l'entrepôt |
| 5 | `Map exposures` | Script | Lit la vue, rend `resultSets[0]` (un pays par ligne) et `resultSets[1]` (la phrase) |
| 6 | `Home bias 60` | Filtrer | Garde les pays dont le biais domestique est d'au moins 60 % |
| 7 | `Each flag` · `Add flag` | ForEach séquentiel · Ajouter une variable | Écrit « pays valeur % » dans le tableau `flags`, dans l'ordre |
| 8 | `Post sovereign map` | Microsoft Teams | Publie la carte du jour dans un canal |

### Paramètre et variables

<img src="docs/images/variables.png" alt="Variables du pipeline : as_of en chaîne, flags en tableau" width="75%">

| Nom | Type | Rôle |
|---|---|---|
| `countries` | Paramètre, String | `AT+BE+BG+CY+DE+EE+ES+FI+FR+GR+HR+IE+IT+LT+LU+LV+MT+NL+PT+SI+SK` |
| `as_of` | Variable, Chaîne | Le dernier mois publié par la BCE |
| `flags` | Variable, Tableau | Les pays signalés, par exemple `IT 74,7 %` |

### Une adresse, trois mesures, vingt et un pays

```
BSI/M.{countries}.N.A.A30+T00.A.1.U2+U6+Z5.2100+0000.Z01.E?format=csvdata&detail=dataonly&startPeriod=2008-01&endPeriod={as_of}
```

| Mesure | Code | Ce qu'elle compte |
|---|---|---|
| Dette de son propre État | `A30 · U6 · 2100` | Titres émis par l'État du pays |
| Dette de la zone euro | `A30 · U2 · 2100` | Titres des 21 États |
| Taille du bilan | `T00 · Z5 · 0000` | Total de l'actif |

Chaque `+` ajoute une valeur : la BCE renvoie toutes les combinaisons qui existent, soit **23 035 lignes**. La vue ne garde que les trois utiles.

### Les expressions clés

```
@split(split(activity('Probe ECB').output.Response, decodeUriComponent('%0A'))[1], ',')[12]
@concat('BSI/M.', pipeline().parameters.countries, '.N.A.A30+T00.A.1.U2+U6+Z5.2100+0000.Z01.E?format=csvdata&detail=dataonly&startPeriod=2008-01&endPeriod=', variables('as_of'))
@activity('Map exposures').output.resultSets[0].rows
@greaterOrEquals(float(string(item().home_bias)), 60)
@activity('Home bias 60').output.Value
@concat(item().country, ' ', replace(string(item().home_bias), '.', ','), ' %')
@{activity('Map exposures').output.resultSets[1].rows[0].msg} Au-dessus de 60 % : @{join(variables('flags'), ' · ')}.
```

Dans le message Teams, chaque expression s'écrit avec des accolades `@{…}` : sans elles, Teams publie le texte de la formule au lieu des chiffres. Toutes les valeurs à coller sont dans [pipeline/expressions.txt](pipeline/expressions.txt).

### Le premier mois trouvé

<img src="docs/images/sortie_set_as_of.png" alt="Sortie de Set as_of : 2026-10" width="100%">

### Le résultat dans Teams

<img src="docs/images/message_teams.png" alt="Message Teams : qui détient la dette de qui" width="85%">

---

## 🔗 Lignage

```mermaid
flowchart LR
    BCE["API BCE<br/>BSI, mensuel"] -->|Web| PR["Probe ECB"]
    PR --> SA["Set as_of<br/>2026-10"]
    SA --> GH["Get holdings"]
    BCE -->|HTTP, CSV| GH
    GH --> T[("LH_Roma<br/>bsi_sov")]
    T --> SY["Sync LH"]
    SY --> V[("WH_Roma<br/>v_sov_map")]
    V --> ME["Map exposures<br/>Script"]
    ME -->|resultSets 0| HB["Home bias 60<br/>Filtrer"]
    HB --> EF["Each flag<br/>Add flag"]
    ME -->|resultSets 1| TE["Post sovereign map<br/>Teams"]
    EF --> TE
```

<img src="docs/images/lignage.png" alt="Vue Lignage de l'espace de travail Fabric" width="75%">

---

## 🏗️ Architecture

<img src="docs/diagram/architecture.svg" alt="Architecture du pipeline PL_Roma" width="100%">

| Élément Fabric | Nom | Rôle |
|---|---|---|
| Espace de travail | `Fabric_Pipeline_20` | Contient tout le projet |
| Lakehouse | `LH_Roma` | Table `bsi_sov`, les données brutes de la BCE |
| Entrepôt | `WH_Roma` | Vue `dbo.v_sov_map`, une ligne par pays |
| Pipeline | `PL_Roma` | Les huit activités, paramètre `countries`, variables `as_of` et `flags` |

### La vue SQL

<img src="docs/images/vue_sov_map.png" alt="SELECT * FROM dbo.v_sov_map : 21 lignes" width="85%">

[sql/v_sov_map.sql](sql/v_sov_map.sql) range les trois mesures en colonnes par pays et par mois, calcule le biais domestique et la part de la dette d'État dans le bilan, puis, avec deux `ROW_NUMBER`, garde le dernier mois publié et retrouve le pic historique de chaque pays.

| Colonne | Sens |
|---|---|
| `country`, `as_of` | Le pays, le dernier mois publié |
| `dom_m`, `ea_m` | Dette nationale, dette de la zone euro, en M€ |
| `domestic_bn`, `other_ea_bn` | Les mêmes, en Md€ |
| `home_bias` | Biais domestique, en % |
| `sov_share_assets` | Part de la dette d'État dans le bilan, en % |
| `peak_home_bias`, `peak_date` | Le pic historique et son mois |

### Vérifié dans l'entrepôt

<img src="docs/images/controle_sql.png" alt="Résultat de controle.sql : 23 035 lignes, 21 pays, 2008-01 à 2026-10" width="85%">

[sql/controle.sql](sql/controle.sql) donne **23 035** lignes, **21** pays, de **2008-01** à **2026-10**, puis la carte complète et les totaux : **2 404 Md€** et **57,6 %** de part nationale.

---

## 🧰 Stack technique

| Domaine | Outils |
|---|---|
| Orchestration | Microsoft Fabric Data Factory : Web, Définir une variable, Copier les données (HTTP), Actualiser le point de terminaison SQL, Script, Filtrer, ForEach, Ajouter une variable, Microsoft Teams |
| Paramétrage | Paramètre de pipeline `countries`, variables `as_of` (chaîne) et `flags` (tableau) |
| Expressions | `split`, `decodeUriComponent`, `concat`, `greaterOrEquals`, `float`, `string`, `replace`, `join`, interpolation `@{…}` |
| Stockage | Lakehouse (table Delta), entrepôt Fabric |
| Calcul | T-SQL : vue avec CTE, agrégation conditionnelle, `ROW_NUMBER`, nom à trois parties, Script à deux jeux de résultats |
| Restitution | Message Microsoft Teams écrit par le SQL et le pipeline |
| Source | Banque centrale européenne, API SDMX, jeu BSI |
| Secours | Notebook ([notebooks/NB_Roma_planB.ipynb](notebooks/NB_Roma_planB.ipynb)) si le connecteur HTTP manque |

---

## 📁 Contenu du dépôt

```
fabric-pipeline-express-20/
├── README.md
├── pipeline/
│   └── expressions.txt              # toutes les valeurs et expressions à coller
├── sql/
│   ├── v_sov_map.sql                # la vue : une ligne par pays, pic historique
│   ├── map_exposures.sql            # le Script : deux jeux de résultats
│   └── controle.sql                 # la vérification dans l'entrepôt
├── notebooks/
│   └── NB_Roma_planB.ipynb          # plan B sans connecteur HTTP
└── docs/
    ├── Pipeline_Fabric_Guide_20_public.pdf
    ├── diagram/
    │   ├── architecture.svg
    │   ├── biais_domestique.svg
    │   └── qui_detient_quoi.svg
    └── images/
        ├── demo.gif
        ├── couverture.png
        ├── pipeline_canevas.png
        ├── pipeline_execution.png
        ├── variables.png
        ├── sortie_set_as_of.png
        ├── vue_sov_map.png
        ├── controle_sql.png
        ├── message_teams.png
        └── lignage.png
```

---

## 🚀 Refaire le projet

1. Ouvrez le guide pas à pas : [docs/Pipeline_Fabric_Guide_20_public.pdf](docs/Pipeline_Fabric_Guide_20_public.pdf), sept pages, environ 30 minutes.
2. Créez l'espace `Fabric_Pipeline_20`, le lakehouse `LH_Roma` et l'entrepôt `WH_Roma`.
3. Construisez `PL_Roma` jusqu'à `Sync LH` avec les valeurs de [pipeline/expressions.txt](pipeline/expressions.txt), puis exécutez-le une première fois : la table `bsi_sov` apparaît.
4. Dans `WH_Roma`, exécutez [sql/v_sov_map.sql](sql/v_sov_map.sql), puis ajoutez `Map exposures` avec [sql/map_exposures.sql](sql/map_exposures.sql).
5. Ajoutez le Filtre, la boucle `Each flag` en **séquentiel** et le message Teams, lancez le pipeline, puis vérifiez avec [sql/controle.sql](sql/controle.sql).

> Pour chaque activité qui demande votre compte, créez une connexion neuve avec **+ Nouveau**, Compte d'organisation. Pour suivre chaque mois, planifiez `PL_Roma` avec **Planification** : il prendra toujours le dernier mois publié par la BCE.

---

## ✅ Conclusion

Ce projet montre un pipeline qui pose d'abord une question avant d'agir : il demande à la BCE jusqu'où charger, garde la réponse dans une variable, puis s'en sert pour borner la copie. La logique de calcul vit dans une vue SQL, un seul Script en tire deux réponses différentes, et c'est le pipeline lui-même qui filtre, parcourt et nomme les pays avant de publier la carte dans Teams. Le tout sur des données réelles de la Banque centrale européenne, pour 21 pays et près de 19 ans d'historique.

## 💡 Le mot de la fin

> Construire pour explorer. Explorer pour comprendre. Et apprendre en chemin.

---

## 👤 Auteur

**Abdoul Hamid Diallo** · Microsoft Data & AI Engineer

[![LinkedIn](https://img.shields.io/badge/LinkedIn-Abdoul%20Hamid%20Diallo-0A66C2?style=flat-square)](https://www.linkedin.com/in/abdoul-hamid-diallo-fabric-data-engineer/)
[![GitHub](https://img.shields.io/badge/GitHub-abdoulhamiddiallo-181717?style=flat-square&logo=github)](https://github.com/abdoulhamiddiallo)

**Certifications Microsoft :** AI-102 Azure AI Engineer Associate · DP-100 Azure Data Scientist Associate · DP-600 Fabric Analytics Engineer Associate · DP-700 Fabric Data Engineer Associate · PL-300 Power BI Data Analyst Associate · AI-900 Azure AI Fundamentals · DP-900 Azure Data Fundamentals

<sub>Source des données : Banque centrale européenne, ECB Data Portal, Balance Sheet Items (BSI), data-api.ecb.europa.eu, de janvier 2008 à octobre 2026, consultées le 3 décembre 2026.</sub>
