# Cadrage — socle Mivaplenu

Source : cahier des charges fonctionnel LACS CONNECT / MIVAPLENU, décembre 2026.

## Stack retenue

Le cahier recommande Next.js, Prisma et PostgreSQL. Le démarrage demandé est **Flutter** (Android, iOS, web) et **Spring Boot** avec **PostgreSQL**.

- L’API est la source de vérité : contrôles d’accès, validation et confirmation de paiement (quand il existera) restent côté serveur.
- Flutter couvre le mobile et un client web. Les fonctions reportées du cahier (messagerie temps réel, livraison, panier, IA, géolocalisation live) restent hors de cette version.
- Le français est la seule langue de l’interface.

## Ce que cette livraison contient

Phase 1 du cahier :

- comptes, mot de passe haché (BCrypt), jeton d’accès et jeton de rafraîchissement stocké seulement sous forme d’empreinte ;
- six rôles : artisan, maître artisan, apprenti, client, entreprise / organisation, administrateur ;
- statuts : en attente, actif, suspendu, refusé ;
- client et apprenti actifs dès l’inscription ; artisan, maître artisan et organisation en attente de validation ;
- journal d’audit des inscriptions, connexions, échecs de connexion et déconnexions ;
- page d’accueil publique : postes, actualités et événements publiés ;
- limitation simple des tentatives de connexion et des appels d’authentification.

## Hors de cette livraison

Volontairement absents, et non présentés comme disponibles dans l’application : boutiques, produits, devis, candidatures, abonnements, paiements, publicités, signalements, messagerie, avis, livraison, stocks, panier. Les postes, actualités et événements existent dès qu’ils sont publiés ; le parcours complet d’une candidature viendra ensuite.

## Décisions provisoires

À valider par le porteur du projet.

| Sujet | Décision provisoire | Pourquoi c’est ouvert |
| --- | --- | --- |
| Orthographe Ewé | Interface : Mivaplenu | Le cahier demande une validation linguistique. |
| Un compte | Un seul rôle | Le cahier sépare six espaces. Cumuler artisan et maître artisan n’est pas tranché. |
| Identifiant | Téléphone togolais obligatoire, e-mail facultatif | Beaucoup d’acteurs locaux n’ont pas d’e-mail. |
| Ouverture du compte | Client et apprenti actifs ; profils professionnels en attente | Le cahier demande la validation des profils professionnels, pas celle de chaque client. |
| Pass Apprenti | Pas encore modélisé | Le chapitre 2 parle d’un seul Pass Apprenti ; le chapitre 5 en tarif deux (1 000 et 2 000 FCFA). |
| Formules payantes | Non codées | Les avantages de chaque formule et le fournisseur de paiement au Togo ne sont pas choisis. Aucun paiement n’est simulé. |
| Période de grâce | Non appliquée | Trois jours ont été évoqués, sans décision. |
| Communes | Aného et Glidji seulement | La liste officielle de Lacs 1 à Lacs 4 reste à fournir. |
| Pièces justificatives | Non demandées à l’inscription | Les règles de validation par profil ne sont pas fixées. |
| Conservation des données | Pas de purge automatique | La politique togolaise applicable reste à écrire. |

## Arborescence

```
backend/     API Spring Boot (Java 21)
mobile/      Application Flutter
docs/        Cadrage
docker-compose.yml
```

Côté API, un paquet par sujet : `user`, `security`, `admin`, `audit`, `reference`. Côté Flutter, `features/auth` et `features/home`. Les modules marketplace et opportunités s’ajouteront à côté, sans regrouper la logique dans un seul fichier.

## Schéma actuel

`users`, `refresh_tokens`, `audit_logs`, `communes`.

Les tables du cahier (profils, boutique, produit, opportunité, candidature, devis, abonnement, paiement, publicité, notification, signalement) viendront avec leur module, chacune dans sa migration.

Règles déjà posées :

- un téléphone unique, un e-mail unique s’il est renseigné ;
- suppression d’un compte : ses jetons partent avec lui, l’audit conserve la ligne avec acteur vide ;
- l’expiration d’un futur abonnement ne devra pas supprimer ces lignes.

## Permissions visées pour le MVP

| Action | Client | Apprenti | Artisan | Maître artisan | Organisation | Admin |
| --- | --- | --- | --- | --- | --- | --- |
| Inscription et connexion | oui | oui | oui | oui | oui | compte initial |
| Lire son propre compte | oui | oui | oui | oui | oui | oui |
| Lister les utilisateurs | non | non | non | non | non | oui |
| Annuaire public | lecture | lecture | lecture | lecture | lecture | lecture |
| Boutique et produits | non | non | les siens | non | non | modération |
| Demande de devis | créer | non | recevoir les siennes | non | créer | lecture |
| Demande d’apprentissage | non | créer | non | recevoir | non | modération |
| Opportunités | lire | candidater | non | publier un apprentissage | publier | modération |
| Abonnement et publicité | le sien | le sien | le sien | le sien | le sien | gérer |
| Journal d’audit | non | non | non | non | non | lecture |

Seul le bloc compte / administration minimale est en place. Le reste de la matrice sera appliqué au moment où chaque module sera écrit, toujours contrôlé par le serveur.

## Prochaine étape

Phase 2 du cahier : profils professionnels, annuaire par métier et commune, fiches, puis demandes de contact. Les paiements n’entrent qu’une fois le fournisseur choisi.
