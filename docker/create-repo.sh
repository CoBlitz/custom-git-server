#!/bin/bash
set -e

# Usage: create-repo.sh [token] [project] [language]
# New repos start from templates/<project>-<language>, or templates/<language>.
# Without a matching template the repo is created empty.
TOKEN=${1:-$(openssl rand -hex 20)}
PROJECT=$2
LANGUAGE=$3
TEMPLATES=/usr/local/share/repo-templates
REPO_PATH="/srv/git/$TOKEN.git"

git init --bare $REPO_PATH
git -C $REPO_PATH config http.receivepack true
git -C $REPO_PATH config http.uploadpack true

if [ -n "$LANGUAGE" ]; then
  for TEMPLATE in "$TEMPLATES/$PROJECT-$LANGUAGE" "$TEMPLATES/$LANGUAGE"; do
    if [ -d "$TEMPLATE" ]; then
      export GIT_INDEX_FILE=$(mktemp -u)
      git --git-dir="$REPO_PATH" --work-tree="$TEMPLATE" add -A
      git --git-dir="$REPO_PATH" --work-tree="$TEMPLATE" \
          -c user.name="CodingBlitz" -c user.email="git@localhost" commit -qm "Initial template"
      rm -f "$GIT_INDEX_FILE"
      echo "Template used: $(basename "$TEMPLATE")"
      break
    fi
  done
fi

chown -R www-data:www-data $REPO_PATH

echo "Repository created at: $REPO_PATH"
echo "Clone URL: http://yourserver/$TOKEN.git"
