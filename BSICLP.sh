#!/bin/bash
REPORT_PATH="languages_report_solaris.json"
declare -A CMDS=(
    ["Python"]="python3 --version|pkg update python3|pkg install python3"
    ["Node.js"]="node --version|pkg update nodejs|pkg install nodejs"
    ["Java"]="java -version|pkg update openjdk|pkg install openjdk"
    ["Go"]="go version|pkg update go|pkg install go"
    ["PHP"]="php -version|pkg update php|pkg install php"
    ["Ruby"]="ruby -v|pkg update ruby|pkg install ruby"
    [".NET SDK"]="dotnet --version|pkg update dotnet|pkg install dotnet"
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
