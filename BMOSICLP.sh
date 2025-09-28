#!/bin/bash
REPORT_PATH="languages_report_macos.json"
declare -A CMDS=(
    ["Python"]="python3 --version|brew upgrade python|brew install python"
    ["Node.js"]="node --version|brew upgrade node|brew install node"
    ["Java"]="java -version|brew upgrade openjdk|brew install openjdk"
    ["Go"]="go version|brew upgrade go|brew install go"
    ["PHP"]="php -version|brew upgrade php|brew install php"
    ["Ruby"]="ruby -v|brew upgrade ruby|brew install ruby"
    [".NET SDK"]="dotnet --version|brew upgrade --cask dotnet-sdk|brew install --cask dotnet-sdk"
)
before=(); added=()
for lang in "${!CMDS[@]}"; do
    IFS="|" read -r verCmd updCmd instCmd <<< "${CMDS[$lang]}"
    if command -v ${verCmd%% *} >/dev/null; then
        before+=("{\"Name\":\"$lang\",\"Version\":\"$(eval $verCmd)\",\"Status\":\"Installed\"}")
        read -p "Atualizar $lang? (S/N) " resp && [[ $resp =~ ^[Ss]$ ]] && eval $updCmd
    else
        before+=("{\"Name\":\"$lang\",\"Version\":null,\"Status\":\"Not Installed\"}")
        read -p "Instalar $lang? (S/N) " resp && [[ $resp =~ ^[Ss]$ ]] && eval $instCmd && added+=("\"$lang\"")
    fi
done

after=()
for lang in "${!CMDS[@]}"; do
    IFS="|" read -r verCmd _ _ <<< "${CMDS[$lang]}"
    if command -v ${verCmd%% *} >/dev/null; then
        after+=("{\"Name\":\"$lang\",\"Version\":\"$(eval $verCmd)\",\"Status\":\"Installed\"}")
    else
        after+=("{\"Name\":\"$lang\",\"Version\":null,\"Status\":\"Not Installed\"}")
    fi
done

printf '{"Before":[%s],"After":[%s],"Added":[%s],"Timestamp":"%s"}\n' \
    "$(IFS=,; echo "${before[*]}")" \
    "$(IFS=,; echo "${after[*]}")" \
    "$(IFS=,; echo "${added[*]}")" \
    "$(date '+%Y-%m-%d %H:%M:%S')" > "$REPORT_PATH"

echo "Relatório salvo em $REPORT_PATH"
