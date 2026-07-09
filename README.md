# Interpréteur SimpleML en OCaml

Projet OCaml implémentant un petit langage fonctionnel inspiré de ML. Le dépôt contient un lexer, un parser Menhir, un vérificateur de types et un évaluateur.

Le langage manipulé supporte notamment :

- les entiers, booléens et flottants ;
- les fonctions avec annotations de types ;
- les appels de fonctions ;
- les expressions `if then else` ;
- les `let` locaux ;
- les opérateurs arithmétiques, booléens et de comparaison ;
- les opérateurs flottants `+.`, `-.`, `*.`, `/.`.

## Structure

```text
.
└── Projet/
    ├── dune-project
    ├── dune
    ├── eval.ml          # Point d'entrée
    ├── lexer.mll        # Analyse lexicale
    ├── parser.mly       # Analyse syntaxique
    ├── syntax.ml        # AST et affichage
    ├── verif.ml         # Vérification de types
    ├── evaluateur.ml    # Évaluation
    └── Test/
        ├── Bon/         # Programmes attendus comme valides
        └── Mauvais/     # Programmes attendus en erreur
```

Les fichiers générés par Dune sont ignorés par Git via `.gitignore`.

## Prérequis

- OCaml
- Dune
- Menhir

Avec OPAM :

```bash
opam install dune menhir ocamlformat
```

## Compilation

```bash
cd Projet
dune build
```

## Exécution

Lancer un programme SimpleML valide :

```bash
dune exec ./eval.exe -- Test/Bon/test1.sml
```

Exemples de sorties :

```text
Résultat: 7
```

```bash
dune exec ./eval.exe -- Test/Bon/test3.sml
```

```text
Résultat: 17
```

Exemple avec flottants :

```bash
dune exec ./eval.exe -- Test/Bon/jeu_de_test_2.sml
```

```text
Résultat: 25.
```

Les fichiers dans `Test/Mauvais/` sont utiles pour vérifier que le typage rejette bien les programmes invalides. Par exemple :

```bash
dune exec ./eval.exe -- Test/Mauvais/test1.sml
```

doit échouer avec une erreur de typage.

## Notes

Le projet vise surtout à rendre visibles les étapes classiques d'un mini-interpréteur : lexing, parsing, construction d'AST, vérification de types puis évaluation.
