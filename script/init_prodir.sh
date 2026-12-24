product=$1 #产品目录名
language=$2   #中文目录
version=$3  #创建的版本号目录


[[ -z ${product} || -z ${version} || -z ${language} ]]  && echo "请设定配置" && exit 1

if [[ ${language} == "EN" ]];then
    placeholder="Coming soon"
else
    placeholder="敬请期待"
fi

product_dir="${version} ErrorCode ReleaseNotes"
product_file="Vedios.md GithubContributorGuide.md"
version_dir="APIDocs Architecture Operation UserGuide"
userguide_dir="Advantage ProductArchitecture Conclusion FAQ Feature Introduce QuickStart UserCase asserts Term"
summary="# Summary \n\n## $product"
DIR=$(cd `dirname $(readlink -f $0)` && cd ../${language} && pwd)

function init(){
    cd ${DIR}
    [ -d ${product} ] && echo "改产品已经存在" && exit 1  
    mkdir ${product}
    for i in ${product_file}
        do 
            echo "${placeholder}" >> ${product}/$i
        done
    for i in ${product_dir}
        do 
            mkdir -p ${product}/${i}
            if  [[ $i == "ReleaseNotes" ]];then
                echo "${placeholder}" >> ${product}/${i}/ReleaseNotes.md
            elif [[ $i == "ErrorCode" ]];then
                echo "${placeholder}" >> ${product}/${i}/${product}.md
            elif [[ $i == ${version} ]];then
            cat >> ${product}/${version}/SUMMARY.md <<-EOF
$(echo -e ${summary})
EOF
                for j in ${version_dir}
                    do 
                        mkdir -p ${product}/${version}/${j}
                        if [[ $j == "UserGuide" ]];then
                            for k in ${userguide_dir}
                                do 
                                     mkdir -p ${product}/${version}/${j}/${k}
                                     echo "${placeholder}" >> ${product}/${version}/${j}/${k}/README.md
                                done
                        else
                            if [[ $j == "Architecture" ]];then
                            cat >> ${product}/${version}/${j}/SUMMARY.md <<-EOF
$(echo -e "# Summary \n\n## $j")
EOF
                            fi
                            if [[ $j == "Operation" ]];then
                                cat >> ${product}/${version}/${j}/SUMMARY.md <<-EOF 
$(echo -e "# Summary \n\n## $j")
EOF
                            fi
                            echo "${placeholder}" >> ${product}/${version}/${j}/README.md
                        fi
                    done
            fi 
        done
}

init
