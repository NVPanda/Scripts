#!/bin/bash
REPORT_PATH="languages_report_linux.json"
declare -A CMDS=(
    ["Python"]="python3 --version|sudo apt-get install --only-upgrade python3|sudo apt-get install python3"
    ["Node.js"]="node --version|sudo apt-get install --only-upgrade nodejs|sudo apt-get install nodejs"
    ["Java"]="java -version|sudo apt-get install --only-upgrade default-jdk|sudo apt-get install default-jdk"
    ["Go"]="go version|sudo apt-get install --only-upgrade golang|sudo apt-get install golang"
    ["PHP"]="php -version|sudo apt-get install --only-upgrade php|sudo apt-get install php"
    ["Ruby"]="ruby -v|sudo apt-get install --only-upgrade ruby|sudo apt-get install ruby"
    [".NET SDK"]="dotnet --version|sudo apt-get install --only-upgrade dotnet-sdk-8.0|sudo apt-get install dotnet-sdk-8.0"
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