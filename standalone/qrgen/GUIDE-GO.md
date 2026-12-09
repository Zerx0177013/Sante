# Écrire du Go quand on vient de Java

Guide de référence, des bases jusqu'à la concurrence, avec à chaque étape l'équivalent Java.
Versions : Go 1.22 et plus (ton projet utilise Go 1.26).

---

## Sommaire

1. [Philosophie : ce qui change vraiment](#1-philosophie--ce-qui-change-vraiment)
2. [Outils et structure d'un projet](#2-outils-et-structure-dun-projet)
3. [Premier programme](#3-premier-programme)
4. [Variables et constantes](#4-variables-et-constantes)
5. [Tous les types de base](#5-tous-les-types-de-base)
6. [Valeur zéro et `nil`](#6-valeur-zéro-et-nil)
7. [Conversions de types](#7-conversions-de-types)
8. [Chaînes de caractères](#8-chaînes-de-caractères)
9. [Conditions : `if` et `switch`](#9-conditions--if-et-switch)
10. [Boucles : un seul mot-clé, `for`](#10-boucles--un-seul-mot-clé-for)
11. [Fonctions](#11-fonctions)
12. [Tableaux, slices et maps](#12-tableaux-slices-et-maps)
13. [Structs : les « classes » de Go](#13-structs--les-classes-de-go)
14. [Pointeurs](#14-pointeurs)
15. [Méthodes](#15-méthodes)
16. [Interfaces](#16-interfaces)
17. [Composition au lieu de l'héritage](#17-composition-au-lieu-de-lhéritage)
18. [Énumérations avec `iota`](#18-énumérations-avec-iota)
19. [Génériques](#19-génériques)
20. [Gestion des erreurs](#20-gestion-des-erreurs)
21. [`defer`, `panic`, `recover`](#21-defer-panic-recover)
22. [Packages, visibilité et modules](#22-packages-visibilité-et-modules)
23. [Concurrence : goroutines et channels](#23-concurrence--goroutines-et-channels)
24. [JSON](#24-json)
25. [Tests](#25-tests)
26. [Tableau récapitulatif Go / Java](#26-tableau-récapitulatif-go--java)
27. [Pièges classiques](#27-pièges-classiques)
28. [Ressources](#28-ressources)

---

## 1. Philosophie : ce qui change vraiment

| | Java | Go |
|---|---|---|
| Paradigme | Orienté objet (classes, héritage) | Impératif, avec structs, méthodes et interfaces. **Pas de classes, pas d'héritage.** |
| Exécution | Bytecode sur la JVM | Binaire natif autonome, sans runtime à installer |
| Démarrage | Lent (chargement de la JVM) | Instantané |
| Erreurs | Exceptions (`try`/`catch`) | Valeurs de retour (`error`) |
| Interfaces | Implémentées explicitement (`implements`) | Implémentées **implicitement** |
| Concurrence | Threads, `ExecutorService` | Goroutines et channels, intégrés au langage |
| Style | Plusieurs styles possibles | Un seul, imposé par `go fmt` |
| Mots-clés | Environ 50 | 25 |

L'idée centrale de Go : **peu de fonctionnalités, mais faciles à combiner**. Il y a souvent une seule bonne façon de faire.

---

## 2. Outils et structure d'un projet

### Commandes essentielles

| Commande | Rôle | Équivalent Java / Maven |
|---|---|---|
| `go mod init nom` | Crée `go.mod` | Créer le `pom.xml` |
| `go run .` | Compile et exécute | `mvn compile exec:java` |
| `go build -o app .` | Produit un binaire | `mvn package` |
| `go get github.com/x/y` | Ajoute une dépendance | Ajouter une `<dependency>` |
| `go mod tidy` | Nettoie les dépendances inutilisées | (pas d'équivalent direct) |
| `go fmt ./...` | Formate le code | Formatter de l'IDE, mais ici obligatoire et unique |
| `go vet ./...` | Détecte des erreurs probables | SpotBugs / analyse statique |
| `go test ./...` | Lance les tests | `mvn test` |
| `go doc fmt.Println` | Affiche la documentation | Javadoc |

`./...` signifie « ce dossier et tous ses sous-dossiers ».

### Structure d'un projet

```
qrgen/
├── go.mod          ← nom du module, version de Go, dépendances
├── go.sum          ← empreintes des dépendances (à committer)
├── main.go         ← package main, fonction main()
└── api/
    └── client.go   ← package api
```

Contrairement à Java :
- **un dossier = un package**. Tous les fichiers `.go` d'un même dossier partagent le même package ;
- le nom de fichier n'a pas d'importance : il n'y a pas de règle « une classe publique par fichier ».

### Éditeur

VS Code avec l'extension **Go** (de l'équipe Go chez Google). Elle installe `gopls` (autocomplétion, navigation), formate et ajoute les imports à chaque enregistrement.

---

## 3. Premier programme

**Go**
```go
package main

import "fmt"

func main() {
    fmt.Println("Bonjour")
}
```

**Java**
```java
public class Main {
    public static void main(String[] args) {
        System.out.println("Bonjour");
    }
}
```

Différences :
- pas de classe englobante : `main` est une fonction du package `main` ;
- pas de point-virgule : le compilateur les ajoute lui-même ;
- l'accolade ouvrante doit être **sur la même ligne** (sinon erreur de compilation) ;
- les arguments de la ligne de commande sont dans `os.Args`, pas en paramètre de `main`.

Plusieurs imports s'écrivent en bloc :
```go
import (
    "fmt"
    "os"
    "strings"
)
```

---

## 4. Variables et constantes

### Déclaration

```go
var a int = 10        // forme complète
var b = 10            // type déduit
var c int             // valeur zéro : 0
d := 10               // déclaration courte (seulement dans une fonction)

var x, y = 1, 2       // plusieurs à la fois
nom, age := "Rakoto", 25

var (                 // bloc
    hote = "localhost"
    port = 8080
)
```

| Go | Java |
|---|---|
| `var a int = 10` | `int a = 10;` |
| `d := 10` | `var d = 10;` (Java 10+) |
| `var c int` → vaut `0` | `int c;` → variable locale non initialisée, erreur si on la lit |

Règles :
- `:=` **déclare** une nouvelle variable, `=` **affecte** une variable existante ;
- **une variable locale déclarée mais jamais utilisée empêche la compilation** ;
- le type s'écrit **après** le nom (`age int`), au contraire de Java.

### Constantes

```go
const Pi = 3.14159
const (
    TailleQR   = 300
    Extension  = ".jpeg"
)
```

Équivalent Java : `static final`. En Go, une constante doit être connue **à la compilation** : pas de `const t = time.Now()`.

Une constante sans type (`const n = 10`) s'adapte au contexte : on peut l'utiliser comme `int`, `float64`, etc.

---

## 5. Tous les types de base

### Booléen

| Go | Java | Valeur zéro |
|---|---|---|
| `bool` | `boolean` | `false` |

Pas de conversion automatique : `if 1 { }` ne compile pas, comme en Java.

### Entiers

| Go | Taille | Java |
|---|---|---|
| `int8` | 8 bits signé | `byte` |
| `int16` | 16 bits signé | `short` |
| `int32` | 32 bits signé | `int` |
| `int64` | 64 bits signé | `long` |
| `int` | 64 bits sur machine 64 bits | (pas d'équivalent exact, utilisé comme `int`/`long`) |
| `uint8`, `uint16`, `uint32`, `uint64`, `uint` | non signés | **n'existent pas** en Java |
| `byte` | alias de `uint8` | `byte` (mais signé en Java) |
| `rune` | alias de `int32`, un caractère Unicode | `int` (code point) |
| `uintptr` | adresse mémoire | (bas niveau, à ignorer) |

**Utilise `int` par défaut.** Les autres tailles servent pour des formats binaires ou des contraintes mémoire.

```go
var n int = 42
var octet byte = 255
var grand int64 = 9_000_000_000   // séparateurs _ autorisés, comme en Java
hex := 0xFF
bin := 0b1010
oct := 0o755                      // utile pour les permissions de fichiers
```

### Flottants et complexes

| Go | Java |
|---|---|
| `float32` | `float` |
| `float64` | `double` (**type par défaut** : `x := 1.5` donne un `float64`) |
| `complex64`, `complex128` | n'existent pas |

### Chaînes et caractères

| Go | Java |
|---|---|
| `string` (immuable, en UTF-8) | `String` |
| `rune` : `'é'` | `char` : `'é'` |
| `byte` | `byte` |

Voir la [section 8](#8-chaînes-de-caractères).

### Pas de types « wrapper »

Java distingue `int` et `Integer` (autoboxing, `null` possible). **Go n'a qu'un seul `int`.** Pour exprimer « absent », on utilise un pointeur (`*int`) ou un second retour booléen (voir les maps).

### Types composites (détaillés plus loin)

| Go | Java |
|---|---|
| `[5]int` (tableau, taille fixe) | `int[]` |
| `[]int` (slice, taille variable) | `ArrayList<Integer>` |
| `map[string]int` | `HashMap<String, Integer>` |
| `struct` | classe (seulement les champs) |
| `*T` (pointeur) | référence d'objet |
| `interface` | `interface` |
| `func(int) int` | interface fonctionnelle (`Function<Integer,Integer>`) |
| `chan int` | `BlockingQueue<Integer>` (environ) |

### Définir son propre type

```go
type Celsius float64          // nouveau type distinct de float64
type IDPatient int

var t Celsius = 36.6
var f float64 = t             // ERREUR : types différents
var f float64 = float64(t)    // OK avec conversion explicite

type Octets = []byte          // alias (avec =) : exactement le même type
```

---

## 6. Valeur zéro et `nil`

**Toute variable a toujours une valeur.** Sans initialisation, elle prend la valeur zéro de son type :

| Type | Valeur zéro |
|---|---|
| nombres | `0` |
| `bool` | `false` |
| `string` | `""` (**pas `nil`**) |
| struct | struct dont chaque champ vaut sa valeur zéro |
| pointeur, slice, map, channel, fonction, interface | `nil` |

`nil` correspond à `null`, mais **seulement** pour les types de la dernière ligne.

```go
var s string
if s == nil { }   // ERREUR de compilation
if s == "" { }    // OK

var liste []int   // nil
len(liste)        // 0, pas de crash
for range liste {} // aucune itération, pas de crash
liste = append(liste, 1) // fonctionne

var m map[string]int // nil
v := m["x"]          // lecture OK : 0
m["x"] = 1           // PANIC : écriture dans une map nil

var p *Patient       // nil
p.Nom                // PANIC (équivalent de NullPointerException)
```

Conseil : concevoir ses structs pour que **leur valeur zéro soit utilisable** (comme `sync.Mutex` ou `bytes.Buffer`, prêts sans constructeur).

---

## 7. Conversions de types

**Go ne fait aucune conversion implicite**, même entre `int` et `int64`.

```go
var a int = 10
var b int64 = a           // ERREUR
var b int64 = int64(a)    // OK
var f float64 = float64(a)
var i int = int(3.99)     // 3 (troncature)
```

| Conversion | Go | Java |
|---|---|---|
| int → float | `float64(n)` | automatique |
| int → string | `strconv.Itoa(n)` ou `fmt.Sprint(n)` | `String.valueOf(n)` |
| string → int | `n, err := strconv.Atoi(s)` | `Integer.parseInt(s)` (lance une exception) |
| string → float | `strconv.ParseFloat(s, 64)` | `Double.parseDouble(s)` |
| string → bool | `strconv.ParseBool(s)` | `Boolean.parseBoolean(s)` |
| string ↔ []byte | `[]byte(s)`, `string(b)` | `s.getBytes()`, `new String(b)` |

**Piège :** `string(65)` donne `"A"` (le caractère de code 65), **pas** `"65"`. Utilise `strconv.Itoa(65)`. `go vet` le signale.

---

## 8. Chaînes de caractères

```go
s := "Bonjour"
brut := `C:\chemin\sans\échappement
sur plusieurs lignes`          // chaîne brute (comme les text blocks Java """)

len(s)          // nombre d'OCTETS (pas de caractères !)
s[0]            // un byte, pas un caractère
s[1:4]          // sous-chaîne "onj" (indices en octets)
s + " Rakoto"   // concaténation
s == "Bonjour"  // comparaison par valeur (pas de .equals())
```

En UTF-8, `"é"` occupe 2 octets. Pour compter les caractères :
```go
utf8.RuneCountInString("été")   // 3
len("été")                      // 5

for i, r := range "été" {       // r est une rune (caractère)
    fmt.Println(i, string(r))
}
```

### Package `strings`

| Go | Java |
|---|---|
| `strings.Contains(s, "x")` | `s.contains("x")` |
| `strings.HasPrefix(s, "x")` | `s.startsWith("x")` |
| `strings.HasSuffix(s, "x")` | `s.endsWith("x")` |
| `strings.Index(s, "x")` | `s.indexOf("x")` |
| `strings.ToUpper(s)` | `s.toUpperCase()` |
| `strings.TrimSpace(s)` | `s.trim()` |
| `strings.Split(s, ",")` | `s.split(",")` (pas de regex en Go) |
| `strings.Join(liste, ",")` | `String.join(",", liste)` |
| `strings.ReplaceAll(s, "a", "b")` | `s.replace("a", "b")` |
| `strings.Repeat(s, 3)` | `s.repeat(3)` |
| `strings.EqualFold(a, b)` | `a.equalsIgnoreCase(b)` |

Ce sont des **fonctions** du package `strings`, pas des méthodes de `string`.

### Construire une chaîne

```go
var sb strings.Builder        // équivalent de StringBuilder
sb.WriteString("a")
sb.WriteString("b")
resultat := sb.String()
```

### Formatage avec `fmt`

```go
fmt.Println("a", 1, true)            // a 1 true (espaces + retour à la ligne)
fmt.Printf("%d-qrcode.jpeg\n", 7)    // équivalent de System.out.printf
s := fmt.Sprintf("%s a %d ans", nom, age)  // équivalent de String.format
err := fmt.Errorf("patient %d introuvable", id)
```

| Verbe | Sens |
|---|---|
| `%d` | entier |
| `%f`, `%.2f` | flottant |
| `%s` | chaîne |
| `%q` | chaîne entre guillemets |
| `%t` | booléen |
| `%v` | valeur par défaut, n'importe quel type |
| `%+v` | struct avec les noms des champs |
| `%#v` | syntaxe Go de la valeur |
| `%T` | type de la valeur |
| `%x` | hexadécimal |
| `%p` | adresse d'un pointeur |

`%+v` remplace le `toString()` généré par l'IDE pendant le débogage.

---

## 9. Conditions : `if` et `switch`

### `if`

```go
if age >= 18 {
    fmt.Println("majeur")
} else if age > 0 {
    fmt.Println("mineur")
} else {
    fmt.Println("invalide")
}
```

- Pas de parenthèses autour de la condition, accolades **obligatoires**.
- Pas d'opérateur ternaire `? :` : on écrit un `if`.

**`if` avec initialisation** (très courant) :
```go
if err := sauvegarder(p); err != nil {
    return err
}
// err n'existe plus ici

if _, err := os.Stat(chemin); err == nil {
    fmt.Println("le fichier existe")
}
```

### `switch`

```go
switch role {
case "Medecin":
    fmt.Println("accès complet")
case "Patient", "Visiteur":          // plusieurs valeurs
    fmt.Println("accès limité")
default:
    fmt.Println("inconnu")
}
```

Différences avec Java :
- **pas de `break`** : un `case` ne « tombe » pas dans le suivant ;
- pour forcer le passage au `case` suivant : `fallthrough` (rarement utilisé) ;
- les valeurs peuvent être de n'importe quel type, et même des expressions.

**`switch` sans valeur**, pour remplacer une suite de `if/else` :
```go
switch {
case note >= 16:
    mention = "Très bien"
case note >= 14:
    mention = "Bien"
default:
    mention = "Passable"
}
```

---

## 10. Boucles : un seul mot-clé, `for`

Go n'a **ni `while` ni `do-while`**. `for` couvre tous les cas.

| Java | Go |
|---|---|
| `for (int i = 0; i < 10; i++)` | `for i := 0; i < 10; i++ { }` |
| `for (int i = 0; i < 10; i++)` | `for i := range 10 { }` (Go 1.22+) |
| `while (cond)` | `for cond { }` |
| `while (true)` | `for { }` |
| `for (Patient p : liste)` | `for _, p := range liste { }` |
| `for (int i = 0; i < liste.size(); i++)` | `for i := range liste { }` |
| `map.forEach((k, v) -> ...)` | `for k, v := range m { }` |
| `do { } while (cond);` | `for { ...; if !cond { break } }` |

```go
// range sur un slice : index et valeur
for i, p := range patients {
    fmt.Println(i, p.Nom)
}
for _, p := range patients { }    // seulement la valeur
for i := range patients { }       // seulement l'index

// range sur une map (ordre ALÉATOIRE, à chaque exécution)
for cle, valeur := range ages { }

// range sur une chaîne : par caractère (rune)
for i, r := range "été" { }

// boucle infinie avec sortie
for {
    if fini() {
        break
    }
}
```

`break` et `continue` fonctionnent comme en Java, y compris avec des étiquettes :
```go
externe:
for _, ligne := range grille {
    for _, cellule := range ligne {
        if cellule == 0 {
            continue externe
        }
    }
}
```

**Attention :** dans `for _, p := range patients`, `p` est une **copie**. La modifier ne change pas le slice. Pour modifier : `patients[i].Nom = "x"`.

---

## 11. Fonctions

### Déclaration

```go
func additionner(a int, b int) int {
    return a + b
}

func additionner(a, b int) int {   // paramètres du même type regroupés
    return a + b
}
```

Pas de surcharge (*overloading*) : deux fonctions ne peuvent pas avoir le même nom. Pas de valeurs par défaut pour les paramètres non plus.

### Plusieurs valeurs de retour

C'est la base de la gestion des erreurs :
```go
func diviser(a, b float64) (float64, error) {
    if b == 0 {
        return 0, errors.New("division par zéro")
    }
    return a / b, nil
}

resultat, err := diviser(10, 2)
_, err = diviser(1, 0)            // ignorer une valeur avec _
```

En Java, il faudrait créer une classe ou un `record` pour renvoyer deux valeurs.

### Retours nommés

```go
func minMax(liste []int) (min, max int) {
    min, max = liste[0], liste[0]
    for _, v := range liste {
        if v < min { min = v }
        if v > max { max = v }
    }
    return   // renvoie min et max
}
```
À réserver aux fonctions courtes : le `return` nu nuit à la lisibilité.

### Paramètres variadiques

```go
func somme(nombres ...int) int {   // équivalent de int... en Java
    total := 0
    for _, n := range nombres {
        total += n
    }
    return total
}

somme(1, 2, 3)
liste := []int{1, 2, 3}
somme(liste...)   // déplier un slice
```

### Fonctions comme valeurs et closures

```go
carre := func(x int) int { return x * x }   // équivalent d'une lambda
fmt.Println(carre(4))

func appliquer(liste []int, f func(int) int) []int {
    res := make([]int, len(liste))
    for i, v := range liste {
        res[i] = f(v)
    }
    return res
}
appliquer([]int{1, 2}, carre)

// closure : capture une variable et peut la MODIFIER
// (en Java, une lambda ne peut capturer que des variables effectivement final)
compteur := 0
incrementer := func() { compteur++ }
incrementer()
fmt.Println(compteur)   // 1
```

### Passage par valeur

**Tout est passé par valeur (copie)** en Go, y compris les structs. Pour qu'une fonction modifie son argument, on lui passe un pointeur (voir la [section 14](#14-pointeurs)).

Les slices, maps et channels contiennent en interne un pointeur vers leurs données : les passer copie seulement ce petit en-tête, et la fonction peut modifier leurs éléments.

---

## 12. Tableaux, slices et maps

### Tableaux : taille fixe, rarement utilisés directement

```go
var notes [3]int              // [0 0 0]
jours := [7]string{"lun", "mar", "mer", "jeu", "ven", "sam", "dim"}
auto := [...]int{1, 2, 3}     // taille déduite : [3]int
len(jours)                    // 7
```
La taille fait **partie du type** : `[3]int` et `[4]int` sont deux types différents. Un tableau est copié entièrement à l'affectation.

### Slices : la « liste » de Go

```go
var vide []int                      // nil, len 0
nombres := []int{1, 2, 3}           // littéral
prepare := make([]int, 0, 100)      // longueur 0, capacité 100 (pré-allocation)
zeros := make([]int, 5)             // [0 0 0 0 0]

nombres = append(nombres, 4)        // TOUJOURS réaffecter le résultat
nombres = append(nombres, 5, 6)
nombres = append(nombres, autre...) // concaténer deux slices

len(nombres)                        // longueur
cap(nombres)                        // capacité réservée
nombres[0]                          // accès (panic si hors limites)
nombres[1:3]                        // sous-slice [début, fin[
nombres[:2]                         // du début à 2 exclu
nombres[2:]                         // de 2 à la fin
```

| `ArrayList` Java | Slice Go |
|---|---|
| `new ArrayList<>()` | `[]int{}` ou `var s []int` |
| `list.add(x)` | `s = append(s, x)` |
| `list.get(i)` | `s[i]` |
| `list.set(i, x)` | `s[i] = x` |
| `list.size()` | `len(s)` |
| `list.subList(a, b)` | `s[a:b]` (partage la mémoire !) |
| `list.contains(x)` | `slices.Contains(s, x)` |
| `list.indexOf(x)` | `slices.Index(s, x)` |
| `Collections.sort(list)` | `slices.Sort(s)` |
| `list.remove(i)` | `s = slices.Delete(s, i, i+1)` |
| `list.isEmpty()` | `len(s) == 0` |
| `new ArrayList<>(list)` | `slices.Clone(s)` |
| `list.equals(autre)` | `slices.Equal(s, autre)` (`==` ne compile pas) |

**Piège du sous-slice :** `s[1:3]` ne copie rien. Il pointe vers le même tableau sous-jacent, donc modifier le sous-slice modifie l'original. Utilise `slices.Clone` pour une copie indépendante.

Tri avec un critère personnalisé :
```go
slices.SortFunc(patients, func(a, b Patient) int {
    return strings.Compare(a.Nom, b.Nom)   // équivalent d'un Comparator
})
```

### Maps

```go
ages := map[string]int{
    "Rakoto": 30,
    "Rasoa":  25,     // virgule finale obligatoire en multi-ligne
}
vide := make(map[string]int)   // map prête à l'emploi
var nulle map[string]int       // nil : lecture OK, écriture = panic

ages["Rabe"] = 40              // ajouter / modifier
age := ages["Rakoto"]          // lire (0 si absent)
delete(ages, "Rabe")           // supprimer
len(ages)                      // taille

// tester la présence : la forme "virgule ok"
if age, ok := ages["Inconnu"]; ok {
    fmt.Println("trouvé :", age)
} else {
    fmt.Println("absent")
}
```

| `HashMap` Java | Map Go |
|---|---|
| `new HashMap<>()` | `make(map[K]V)` ou `map[K]V{}` |
| `map.put(k, v)` | `m[k] = v` |
| `map.get(k)` (`null` si absent) | `m[k]` (valeur zéro si absent) |
| `map.containsKey(k)` | `_, ok := m[k]` |
| `map.remove(k)` | `delete(m, k)` |
| `map.size()` | `len(m)` |
| `map.keySet()` | `maps.Keys(m)` (itérateur) ou boucle `for k := range m` |
| `HashSet<String>` | `map[string]bool` ou `map[string]struct{}` |

L'ordre d'itération d'une map est **volontairement aléatoire**. Pour un ordre stable, trie les clés.

---

## 13. Structs : les « classes » de Go

Un struct regroupe des champs. Il n'y a **ni constructeur, ni héritage, ni `this`**.

**Go**
```go
type Patient struct {
    ID            int
    Nom           string
    Email         string
    DateNaissance time.Time
    telephone     string        // minuscule = privé au package
}
```

**Java**
```java
public class Patient {
    private Integer id;
    private String nom;
    private String email;
    private LocalDate dateNaissance;
    private String telephone;
    // + constructeurs, getters, setters...
}
```

### Créer une instance

```go
p1 := Patient{ID: 2, Nom: "Rakoto"}   // les autres champs ont leur valeur zéro
p2 := Patient{}                       // tout à zéro
var p3 Patient                        // pareil
p4 := &Patient{ID: 4}                 // pointeur vers un nouveau Patient (le plus fréquent)
p5 := new(Patient)                    // pointeur vers un Patient vide (rare)

p1.Nom = "Rakoto Jean"                // accès direct, pas de getter/setter
fmt.Printf("%+v\n", p1)               // {ID:2 Nom:Rakoto Jean Email: ...}
```

### « Constructeur » : une fonction `NewXxx`

Par convention, quand une initialisation est nécessaire :
```go
func NewPatient(nom, email string) (*Patient, error) {
    if nom == "" {
        return nil, errors.New("le nom est obligatoire")
    }
    return &Patient{Nom: nom, Email: strings.ToLower(email)}, nil
}

p, err := NewPatient("Rakoto", "RAKOTO@mail.mg")
```

### Getters et setters

Par défaut, on **expose directement les champs** en majuscule. On écrit une méthode seulement s'il y a une logique (validation, calcul). Si on écrit un getter, il ne prend pas de préfixe `Get` : `p.Telephone()`, pas `p.GetTelephone()`.

### Comparaison

```go
a := Patient{ID: 1}
b := Patient{ID: 1}
a == b   // true : comparaison champ par champ (si tous les champs sont comparables)
```
Pas besoin de redéfinir `equals()`. Un struct qui contient un slice ou une map n'est pas comparable avec `==`.

### Struct anonyme

Pratique pour un usage unique (tests, JSON ponctuel) :
```go
config := struct {
    Hote string
    Port int
}{"localhost", 8080}
```

---

## 14. Pointeurs

En Java, toute variable d'objet est implicitement une référence. En Go, **c'est explicite** :

| Syntaxe | Sens |
|---|---|
| `*T` | type « pointeur vers T » |
| `&x` | adresse de `x` |
| `*p` | valeur pointée par `p` |

```go
x := 10
p := &x        // p est de type *int
*p = 20        // modifie x
fmt.Println(x) // 20
```

### Pourquoi c'est important : copie ou partage

```go
func renommerCopie(p Patient) {
    p.Nom = "X"        // modifie une COPIE : l'appelant ne voit rien
}

func renommer(p *Patient) {
    p.Nom = "X"        // modifie l'original (Go déréférence automatiquement, pas besoin de (*p).Nom)
}

pat := Patient{Nom: "Rakoto"}
renommerCopie(pat)  // pat.Nom vaut toujours "Rakoto"
renommer(&pat)      // pat.Nom vaut "X"
```

Équivalence avec Java :
- `Patient` en Go se comporte comme un `record` Java copié à chaque passage ;
- `*Patient` en Go se comporte comme une référence d'objet Java normale.

Quand utiliser un pointeur :
- la fonction doit **modifier** la valeur ;
- le struct est **gros** et on veut éviter la copie ;
- on veut exprimer « absent » avec `nil`.

Il n'y a **pas d'arithmétique de pointeurs** (contrairement au C) et la mémoire est gérée par un ramasse-miettes, comme en Java. Retourner `&variableLocale` depuis une fonction est parfaitement sûr.

---

## 15. Méthodes

Une méthode est une fonction attachée à un type grâce à un **receveur**, écrit entre `func` et le nom :

```go
type Rectangle struct {
    Largeur, Hauteur float64
}

// receveur par valeur : travaille sur une copie (lecture seule)
func (r Rectangle) Aire() float64 {
    return r.Largeur * r.Hauteur
}

// receveur pointeur : peut modifier l'instance
func (r *Rectangle) Agrandir(facteur float64) {
    r.Largeur *= facteur
    r.Hauteur *= facteur
}

rect := Rectangle{Largeur: 2, Hauteur: 3}
rect.Aire()          // 6
rect.Agrandir(2)     // Go prend &rect automatiquement
```

| Java | Go |
|---|---|
| Méthode déclarée dans la classe | Méthode déclarée n'importe où dans le même package |
| `this` implicite | receveur nommé explicitement (`r`, une ou deux lettres) |
| Toujours sur la référence | au choix : valeur ou pointeur |
| `static` | une simple fonction du package |

Règle pratique : **si une des méthodes du type prend un receveur pointeur, mets-les toutes en pointeur** pour rester cohérent.

On peut ajouter des méthodes à n'importe quel type défini dans son package, pas seulement aux structs :
```go
type Celsius float64

func (c Celsius) EnFahrenheit() float64 {
    return float64(c)*9/5 + 32
}
```

### Équivalent de `toString()`

Implémenter la méthode `String()` ; `fmt` l'utilise automatiquement :
```go
func (p Patient) String() string {
    return fmt.Sprintf("Patient #%d (%s)", p.ID, p.Nom)
}

fmt.Println(p)   // Patient #2 (Rakoto)
```

---

## 16. Interfaces

### Implémentation implicite

**Java** : la classe déclare ce qu'elle implémente.
```java
interface Forme { double aire(); }
class Cercle implements Forme { public double aire() { ... } }
```

**Go** : un type implémente une interface **dès qu'il possède ses méthodes**. Pas de mot-clé `implements`.
```go
type Forme interface {
    Aire() float64
}

type Cercle struct{ Rayon float64 }

func (c Cercle) Aire() float64 { return math.Pi * c.Rayon * c.Rayon }

// Cercle et Rectangle sont des Forme, sans l'avoir déclaré
formes := []Forme{Cercle{Rayon: 1}, Rectangle{Largeur: 2, Hauteur: 3}}
for _, f := range formes {
    fmt.Println(f.Aire())
}
```

Conséquence : on peut définir une interface **après coup**, pour des types qu'on n'a pas écrits (y compris ceux de la bibliothèque standard).

### Conventions

- Interfaces **petites** : une à trois méthodes.
- Une interface à une méthode se nomme avec le suffixe `-er` : `Reader`, `Writer`, `Stringer`.
- L'interface est définie **par celui qui l'utilise**, pas par celui qui l'implémente.

Les plus importantes de la bibliothèque standard :
```go
type Reader interface { Read(p []byte) (n int, err error) }   // io.Reader
type Writer interface { Write(p []byte) (n int, err error) }  // io.Writer
type Stringer interface { String() string }                    // fmt.Stringer
type error interface { Error() string }                        // type intégré
```

Un fichier, une réponse HTTP, un buffer mémoire sont tous des `io.Reader` : une fonction qui prend un `io.Reader` fonctionne avec tous.

### Interface vide : `any`

```go
var x any = 42        // any est un alias de interface{}
x = "texte"           // peut contenir n'importe quoi, comme Object en Java
```

### Assertion de type et type switch

L'équivalent de `instanceof` et du cast :
```go
var f Forme = Cercle{Rayon: 2}

c := f.(Cercle)              // panic si f n'est pas un Cercle
c, ok := f.(Cercle)          // forme sûre : ok vaut false si ce n'en est pas un

switch v := f.(type) {       // équivalent du pattern matching de Java 21
case Cercle:
    fmt.Println("cercle de rayon", v.Rayon)
case Rectangle:
    fmt.Println("rectangle", v.Largeur, "x", v.Hauteur)
default:
    fmt.Println("autre forme")
}
```

### Vérifier qu'un type implémente une interface

Puisque c'est implicite, on peut demander au compilateur de vérifier :
```go
var _ Forme = Cercle{}   // ne compile pas si Cercle n'a pas Aire()
```

---

## 17. Composition au lieu de l'héritage

Go n'a **pas d'héritage**. On compose les types en **intégrant** un struct dans un autre (*embedding*) :

```go
type Personne struct {
    Nom   string
    Email string
}

func (p Personne) Contact() string {
    return p.Nom + " <" + p.Email + ">"
}

type Medecin struct {
    Personne              // intégré : pas de nom de champ
    Specialite string
}

m := Medecin{
    Personne:   Personne{Nom: "Rabe", Email: "rabe@mail.mg"},
    Specialite: "Cardiologie",
}

m.Nom          // accès direct au champ de Personne (« promu »)
m.Contact()    // méthode promue
m.Personne.Nom // forme explicite, également valide
```

| Héritage Java | Intégration Go |
|---|---|
| `class Medecin extends Personne` | `type Medecin struct { Personne; ... }` |
| `super.contact()` | `m.Personne.Contact()` |
| Redéfinition (`@Override`) | Définir `Contact()` sur `Medecin` masque celle de `Personne` |
| Un `Medecin` **est une** `Personne` | Un `Medecin` **contient une** `Personne` |
| Polymorphisme par la classe parente | Polymorphisme **uniquement par les interfaces** |

**Différence fondamentale :** une fonction qui attend une `Personne` n'accepte **pas** un `Medecin`. Pour le polymorphisme, on passe par une interface :
```go
type Contactable interface {
    Contact() string
}
// Personne et Medecin (via la méthode promue) sont tous deux des Contactable
```

On peut aussi intégrer des interfaces dans des interfaces :
```go
type ReadWriter interface {
    Reader
    Writer
}
```

---

## 18. Énumérations avec `iota`

Go n'a pas de mot-clé `enum`. On utilise un type défini et des constantes, avec `iota` qui vaut 0, 1, 2… dans un bloc `const` :

```go
type Role int

const (
    RoleInconnu Role = iota   // 0
    RoleMedecin               // 1
    RolePatient               // 2
)

func (r Role) String() string {
    switch r {
    case RoleMedecin:
        return "Medecin"
    case RolePatient:
        return "Patient"
    default:
        return "Inconnu"
    }
}

var r Role = RoleMedecin
fmt.Println(r)   // Medecin (grâce à String())
```

Commencer par une valeur « inconnue » à 0 est une bonne pratique : la valeur zéro reste ainsi identifiable.

Comparé aux `enum` Java :
- pas de méthodes `values()` ou `valueOf()` intégrées ;
- pas de sécurité totale : `Role(42)` compile.

Variante très utile avec un décalage de bits, pour des options combinables :
```go
const (
    Lecture  = 1 << iota   // 1
    Ecriture               // 2
    Execution              // 4
)
droits := Lecture | Ecriture
```

---

## 19. Génériques

Disponibles depuis Go 1.18. Les paramètres de type s'écrivent entre crochets :

```go
func Filtrer[T any](liste []T, garder func(T) bool) []T {
    var res []T
    for _, v := range liste {
        if garder(v) {
            res = append(res, v)
        }
    }
    return res
}

pairs := Filtrer([]int{1, 2, 3, 4}, func(n int) bool { return n%2 == 0 })
```

### Contraintes

```go
import "cmp"

func Max[T cmp.Ordered](a, b T) T {   // T doit supporter < et >
    if a > b {
        return a
    }
    return b
}

type Nombre interface {
    ~int | ~int64 | ~float64          // union de types ; ~ inclut les types dérivés
}

func Somme[T Nombre](liste []T) T {
    var total T
    for _, v := range liste {
        total += v
    }
    return total
}
```

### Types génériques

```go
type Pile[T any] struct {
    elements []T
}

func (p *Pile[T]) Empiler(v T) { p.elements = append(p.elements, v) }

func (p *Pile[T]) Depiler() (T, bool) {
    var zero T
    if len(p.elements) == 0 {
        return zero, false
    }
    v := p.elements[len(p.elements)-1]
    p.elements = p.elements[:len(p.elements)-1]
    return v, true
}

pile := Pile[string]{}
pile.Empiler("a")
```

| Java | Go |
|---|---|
| `<T> T max(T a, T b)` | `func Max[T cmp.Ordered](a, b T) T` |
| `<T extends Comparable<T>>` | `[T cmp.Ordered]` |
| `List<?>` | pas de wildcard |
| Effacement de type à l'exécution | Types réels conservés |
| Génériques sur les méthodes | **Une méthode ne peut pas avoir ses propres paramètres de type** (seul le type qui la porte peut en avoir) |

Les packages `slices`, `maps` et `cmp` de la bibliothèque standard fournissent déjà la plupart des fonctions génériques utiles.

---

## 20. Gestion des erreurs

### Le principe

Pas d'exceptions. Une fonction qui peut échouer renvoie une `error` **en dernière position**. L'appelant la vérifie immédiatement.

**Java**
```java
try {
    Patient p = service.trouver(id);
    sauvegarder(p);
} catch (PatientIntrouvableException e) {
    log.warn("absent", e);
} catch (IOException e) {
    throw new RuntimeException(e);
}
```

**Go**
```go
p, err := service.Trouver(id)
if err != nil {
    return fmt.Errorf("trouver le patient %d : %w", id, err)
}
if err := sauvegarder(p); err != nil {
    return fmt.Errorf("sauvegarder : %w", err)
}
```

Avantages : on voit **à chaque ligne** ce qui peut échouer, sans flux de contrôle caché. Inconvénient : c'est plus verbeux.

### Créer des erreurs

```go
err := errors.New("message simple")
err := fmt.Errorf("patient %d introuvable", id)
err := fmt.Errorf("lecture du fichier : %w", errOriginale)   // %w enveloppe l'erreur
```

Messages d'erreur en minuscules, sans ponctuation finale : ils sont souvent concaténés (`lecture du fichier : permission refusée`).

### Erreurs sentinelles et types d'erreurs

```go
// erreur sentinelle (valeur à comparer), équivalent d'une exception spécifique
var ErrIntrouvable = errors.New("introuvable")

func Trouver(id int) (*Patient, error) {
    ...
    return nil, ErrIntrouvable
}

// vérifier, même si l'erreur a été enveloppée avec %w
if errors.Is(err, ErrIntrouvable) {
    // équivalent de catch (IntrouvableException e)
}
if errors.Is(err, os.ErrNotExist) {
    // le fichier n'existe pas
}

// type d'erreur personnalisé, quand on a besoin de données
type ErreurValidation struct {
    Champ string
}

func (e *ErreurValidation) Error() string {
    return "champ invalide : " + e.Champ
}

var ev *ErreurValidation
if errors.As(err, &ev) {          // équivalent de catch avec accès à l'objet
    fmt.Println(ev.Champ)
}
```

| Java | Go |
|---|---|
| `throw new X("msg")` | `return ..., errors.New("msg")` |
| `throw new X("msg", cause)` | `return ..., fmt.Errorf("msg : %w", cause)` |
| `catch (X e)` | `if errors.Is(err, ErrX)` ou `errors.As(err, &x)` |
| `e.getCause()` | `errors.Unwrap(err)` |
| `RuntimeException` | `panic` (voir ci-dessous), réservé aux bugs |

**Règle :** ne jamais ignorer une erreur en silence. Soit on la traite, soit on la remonte en ajoutant du contexte.

---

## 21. `defer`, `panic`, `recover`

### `defer`

Programme un appel qui s'exécutera **à la sortie de la fonction**, quelle que soit la façon dont elle se termine. C'est l'équivalent de `finally` et de try-with-resources :

**Java**
```java
try (var f = new FileWriter("x.txt")) {
    f.write("...");
}
```

**Go**
```go
f, err := os.Create("x.txt")
if err != nil {
    return err
}
defer f.Close()     // placé juste après l'ouverture réussie
f.WriteString("...")
```

- Plusieurs `defer` s'exécutent dans l'ordre **inverse** (pile).
- Les arguments sont évalués **au moment du `defer`**, pas à l'exécution.
- Utilisations typiques : `Close()`, `Unlock()`, `resp.Body.Close()`.

### `panic` et `recover`

`panic` arrête le programme, comme une exception non rattrapée. **À réserver aux erreurs de programmation** (états impossibles), jamais aux erreurs normales comme un fichier absent ou une API indisponible.

```go
func doitEtrePositif(n int) {
    if n < 0 {
        panic("n négatif : bug dans l'appelant")
    }
}
```

Le runtime provoque aussi des panics : accès hors limites d'un slice, pointeur `nil`, écriture dans une map `nil`, division entière par zéro.

`recover` rattrape un panic, uniquement dans une fonction appelée par `defer` :
```go
func executerSansCrash(f func()) {
    defer func() {
        if r := recover(); r != nil {
            log.Println("récupéré :", r)
        }
    }()
    f()
}
```
Usage rare : par exemple un serveur qui ne doit pas s'arrêter à cause d'une seule requête.

---

## 22. Packages, visibilité et modules

### Visibilité : la majuscule

| Go | Java |
|---|---|
| `Patient`, `Trouver`, `ID` (majuscule) | `public` |
| `patient`, `trouver`, `id` (minuscule) | visible dans le package seulement (≈ *package-private*) |
| (n'existe pas) | `private`, `protected` |

La règle s'applique à tout : types, fonctions, méthodes, champs de struct, constantes. **Un champ en minuscule est invisible pour `encoding/json`**, qui ne pourra ni le lire ni l'écrire.

### Packages

```go
// fichier qrgen/api/client.go
package api

func RecupererPatients(url string) ([]Patient, error) { ... }
```

```go
// fichier qrgen/main.go
package main

import "qrgen/api"   // chemin = nom du module + dossier

func main() {
    patients, err := api.RecupererPatients("...")
}
```

- On utilise le **nom du package** comme préfixe (`api.RecupererPatients`), il n'y a pas d'import de symbole isolé.
- Noms de packages : courts, en minuscules, sans `_` (`api`, `qr`, `config`) ; évite les noms fourre-tout (`util`, `common`).
- Éviter la répétition : `api.Client` plutôt que `api.APIClient`.
- **Les dépendances circulaires entre packages sont interdites** par le compilateur.
- Un dossier nommé `internal/` n'est importable que par le module parent.

### Imports avec alias

```go
import (
    qrcode "github.com/skip2/go-qrcode"   // alias explicite
    _ "github.com/lib/pq"                 // import seulement pour ses effets de bord (init)
)
```

### `init()`

Une fonction `init()` s'exécute automatiquement au chargement du package, avant `main`. C'est l'équivalent d'un bloc `static { }`. À utiliser avec modération.

### Modules

`go.mod` :
```
module qrgen

go 1.26

require github.com/skip2/go-qrcode v0.0.0-20200617195104-da1b6568686e
```

- `go get <chemin>@<version>` ajoute ou met à jour une dépendance.
- `go mod tidy` ajoute les dépendances manquantes et retire les inutilisées.
- Committer `go.mod` **et** `go.sum`.
- Pas de dépôt central comme Maven Central : les dépendances sont téléchargées depuis leur dépôt Git, via un proxy (`proxy.golang.org`).

---

## 23. Concurrence : goroutines et channels

### Goroutines

Une goroutine est une fonction exécutée en parallèle. Elle est beaucoup plus légère qu'un thread Java classique (on peut en lancer des centaines de milliers) et ressemble aux threads virtuels de Java 21.

```go
go traiter(patient)        // lance traiter en arrière-plan

go func() {                // avec une fonction anonyme
    fmt.Println("en parallèle")
}()
```

**Le programme se termine quand `main` se termine**, même si des goroutines tournent encore. Il faut donc les attendre.

### `sync.WaitGroup` : attendre plusieurs goroutines

```go
var wg sync.WaitGroup
for _, p := range patients {
    wg.Add(1)
    go func() {
        defer wg.Done()
        genererQR(p)        // depuis Go 1.22, chaque itération a son propre p
    }()
}
wg.Wait()                    // équivalent de executor.awaitTermination / join
```

### Channels : communiquer entre goroutines

Un channel est un tuyau typé. L'envoi et la réception **bloquent** jusqu'à ce que l'autre côté soit prêt.

```go
ch := make(chan int)        // non bufferisé
buf := make(chan int, 10)   // bufferisé (10 places)

go func() {
    ch <- 42                // envoyer
}()
valeur := <-ch              // recevoir (bloque jusqu'à l'envoi)

close(ch)                   // fermer : plus d'envoi possible
for v := range buf { }      // reçoit jusqu'à la fermeture du channel
v, ok := <-ch               // ok vaut false si le channel est fermé et vide
```

Le principe de Go : *« Ne communiquez pas en partageant la mémoire ; partagez la mémoire en communiquant. »*

### `select` : attendre sur plusieurs channels

```go
select {
case res := <-resultats:
    fmt.Println(res)
case err := <-erreurs:
    fmt.Println("erreur", err)
case <-time.After(5 * time.Second):
    fmt.Println("délai dépassé")
}
```

### Exécution périodique

```go
ticker := time.NewTicker(30 * time.Second)   // équivalent de scheduleAtFixedRate
defer ticker.Stop()
for range ticker.C {
    synchroniser()
}
```

### Protéger une donnée partagée : `sync.Mutex`

```go
type Compteur struct {
    mu sync.Mutex
    n  int
}

func (c *Compteur) Incrementer() {
    c.mu.Lock()           // équivalent d'un bloc synchronized
    defer c.mu.Unlock()
    c.n++
}
```

Lance `go run -race .` ou `go test -race ./...` pour détecter les accès concurrents non protégés.

| Java | Go |
|---|---|
| `new Thread(r).start()` | `go f()` |
| `ExecutorService` | goroutines + `sync.WaitGroup` |
| `thread.join()` | `wg.Wait()` |
| `BlockingQueue` | `chan T` |
| `synchronized` | `sync.Mutex` |
| `AtomicInteger` | `atomic.Int64` |
| `ScheduledExecutorService` | `time.Ticker` |
| `CompletableFuture` | goroutine + channel |
| `Future.get(timeout)` | `select` avec `time.After` |

### Annulation et délais : `context`

Les fonctions longues (requêtes HTTP, base de données) acceptent un `context.Context` en premier paramètre, qui transporte un délai maximum ou un signal d'annulation :

```go
ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
defer cancel()

req, err := http.NewRequestWithContext(ctx, http.MethodGet, url, nil)
```

---

## 24. JSON

Le package `encoding/json` fait le travail de Jackson. Les **tags** de struct jouent le rôle des annotations :

```go
type Patient struct {
    ID            int       `json:"id"`                  // @JsonProperty("id")
    Nom           string    `json:"nom"`
    Email         string    `json:"email,omitempty"`     // omis si vide
    DateNaissance string    `json:"dateNaissance"`
    MotDePasse    string    `json:"-"`                   // @JsonIgnore
}
```

```go
// objet → JSON (sérialiser)
data, err := json.Marshal(p)
data, err := json.MarshalIndent(p, "", "  ")   // indenté

// JSON → objet (désérialiser)
var p Patient
err := json.Unmarshal(data, &p)   // & obligatoire : la fonction doit remplir p

// directement depuis une réponse HTTP (plus efficace)
var patients []Patient
err := json.NewDecoder(resp.Body).Decode(&patients)
```

Points importants :
- **seuls les champs en majuscule** sont lus ou écrits ;
- **les champs inconnus du JSON sont ignorés** par défaut (équivalent de `@JsonIgnoreProperties(ignoreUnknown = true)`) : on peut ne déclarer que les champs utiles ;
- pour un JSON dont on ne connaît pas la structure : `map[string]any`.

| Jackson | Go |
|---|---|
| `new ObjectMapper()` | (rien à créer) |
| `mapper.writeValueAsString(o)` | `json.Marshal(o)` |
| `mapper.readValue(s, Patient.class)` | `json.Unmarshal(data, &p)` |
| `@JsonProperty("x")` | `` `json:"x"` `` |
| `@JsonIgnore` | `` `json:"-"` `` |
| `@JsonInclude(NON_EMPTY)` | `` `json:",omitempty"` `` |

---

## 25. Tests

Pas de framework à installer : le package `testing` et `go test` suffisent.

- Le fichier de test se nomme `xxx_test.go` et se trouve **dans le même dossier** que le code testé.
- Chaque test est une fonction `TestXxx(t *testing.T)`.

```go
// fichier chemin_test.go
package main

import "testing"

func TestCheminQR(t *testing.T) {
    got := cheminQR("/cdn", 7)
    want := "/cdn/patient/7/qrcode/7-qrcode.jpeg"
    if got != want {
        t.Errorf("cheminQR() = %q, attendu %q", got, want)
    }
}
```

### Tests table (*table-driven*), le style idiomatique

```go
func TestCheminQR(t *testing.T) {
    cas := []struct {
        nom  string
        base string
        id   int
        want string
    }{
        {"id simple", "/cdn", 7, "/cdn/patient/7/qrcode/7-qrcode.jpeg"},
        {"base avec slash", "/cdn/", 2, "/cdn/patient/2/qrcode/2-qrcode.jpeg"},
    }
    for _, c := range cas {
        t.Run(c.nom, func(t *testing.T) {
            if got := cheminQR(c.base, c.id); got != c.want {
                t.Errorf("got %q, want %q", got, c.want)
            }
        })
    }
}
```

| JUnit | Go |
|---|---|
| `@Test void test()` | `func TestXxx(t *testing.T)` |
| `assertEquals(a, b)` | `if a != b { t.Errorf(...) }` |
| `fail("msg")` | `t.Fatal("msg")` (arrête le test) |
| `@ParameterizedTest` | test table + `t.Run` |
| `@TempDir` | `t.TempDir()` |
| Mockito | interfaces + fausses implémentations écrites à la main |
| `mvn test` | `go test ./...` |

Commandes utiles :
```bash
go test ./...              # tous les tests
go test -v ./...           # avec le détail
go test -run TestChemin    # filtrer par nom
go test -cover ./...       # couverture
go test -race ./...        # détecter les accès concurrents
```

`httptest.NewServer` (package `net/http/httptest`) crée un faux serveur HTTP local, idéal pour tester un client d'API sans dépendre de Tomcat.

---

## 26. Tableau récapitulatif Go / Java

| Concept | Java | Go |
|---|---|---|
| Point d'entrée | `public static void main(String[] args)` | `func main()` dans `package main` |
| Déclaration | `int x = 5;` | `x := 5` ou `var x int = 5` |
| Constante | `static final int N = 5;` | `const N = 5` |
| Type après/avant le nom | `String nom` | `nom string` |
| Classe | `class Patient { }` | `type Patient struct { }` |
| Constructeur | `new Patient(...)` | `Patient{...}`, `&Patient{...}` ou `NewPatient(...)` |
| Méthode | dans la classe | `func (p *Patient) M()` |
| `this` | implicite | receveur nommé |
| Héritage | `extends` | intégration (*embedding*) |
| Interface | `implements` explicite | implicite |
| `Object` | `Object` | `any` |
| `instanceof` / cast | `if (o instanceof X x)` | `x, ok := o.(X)` |
| `null` | `null` | `nil` (types référence seulement) |
| `public` / `private` | mots-clés | majuscule / minuscule |
| Liste | `ArrayList<T>` | `[]T` |
| Dictionnaire | `HashMap<K,V>` | `map[K]V` |
| Ensemble | `HashSet<T>` | `map[T]struct{}` |
| Exception | `throw` / `try` / `catch` | `return err` / `if err != nil` |
| `finally` | `finally { }` | `defer` |
| Erreur fatale | `RuntimeException` non rattrapée | `panic` |
| `while` | `while (c) { }` | `for c { }` |
| `for-each` | `for (T x : liste)` | `for _, x := range liste` |
| `switch` | `break` nécessaire (ancien style) | pas de `break`, pas de passage au `case` suivant |
| Ternaire | `c ? a : b` | n'existe pas |
| Surcharge | autorisée | interdite |
| Paramètre par défaut | (surcharge) | n'existe pas |
| Lambda | `x -> x * 2` | `func(x int) int { return x * 2 }` |
| Génériques | `<T>` | `[T any]` |
| Énumération | `enum` | `const` + `iota` |
| Égalité de chaînes | `a.equals(b)` | `a == b` |
| `toString()` | redéfinir `toString()` | méthode `String() string` |
| Annotation | `@JsonProperty` | tag `` `json:"x"` `` |
| Thread | `Thread`, `ExecutorService` | `go f()` |
| Synchronisation | `synchronized` | `sync.Mutex` |
| Build | Maven / Gradle | `go build` |
| Dépendances | `pom.xml` | `go.mod` |
| Tests | JUnit | `testing` + `go test` |
| Formatage | au choix | `go fmt` (imposé) |
| Résultat | `.jar` + JVM | un binaire natif |

---

## 27. Pièges classiques

1. **Variable ou import inutilisé = erreur de compilation.** Utilise `_` pour ignorer une valeur.
2. **`:=` dans un bloc masque une variable extérieure :**
   ```go
   var err error
   if vrai {
       x, err := f()   // nouveau err, local au if !
       _ = x
   }
   // le err extérieur n'a pas été modifié
   ```
3. **Oublier de réaffecter `append` :** `append(s, x)` seul ne modifie pas `s`. Écris `s = append(s, x)`.
4. **Écrire dans une map `nil`** provoque un panic. Initialise-la avec `make` ou un littéral.
5. **Modifier la variable de `range`** modifie une copie. Passe par l'index : `liste[i].Champ = ...`.
6. **`len(s)` d'une chaîne** compte les octets, pas les caractères.
7. **Un sous-slice partage la mémoire** avec l'original.
8. **L'ordre des maps est aléatoire.**
9. **Oublier `defer resp.Body.Close()`** après une requête HTTP provoque des fuites de connexions.
10. **Interface contenant un pointeur `nil` ≠ `nil` :**
    ```go
    func f() error {
        var e *MonErreur = nil
        return e            // l'interface error n'est PAS nil !
    }
    // f() != nil vaut true. Écris plutôt : return nil
    ```
11. **Champ en minuscule = ignoré par `encoding/json`.**
12. **`main` qui se termine** arrête toutes les goroutines.
13. **Accolade ouvrante à la ligne** = erreur de compilation.
14. **Ignorer une erreur** avec `_` sans raison : les bugs deviennent silencieux.

---

## 28. Ressources

- **[go.dev/tour](https://go.dev/tour)** : visite interactive officielle, environ 2 h. Le meilleur point de départ.
- **[gobyexample.com](https://gobyexample.com)** : un exemple court et exécutable par notion.
- **[Effective Go](https://go.dev/doc/effective_go)** : les conventions et le style idiomatique.
- **[pkg.go.dev](https://pkg.go.dev)** : documentation de la bibliothèque standard et de tous les packages publics.
- **[Go Code Review Comments](https://go.dev/wiki/CodeReviewComments)** : les remarques fréquentes en revue de code.
- `go doc <package>.<symbole>` : documentation directement dans le terminal.
