#!/system/bin/sh

# 配置
MAPPING_FILE="appfilter.txt"
SOURCE_DIR="."
OUTPUT_DIR="icon_output"

# 创建输出目录
mkdir -p "$OUTPUT_DIR"

# 检查映射表
if [ ! -f "$MAPPING_FILE" ]; then
    echo "未找到映射表：$MAPPING_FILE"
    exit 1
fi

# 逐行读取映射关系
while IFS='=' read -r image_name package_name; do
    # 跳过空行和注释
    [ -z "$image_name" ] && continue
    case "$image_name" in
        \#*) continue ;;
    esac

    # 去除首尾空格
    image_name=$(echo "$image_name" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
    package_name=$(echo "$package_name" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')

    # 查找对应图片
    found=""
    for ext in png webp jpg jpeg; do
        if [ -f "$SOURCE_DIR/$image_name.$ext" ]; then
            found="$SOURCE_DIR/$image_name.$ext"
            break
        fi
    done

    if [ -z "$found" ]; then
        echo "跳过：找不到图片 $image_name"
        continue
    fi

    # 复制并重命名为包名
    ext="${found##*.}"
    cp "$found" "$OUTPUT_DIR/$package_name.$ext"
    echo "已生成：$package_name.$ext"

done < "$MAPPING_FILE"

echo "处理完成，输出目录：$OUTPUT_DIR"
