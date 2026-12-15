# Kubernetes — Orchestrer et déployer des conteneurs

> **Support de formation · 3 jours / 21 h · niveau débutant**
> Programme 1.2 — des fondamentaux Docker jusqu'au déploiement et à la supervision sur Kubernetes.

---

## 📚 Comment utiliser ce support

Ce dépôt contient **15 labs**, une **application fil rouge** (TaskFlow), le **cahier de TP** (PDF) et les **slides** du cours.
Chaque lab suit la même structure :

| Section | Contenu |
|---|---|
| 🎯 **Objectifs** | ce que vous saurez faire à la fin du lab |
| **1. Mise en situation** | le besoin ou l'incident de l'équipe TaskFlow, et l'environnement du lab |
| **2. Notions théoriques** | chaque notion expliquée, avec tableaux comparatifs et figures |
| **3. Énoncé** | la liste des tâches à réaliser |
| **4. Réalisation pas à pas** | les étapes : explication du concept → prédiction → fichiers et commandes → résultat attendu → lecture du résultat |
| **5. Exercice** | une mission de diagnostic et un défi en autonomie, avec des questions *(le LAB-13 intègre ses questions aux étapes)* |
| **Nettoyage** | remettre le cluster en état pour la suite |
| 📌 **À retenir** | la synthèse en tableaux |

### Les repères visuels

| Repère | Signification |
|---|---|
| 🖥️ **Commandes** | commandes à taper (copier-coller autorisé, mais lisez-les) |
| 📄 **Fichier** | fichier à créer ; il existe aussi dans le dossier `manifestes/` du lab |
| ✅ **Résultat attendu** | ce que vous devez observer |
| ❌ **Résultat attendu (voulu)** | une erreur provoquée volontairement, pour apprendre à la reconnaître |
| 🔍 **Lecture du résultat** | l'interprétation : ✅ attendu · ❌ échec · ⚠️ point de vigilance · ℹ️ information |
| `[!IMPORTANT]` 🔮 **Prédiction** | écrivez votre réponse **avant** d'exécuter, puis comparez |
| `[!NOTE]` | un complément pour comprendre |
| `[!TIP]` | un raccourci, une bonne pratique |
| `[!WARNING]` | un piège classique |
| `[!CAUTION]` | une action destructrice (suppression de données) |
| ⭐ **Bonus** | partie facultative si le temps manque |

---

## 🗂️ Organisation du dépôt

```text
Kub_participant/
├── README.md                  ← vous êtes ici
├── Cahier_TP_Kubernetes_Global_Knowledge.pdf          ← tous les labs en un seul PDF
├── Kubernetes-Orchestrer-deployer-conteneurs-v5.pptx  ← slides du cours (et version .pdf)
├── Vagrantfile                ← VM de formation prête à l'emploi (vagrant up)
├── setup/                     ← scripts d'installation du poste
│   ├── 01-install-docker.sh
│   ├── 02-install-k8s-tools.sh
│   ├── 03-start-cluster.sh
│   ├── 04-prepull-images.sh
│   ├── check-env.sh
│   └── cleanup.sh
├── app-fil-rouge/             ← application TaskFlow (API Python + frontend Nginx)
├── jour-1/                    ← LAB-01 à LAB-05 : Docker
├── jour-2/                    ← LAB-06 à LAB-09 : Docker Compose, premiers pas Kubernetes
└── jour-3/                    ← LAB-10 à LAB-15 : Kubernetes en pratique
```

### Liste des labs

| Lab | Sujet | Jour |
|---|---|---|
| [LAB-01](jour-1/LAB-01-Premiers-conteneurs/LAB-01.md) | Premiers conteneurs avec Docker | 1 |
| [LAB-02](jour-1/LAB-02-Namespaces-Cgroups/LAB-02.md) | Sous le capot : namespaces et cgroups | 1 |
| [LAB-03](jour-1/LAB-03-Images-Dockerfile/LAB-03.md) | Images Docker : couches, Dockerfile, versions et registry | 1 |
| [LAB-04](jour-1/LAB-04-Volumes/LAB-04.md) | Données : volumes, bind mounts et tmpfs | 1 |
| [LAB-05](jour-1/LAB-05-Reseaux/LAB-05.md) | Réseaux Docker | 1 |
| [LAB-06](jour-2/LAB-06-Compose-premiers-pas/LAB-06.md) | Docker Compose : premiers pas | 2 |
| [LAB-07](jour-2/LAB-07-Compose-stack-complete/LAB-07.md) | Stack complète TaskFlow avec Docker Compose | 2 |
| [LAB-08](jour-2/LAB-08-Minikube-Dashboard/LAB-08.md) | Installer un cluster Minikube et découvrir le dashboard | 2 |
| [LAB-09](jour-2/LAB-09-Kubectl-API/LAB-09.md) | kubectl, l'API, les namespaces et RBAC | 2 |
| [LAB-10](jour-3/LAB-10-Pods/LAB-10.md) | Les Pods en YAML : créer, organiser, déboguer | 3 |
| [LAB-11](jour-3/LAB-11-Deployments-HPA/LAB-11.md) | ReplicaSets, Deployments, scaling et autoscaling | 3 |
| [LAB-12](jour-3/LAB-12-Config-Stockage/LAB-12.md) | ConfigMaps, Secrets et volumes persistants | 3 |
| [LAB-13](jour-3/LAB-13-Probes-Ressources/LAB-13.md) | Les sondes : startup, liveness et readiness | 3 |
| [LAB-14](jour-3/LAB-14-Services-Ingress/LAB-14.md) | Services, DNS, Ingress et NetworkPolicy | 3 |
| [LAB-15](jour-3/LAB-15-Cas-integratif/TaskFlow.md) | Cas pratique intégratif : TaskFlow en production | 3 |

---

## 🧭 Le fil rouge : TaskFlow

Tout au long de la formation, on fait vivre **la même application** : une liste de tâches.

```mermaid
flowchart LR
    U([👤 Navigateur]) -->|:8080| F[frontend<br/>Nginx]
    F -->|/api/| A[api<br/>Python Flask]
    A -->|tâches| D[(db<br/>PostgreSQL)]
    A -->|compteur de visites| C[(cache<br/>Redis)]
```

| Jour | Ce qu'on fait avec TaskFlow |
|---|---|
| Jour 1 | On construit l'image de l'API, on la versionne, on stocke ses données dans un volume |
| Jour 2 | On lance les 4 services d'un coup avec Docker Compose, puis on découvre Kubernetes |
| Jour 3 | On déploie TaskFlow sur Kubernetes : Deployments, Services, Ingress, probes, autoscaling, mise à jour v1 → v2 |

L'API affiche toujours **sa version** et **le nom du conteneur qui répond** : c'est ce qui permet de *voir*
le load-balancing, le scaling et les mises à jour progressives.

---

## 🗓️ Programme et planning

### Jour 1 — Fondamentaux des conteneurs et de Docker

| Horaire | Activité | Support |
|---|---|---|
| 09:00 – 09:30 | Accueil, tour de table, vérification des postes | `setup/check-env.sh` |
| 09:30 – 10:15 | Cours : cloud, virtualisation, VM vs conteneurs, historique (chroot → LXC → Docker) | slides |
| 10:15 – 10:30 | ☕ Pause | |
| 10:30 – 11:15 | **LAB-01** Premiers conteneurs | [jour-1/LAB-01](jour-1/LAB-01-Premiers-conteneurs/LAB-01.md) |
| 11:15 – 12:20 | Cours : namespaces, cgroups, couches + **LAB-02** Sous le capot | [jour-1/LAB-02](jour-1/LAB-02-Namespaces-Cgroups/LAB-02.md) |
| 12:20 – 12:30 | 📝 Quiz J1 matin | remis par le formateur |
| 13:30 – 15:00 | Cours : images, registry + **LAB-03** Images et Dockerfile | [jour-1/LAB-03](jour-1/LAB-03-Images-Dockerfile/LAB-03.md) |
| 15:00 – 15:15 | ☕ Pause | |
| 15:15 – 16:05 | **LAB-04** Données : volumes, bind mounts, tmpfs | [jour-1/LAB-04](jour-1/LAB-04-Volumes/LAB-04.md) |
| 16:05 – 16:50 | **LAB-05** Réseaux Docker | [jour-1/LAB-05](jour-1/LAB-05-Reseaux/LAB-05.md) |
| 16:50 – 17:00 | 📝 Quiz J1 après-midi | remis par le formateur |

### Jour 2 — Multi-conteneurs avec Docker Compose, puis découverte de Kubernetes

| Horaire | Activité | Support |
|---|---|---|
| 09:00 – 09:20 | Cours : Docker Compose, de l'impératif au déclaratif | slides |
| 09:20 – 10:15 | **LAB-06** Docker Compose : premiers pas | [jour-2/LAB-06](jour-2/LAB-06-Compose-premiers-pas/LAB-06.md) |
| 10:15 – 10:30 | ☕ Pause | |
| 10:30 – 11:45 | **LAB-07** Stack complète TaskFlow (API, BDD, cache, frontend) | [jour-2/LAB-07](jour-2/LAB-07-Compose-stack-complete/LAB-07.md) |
| 11:45 – 12:20 | Cours : CaaS vs IaaS vs PaaS, applications cloud native, stratégies de déploiement, limites de Docker | slides |
| 12:20 – 12:30 | 📝 Quiz J2 matin | remis par le formateur |
| 13:30 – 14:00 | Cours : choisir un orchestrateur, business case | slides |
| 14:00 – 14:40 | Cours : histoire, architecture et composants de Kubernetes, CNCF | slides |
| 14:40 – 14:55 | ☕ Pause | |
| 14:55 – 15:50 | **LAB-08** Installer Minikube et découvrir le dashboard | [jour-2/LAB-08](jour-2/LAB-08-Minikube-Dashboard/LAB-08.md) |
| 15:50 – 16:50 | **LAB-09** Premières commandes kubectl, API, namespaces, RBAC | [jour-2/LAB-09](jour-2/LAB-09-Kubectl-API/LAB-09.md) |
| 16:50 – 17:00 | 📝 Quiz J2 après-midi | remis par le formateur |

### Jour 3 — Kubernetes : déployer, configurer, exposer, assembler

| Horaire | Activité | Support |
|---|---|---|
| 09:00 – 09:20 | Cours : les objets Kubernetes et leurs relations | slides |
| 09:20 – 10:10 | **LAB-10** Pods en YAML, labels, débogage | [jour-3/LAB-10](jour-3/LAB-10-Pods/LAB-10.md) |
| 10:10 – 10:55 | **LAB-11** ReplicaSets, Deployments, scaling et HPA | [jour-3/LAB-11](jour-3/LAB-11-Deployments-HPA/LAB-11.md) |
| 10:55 – 11:05 | ☕ Pause | |
| 11:05 – 11:45 | **LAB-12** ConfigMaps, Secrets et volumes persistants | [jour-3/LAB-12](jour-3/LAB-12-Config-Stockage/LAB-12.md) |
| 11:45 – 12:20 | **LAB-13** Sondes startup, liveness et readiness | [jour-3/LAB-13](jour-3/LAB-13-Probes-Ressources/LAB-13.md) |
| 12:20 – 12:30 | 📝 Quiz J3 matin | remis par le formateur |
| 13:30 – 14:25 | **LAB-14** Services, DNS, Ingress, NetworkPolicy | [jour-3/LAB-14](jour-3/LAB-14-Services-Ingress/LAB-14.md) |
| 14:25 – 14:50 | Cours : rolling update, rollback, Blue-Green, Canary | slides |
| 14:50 – 15:00 | ☕ Pause | |
| 15:00 – 15:30 | Cours : Helm, maintenance, méthode de diagnostic d'un incident | slides |
| 15:30 – 16:40 | **LAB-15** Cas pratique intégratif : TaskFlow sur Kubernetes | [jour-3/LAB-15](jour-3/LAB-15-Cas-integratif/TaskFlow.md) |
| 16:40 – 17:00 | 📝 QCM final + tour de table | remis par le formateur |

> [!WARNING]
> Le jour 3 est dense pour un public débutant. Les parties marquées **⭐ Bonus** dans les labs
> peuvent être sautées sans casser la suite.

> [!NOTE]
> **Les Deployments (LAB-11) passent avant les Services (LAB-14)** : un Service sert à exposer un *groupe* de pods,
> il est plus facile à comprendre quand on sait déjà en créer plusieurs. Gardez le Deployment `api-demo` du LAB-11 :
> il est réutilisé au LAB-14.

---

## 💻 Environnement technique

Chaque poste (ou binôme) dispose d'**une VM Ubuntu 22.04 / 24.04 — 4 vCPU, 8 Go de RAM, 40 Go de disque**.

```mermaid
flowchart TB
    subgraph VM["🖥️ VM Ubuntu (4 vCPU / 8 Go)"]
        D[Docker Engine]
        subgraph MK["Cluster Minikube (driver docker, CNI Calico)"]
            CP["minikube<br/>control-plane"]
            W1["minikube-m02<br/>worker"]
            W2["minikube-m03<br/>worker"]
        end
        D --- MK
    end
    K[kubectl] --> CP
```

- **Jour 1 et matin du jour 2** : Docker et Docker Compose directement sur la VM.
- **À partir du LAB-08** : un cluster Minikube de **3 nœuds** (chaque nœud est un conteneur Docker).

### Installation avec Vagrant (recommandé)

Le `Vagrantfile` à la racine du kit crée la VM et l'installe entièrement : Docker, Compose, kubectl, Minikube, Helm,
images des labs, kit copié dans `~/Kub_participant`, le chemin utilisé par les labs. Prérequis sur le poste : **VirtualBox 7** (ou VMware Workstation)
et **Vagrant 2.3+**, 8 Go de RAM libres pour la VM.

```bash
# Se placer dans le dossier décompressé, qui contient le Vagrantfile
cd Kub_participant

# Créer et installer la VM (20 à 30 min la première fois)
vagrant up

# Se connecter à la VM, puis : cd ~/Kub_participant
vagrant ssh
```

| Besoin | Commande |
|---|---|
| Poste limité (cluster d'un seul nœud) | `VM_MEMORY=6144 vagrant up` |
| Tout préparer la veille, cluster compris | `START_CLUSTER=1 vagrant up` |
| Démarrer le cluster sur une VM existante | `vagrant provision --provision-with cluster` |
| Miroir Docker Hub de la salle | `REGISTRY_MIRROR=http://10.0.0.5:5000 vagrant up` |
| Arrêter / supprimer la VM | `vagrant halt` / `vagrant destroy -f` |

Dans les labs, `utilisateur@IP-VM` devient **`vagrant@192.168.56.10`**. Les ports publiés par Docker s'ouvrent
directement depuis le navigateur du poste (`http://192.168.56.10:8080`). Pour un port qui n'écoute que dans la VM
(dashboard du LAB-08), on crée un tunnel avec `vagrant ssh -- -L <port>:<adresse>:<port>`,
par exemple `vagrant ssh -- -L 41235:127.0.0.1:41235` pour le dashboard (remplacez 41235 par le port affiché).

### Installation manuelle (VM Ubuntu existante)

```bash
# Décompresser le kit dans ~/Kub_participant, le chemin utilisé par les labs
unzip Kub_participant.zip -d ~

# Installer Docker (puis se déconnecter et se reconnecter)
cd ~/Kub_participant/setup
bash 01-install-docker.sh

# Installer kubectl, minikube et helm
bash 02-install-k8s-tools.sh

# Vérifier l'environnement : tout doit être vert
bash check-env.sh

# Démarrer le cluster plus tard, pendant le LAB-08 :
# bash 03-start-cluster.sh
```

> [!TIP]
> Si une VM n'a que 4 Go de RAM : `NODES=1 bash 03-start-cluster.sh`. Tous les labs fonctionnent
> sur 1 nœud ; seule la répartition des pods entre nœuds ne sera pas visible.

---

## 👥 Organisation des travaux pratiques

- **Recommandé** : un poste (une VM) par participant. Les labs sont prévus pour être faits seul,
  avec des moments « comparez avec votre voisin ».
- **En binôme** : alternez le clavier **à chaque lab** (le « pilote » tape, le « copilote » lit les consignes
  et note les réponses aux prédictions).
- L'analyse finale du LAB-15 se fait en **petits groupes de 3 ou 4**.

---

## ✅ Évaluation

| Quand | Quoi | Support |
|---|---|---|
| Fin de chaque demi-journée (sauf la dernière) | Quiz de 8 questions (auto-correction collective) | remis par le formateur |
| Pendant les labs | Prédictions, lectures de résultats et missions de diagnostic | observation du formateur |
| Fin du jour 3 | Cas pratique intégratif (LAB-15) | [TaskFlow.md](jour-3/LAB-15-Cas-integratif/TaskFlow.md) |
| Fin du jour 3 | QCM final de 25 questions | remis par le formateur |
# k8s_2026
