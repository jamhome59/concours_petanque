# Gestion de concours de pétanque

Application web mobile-first, hébergée sur le PC de la table de marque et accessible en Wi-Fi local, sans Internet.
Implémentation du **DSF v1.0** (spécifications fonctionnelles) et du **DAT v1.0** (architecture technique).

## Prérequis

- Node.js 20 LTS ou plus récent
- Windows 10/11 ou Linux (Ubuntu 22.04+)
- Accès Internet **une seule fois** pendant l'installation (téléchargement des dépendances et des moteurs Prisma)

## Installation et lancement

Windows : double-cliquer sur `Lancer_Concours.bat`
Linux / macOS : `./lancer_concours.sh`

Les scripts installent, compilent et démarrent le serveur sur le port 3000, puis ouvrent `http://localhost:3000`.

Manuellement :

```bash
npm ci
npx prisma generate
npx prisma db push --skip-generate
npm run build
npm start
```

## Réseau (DAT §2)

L'application **ne crée pas** le point d'accès Wi-Fi : elle le détecte. Avant le concours, activez sur le PC :

- Windows : Paramètres > Réseau > Point d'accès mobile, nom `CONCOURS_PETANQUE`, mot de passe affiché dans l'onglet Accès & exports.
- Linux : créez un point d'accès (NetworkManager) avec le même nom.

Au-delà d'environ 25 smartphones, branchez un routeur Wi-Fi sans Internet en Ethernet sur le PC.

## Accès

| Rôle | Accès | Restriction |
|---|---|---|
| Organisateur (ROLE-ORG) | Lien Admin (`/admin/<token>`) | Poste local (localhost) uniquement |
| Arbitre (ROLE-ARB) | Lien public + PIN à 6 chiffres | Session de 12 h, 5 tentatives par minute et par IP |
| Joueur / spectateur (ROLE-PUB) | Lien public / QR code | Lecture seule, pré-saisie du score si activée |

La vue publique ne transmet jamais le lien admin, le PIN, le statut de paiement ni le journal d'audit (RG-23).

## Tests

```bash
npm test          # moteurs de tirage, classement, règle des 13 points (unitaires)
node tests/e2e.mjs http://localhost:3000   # concours complet par l'API (serveur démarré)
```

Les tests couvrent notamment : création, inscriptions, homonymes, numérotation continue, clôture avec impairs, tirage Suisse sans doublon, exemptions, mêlée tournante, file des terrains (RG-15), pré-saisie et confirmation, PIN et limitation des tentatives, correction avec recalcul, forfait (0-13), clôture de tour, export CSV (BOM UTF-8) et PDF.

## Structure

```
prisma/schema.prisma        Modèle de données SQLite (DAT §5)
src/lib/engines/            Moteurs purs : Suisse, mêlée, classement, règle des 13 points, terrains
src/lib/service.ts          Règles de gestion (UC-01 à UC-10)
src/lib/auth.ts             Accès localhost, sessions arbitre, limitation des PIN
src/lib/export/             CSV UTF-8 et PDF du palmarès
src/app/api/                Routes API (organisateur, public, arbitre, SSE, QR, exports)
src/app/admin/, src/app/t/  Interfaces organisateur et publique
server.mjs                  Serveur Node : injecte l'IP client pour le contrôle d'accès
data/                       Base SQLite et sauvegardes (créées à l'exécution)
tests/                      Tests unitaires et scénario de bout en bout
```

## Choix d'interprétation à valider

Ces points étaient indéfinis ou ambigus dans les documents ; les valeurs par défaut ont été validées.

- **Entropie** : lien admin de 192 bits, lien public de 128 bits (DAT §4).
- **Mêlée** : contrainte stricte de non-répétition des partenaires, avec repli sur la pénalité minimale (DAT §6.2).
- **Départage** : goal average = pour − contre ; points marqués = total des points pour ; quotient = pour ÷ contre. Ordre : victoires, puis critères configurés, puis dossard.
- **Exempt VICTOIRE_MOYENNE_TOUR** : l'exempt est désigné au tirage, avant que les matchs du tour soient joués. La moyenne utilisée est donc celle du **tour précédent** (7 au Tour 1). L'exempt compte comme partie gagnée.
- **Forfait** : déclaré par l'organisateur en cours de concours ; les matchs ouverts de l'équipe sont soldés 0-13, elle est exclue des tirages suivants et reste au classement.
- **Impairs en mêlée** : le contrôle porte sur N modulo 2 × taille d'équipe (le nombre de joueurs nécessaire à un match), et non sur la seule taille d'équipe mentionnée dans le DSF.
- **Mot de passe Wi-Fi** : généré à la création du concours, affiché dans l'onglet Accès.

## Ajouts au modèle (signalés dans `schema.prisma`)

- `Tournoi.wifiPassword` : mot de passe du QR Wi-Fi, absent des documents.
- `Tournoi.dernierDossard` : compteur continu, pour que les dossards ne soient jamais réattribués (RG-05).
- `Participant.pointsJoues` : colonne « Joués » du classement.
- `Rencontre.rematch` : badge « Rematch » (UC-05 scénario 2a).
- `Rencontre.ordre` : ordre d'entrée dans la file des terrains (RG-15).

## Limites connues

- Les sessions arbitre et les compteurs de PIN sont en mémoire : un redémarrage du serveur demande de ressaisir le PIN.
- Le contrôle « poste local » repose sur l'adresse IP du socket, injectée par `server.mjs`. Lancé avec `next dev` sans ce serveur, il est désactivé hors production.
- Les vérifications de l'interface ont été faites côté serveur (rendu des pages, API, flux SSE). Elles n'ont pas été validées à l'écran sur smartphone en conditions réelles de Wi-Fi.
- Les icônes Lucide prévues au DAT ne sont pas utilisées.
