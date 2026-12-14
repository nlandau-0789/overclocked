= Overclocked : projet de simulation d'un processeur 
Groupe A : Descamps Marc, Landau Nathan, Moné Alexandre
== Architecture
=== Architecture du processeur
Le processeur suit une architecture de *Von Neumann*. On a remplacé les registres par 2 piles, nommées *pile de travail* et *pile de retour*. La mémoire a une granularité de *8 bits*, et les mots font *32 bits*. Un coeur lit les programmes 32 bits par 32 bits, les groupes de 8 bits représentent :
- soit 4 instructions (hors push)
- soit 3 instruction + push (et le bus suivant représente un entier 32 bits)
- soit 0/1/2 instructions + push + entier 24/16/8 bits
La RAM a *$2^24$* octets adressables. Une portion de la RAM est dédiée à l'output représentant :
- Une horloge de 7 segments (dans un premier temps)
- Une matrice de pixels (dans un second temps)

Les piles sont des *shift registers* de *$2^12$ registres* (ou moins ?) et contiennent des nombres de *32 bits*. 

Idéalement, le processeur contiendra *4 coeurs*, pouvant communiquer entre eux, et avec la RAM. Entre les coeurs et la RAM se trouve un *arbitre*. La RAM est divisée en *4 sections virtuelles* (par exemple par les 2 bits les plus significatifs des adresses), 2 coeurs peuvent accéder en même temps à 2 sections *différentes* de la RAM. L'arbitre décide en cas de conflit : il laisse passer le 1er et fait attendre l'autre : c'est un contrôle *basique avec stall*.\
On suppose le temps d'accès à la RAM long (environ 100 cycles), et l'arbitre se situe près de la RAM. \

Après le début de lecture d'un programme par un coeur, la RAM fournit en continu les instructions suivantes, dans un autre canal que celui par lequel les autres données circulent. Un coeur possède aussi un *program counter* _pc_.

#figure(
  image("./Sysnum Coeur (1).png"),
  caption: "Schéma d'un coeur"
)
#figure(
  image("./Sysnum Architecture.png", height: 300pt),
  caption: "Architecture et communications"
)


== Les instructions 
L'assembleur est écrit en notation polonaise inverse, et comporte les instructions suivantes (la pile est _p_ par défaut, sauf mention du contraire) :

- swap : échange les deux premiers éléments de la pile
- rot : rotationne les 3 premiers elements de la pile
- dup : duplique le premier element de la pile
- over : duplique le deuxieme element de la pile
- drop : dépile une fois la pile 
- push : empile les bits restants du bus, ou le bus suivant entier (cf plus haut)
Des instructions similaires pourront être ajoutées pour _r_ si besoin.

- \<binop\> : dépile les deux premiers éléments de la pile, et empile p[0] \<binop\> p[1] 
  - \<binop\> : add | sub | and (bitwise) | or (bitwise) | xor (bitwise) | shiftr | shiftl | eq | lt | leq | gt | geq | neq | (mul et divmod)
- \<unop\> : dépile le premier élément de la pile, et empile \<unop\> p[0]
  - \<unop\> : neg (-) | not (\~)
- store : dépile deux fois _p_, et stocke le deuxième élément à l'adresse donnée par le premier
- load : dépile un nombre de _p_, interprete ce nombre comme une adresse, empile le nombre à l'adresse
- jmp : dépile f sur _p_, et met _pc_ à f
- jmpz : dépile 2 nombres c et f, si c=0, on met _pc_ à f
- trans : dépile r empile p
- snart : dépile p empile r
- nop : ne fait rien
- exec : execute le haut de la pile comme bus
- branch : signale une destination d'un jmp
- call : dépile f sur _p_, empile _pc_+1 sur _r_ et met _pc_ à f
- ret : dépile f sur _r_ et met _pc_ à f 
- rev : inverse l'ordre des bits du nombre en haut de la pile
- post : dépile _dest_ et _val_ de _p_ et pousse _val_ sur la file d'envoi au coeur n°_dest_
- fetch : dépile la file d'entrée _dest_ et empile la valeur sur _p_ 
- cid : empile le numéro du coeur qui exécute cette instruction

== Fonctionnement 
Pour le lancement, le coeur 1 commence à lire des instructions à partir de la case d'adresse 0 de la RAM. 

== Extensions éventuelles
Une fois le reste du projet fonctionnel, les extensions suivantes pourront être ajoutées, dans l'ordre :
- mul/divmod en instructions 
- Un cache de *$2^8$ colonnes* de *200 bus d'instructions* (= 32 bits), chargées lors d'une instruction *branch* ou un *jmp* vers une adresse qui n'est pas déjà le début d'une colonne dans le cache. En cas d'instruction branch, elles sont écrites dans le cache en parallèle d'être exécutées, le but est de permettre que chaque coeur puisse exécuter des boucles sur un nombre arbitraire d'itérations avec un seul appel à la RAM. Le cache efface en premier les colonnes écrites en premier.
- Le multicoeur (et donc les instructions assembleur de communication intercoeur)

