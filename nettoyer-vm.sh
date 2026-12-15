#!/usr/bin/env bash
# ------------------------------------------------------------------
# nettoyer-vm.sh : remettre une VM de lab Kubernetes à zéro entre deux groupes
# Auteur : Belgacem HAJJI - Consultant-formateur DevOps & Cloud
#
# À lancer DANS la VM Ubuntu, avec l'utilisateur des labs (sans sudo) :
#   bash nettoyer-vm.sh --simulation     afficher ce qui serait supprimé
#   bash nettoyer-vm.sh                  nettoyer (confirmation demandée)
#   bash nettoyer-vm.sh --recreer        nettoyer, puis recréer un cluster neuf
#   bash nettoyer-vm.sh --kit FICHIER    remplacer aussi ~/Kub_participant (.zip, .tar.gz)
#   bash nettoyer-vm.sh --oui            ne pas demander de confirmation
#
# Conservés : Docker, kubectl, Minikube, Helm, ~/.bashrc, l'image de base
# et le cache de Minikube (le prochain démarrage est plus rapide).
# ------------------------------------------------------------------
set -uo pipefail

KIT_DIR="$HOME/Kub_participant"
K8S_VERSION="v1.36.0"
SIMULATION=0; OUI=0; RECREER=0; KIT=""; ERREURS=0

aide()   { sed -n '2,15p' "$0" | sed 's/^# \{0,1\}//'; }
titre()  { printf '\n\033[1;34m== %s\033[0m\n' "$*"; }
erreur() { printf '\033[1;31m   ERREUR : %s\033[0m\n' "$*" >&2; ERREURS=$((ERREURS+1)); }

# Exécuter une commande, ou seulement l'afficher en simulation
faire() {
  if [ "$SIMULATION" = 1 ]; then printf '   [simulation] %s\n' "$*"; return 0; fi
  "$@" || erreur "échec de : $*"
}

# Lire les options
while [ $# -gt 0 ]; do
  case "$1" in
    --simulation) SIMULATION=1 ;;
    --oui)        OUI=1 ;;
    --recreer)    RECREER=1 ;;
    --kit)        KIT="${2:-}"; [ -n "$KIT" ] || { echo "--kit attend un fichier"; exit 2; }; shift ;;
    -h|--help)    aide; exit 0 ;;
    *)            echo "Option inconnue : $1"; aide; exit 2 ;;
  esac
  shift
done

# Vérifier l'environnement avant toute suppression
[ "$(id -u)" -ne 0 ] || { echo "Lancer le script sans sudo, avec l'utilisateur des labs."; exit 1; }
for outil in docker minikube kubectl; do
  command -v "$outil" >/dev/null || { echo "$outil est introuvable : êtes-vous bien dans la VM de lab ?"; exit 1; }
done
docker info >/dev/null 2>&1 || { echo "Docker ne répond pas (sudo systemctl start docker)."; exit 1; }

# Extraire le nouveau kit d'abord : une archive invalide ne doit rien casser
NOUVEAU_KIT=""
if [ -n "$KIT" ]; then
  [ -f "$KIT" ] || { echo "Archive introuvable : $KIT"; exit 1; }
  KIT="$(realpath "$KIT")"
  case "$KIT" in
    "$KIT_DIR"/*) echo "L'archive est dans $KIT_DIR, qui sera remplacé : la déplacer d'abord."; exit 1 ;;
  esac
  TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
  case "$KIT" in
    *.zip) python3 -m zipfile -e "$KIT" "$TMP" ;;
    *)     tar -xf "$KIT" -C "$TMP" ;;
  esac || { echo "Archive illisible : $KIT"; exit 1; }
  NOUVEAU_KIT="$(find "$TMP" -type d -name Kub_participant -print -quit)"
  [ -n "$NOUVEAU_KIT" ] || { echo "Aucun dossier Kub_participant dans $KIT"; exit 1; }
fi

# Se placer hors des dossiers qui vont être supprimés
cd "$HOME" || exit 1

# Lister les dossiers de travail créés pendant les labs
shopt -s nullglob
DOSSIERS=()
for d in "$HOME"/lab[0-9][0-9]* "$HOME/mon-blog"; do [ -d "$d" ] && DOSSIERS+=("$d"); done
SAUVEGARDES=(/vagrant/.cluster/sauvegardes/*)
shopt -u nullglob

# Présenter le bilan et demander confirmation
titre "Suppression prévue sur $(hostname)"
echo "   - le cluster Minikube et tout son contenu"
echo "   - TOUS les conteneurs, volumes, réseaux et images Docker (sauf l'image de base Minikube)"
echo "   - les dépôts Helm, la connexion Docker Hub et l'historique du terminal"
for d in "${DOSSIERS[@]}" "${SAUVEGARDES[@]}"; do echo "   - $d"; done
[ -n "$NOUVEAU_KIT" ] && echo "   - $KIT_DIR, remplacé par le contenu de $KIT"
if [ "$SIMULATION" = 0 ] && [ "$OUI" = 0 ]; then
  read -r -p "Suppression définitive. Taper « oui » pour continuer : " reponse
  [ "$reponse" = "oui" ] || { echo "Annulé, rien n'a été supprimé."; exit 0; }
fi

titre "1. Fermer les tunnels kubectl"
faire_tunnels() { pkill -u "$(id -u)" -f '^(kubectl|minikube) .*(port-forward|tunnel|dashboard)'; [ $? -le 1 ]; }
faire faire_tunnels

titre "2. Supprimer le cluster Minikube"
faire minikube delete --all

titre "3. Supprimer les conteneurs, volumes, réseaux et images Docker"
mapfile -t ids < <(docker ps -aq);         [ ${#ids[@]} -gt 0 ] && faire docker rm -f "${ids[@]}"
mapfile -t ids < <(docker volume ls -q);   [ ${#ids[@]} -gt 0 ] && faire docker volume rm -f "${ids[@]}"
faire docker network prune -f
mapfile -t ids < <(docker images --no-trunc --format '{{.Repository}} {{.ID}}' | grep -v kicbase | awk '{print $2}' | sort -u)
[ ${#ids[@]} -gt 0 ] && faire docker rmi -f "${ids[@]}"
faire docker builder prune -af

titre "4. Effacer les accès et la configuration"
for c in alice@lab minikube; do
  kubectl config get-contexts "$c" >/dev/null 2>&1 && faire kubectl config delete-context "$c"
done
kubectl config get-users 2>/dev/null | grep -qx alice && faire kubectl config delete-user alice
faire docker logout
faire rm -rf "$HOME/.kube/cache" "$HOME/.config/helm" "$HOME/.cache/helm" "$HOME/.local/share/helm"

titre "5. Supprimer les fichiers des stagiaires"
[ ${#DOSSIERS[@]} -gt 0 ]    && faire rm -rf "${DOSSIERS[@]}"
[ ${#SAUVEGARDES[@]} -gt 0 ] && faire rm -rf "${SAUVEGARDES[@]}"
if [ -n "$NOUVEAU_KIT" ]; then
  faire rm -rf "$KIT_DIR"
  faire cp -r "$NOUVEAU_KIT" "$KIT_DIR"
fi
faire rm -f "$HOME/.bash_history"

# Recréer le cluster du LAB 02
demarrer() {
  minikube start --driver=docker --nodes=3 --cpus=2 --memory=2048 \
    --cni=calico --container-runtime=containerd --kubernetes-version="$1"
}
recreer() {
  demarrer "$K8S_VERSION" || { minikube delete --all; demarrer stable; } || return 1
  kubectl wait --for=condition=Ready nodes --all --timeout=300s &&
  kubectl taint node minikube node-role.kubernetes.io/control-plane:NoSchedule --overwrite &&
  kubectl label node minikube-m02 minikube-m03 node-role.kubernetes.io/worker= --overwrite &&
  kubectl get nodes
}
if [ "$RECREER" = 1 ]; then
  titre "6. Recréer un cluster neuf (4 à 8 minutes)"
  faire recreer
fi

titre "Contrôle"
[ "$SIMULATION" = 1 ] && { echo "   Simulation terminée : rien n'a été supprimé."; exit 0; }
echo "   Conteneurs Docker : $(docker ps -aq | wc -l)   Volumes : $(docker volume ls -q | wc -l)"
echo "   Espace libre      : $(df -h --output=avail "$HOME" | tail -1 | tr -d ' ')"
echo "   Restent dans $HOME, à vérifier à l'œil :"
ls -1 "$HOME" | sed 's/^/     /'
if [ "$ERREURS" -gt 0 ]; then
  echo "   $ERREURS erreur(s) : relire les lignes ERREUR ci-dessus."; exit 1
fi
echo "   VM propre. Terminer par :  history -c && exit"
