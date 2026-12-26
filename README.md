# 基于 AI 的 APK 图标包转手机主题文件的方法

## 1. 准备工具和素材

准备以下内容：

- MT 管理器
- 一个 APK 图标包
- 手机主题模板，或主题商店对应的图标目录
- 文本编辑器
- 可选：AI 工具，用于整理映射表、检查脚本和优化说明

如果目标是荣耀、小米、OPPO、vivo 等系统主题，需要先确认对应主题包的目录结构、图标命名规则和打包格式。不同系统的主题格式可能不一样，不能直接通用。

## 2. 提取 APK 中的图片资源

使用 MT 管理器打开图标包 APK，进入：

``` text
/res/
```
 
把里面的图标图片提取出来。常见格式包括：
 
``` text 
.png
.webp
.jpg
```
 
建议按以下方式整理：
 
``` text
  
icon/
├── com.example.app1.png
├── com.example.app2.webp
├── 包名(com...)+后缀(png...)
└── ...
```
 
如果图片分布在不同的 drawable-xxxhdpi、drawable-xxhdpi 等目录中，可以先统一复制到一个文件夹，避免重复文件和目录层级混乱。
 
## 3. 查看 XML 中的图标对应关系
 
在 APK 中找到图标包使用的 XML 配置文件，通常位于：
 
``` text
  
res/xml/

 ```
也可能在  assets/  或其他目录中。
 
打开 XML 后，重点查找类似下面的内容：
 
```xml
  
<item
    android:component="com.example.app"
    android:drawable="@drawable/icon_name" />
```
 
其中：
 
-  com.example.app  是应用包名
-  icon_name  是 APK 中图片资源的名称
-  @drawable/icon_name  表示对应的图片资源
 
如果 XML 中没有直接显示图片文件名，就需要根据  drawable  资源名称、资源 ID 或图标包的配置规则继续查找。
 
## 4. 建立文件名和包名的对照表
 
新建一个 TXT 文件，例如：
 
```text
  
appfilter.txt
```
 
每行写一组映射关系，格式可以统一为：
 
```text
  
图片文件名=应用包名
```
 
例如：
 
```text
  
icon_001=com.tencent.mm
icon_002=com.tencent.mobileqq
icon_003=com.android.settings
```
 
如果图片后缀不固定，也可以只写图片主名，让脚本自动匹配  .png 、 .webp 、 .jpg  等格式。
 
建议先整理一小部分测试，确认命名和路径没有问题后，再批量处理全部图标。
 
## 5. 编写 Shell 脚本
 
在 TXT 对照表和图片文件夹放在同一目录后，创建一个  .sh  脚本。
 
下面是一个基础版本，会根据映射表把图片复制并改成“包名.后缀”的形式：
 
# ！！！
# - 代码不唯一，有变动自行ai
可下载：[1.sh(name.sh)](https://github.com/xiaocheng00001/apk-icon-theme/blob/ae12063983b5a5b7517f86e04c7bff27043ddb93/1.sh)

``` bash
  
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

```
 
如果同一个包名对应多个图片，脚本目前只会保留最后一次复制的文件。需要保留多个版本时，可以在输出文件名中加入序号，或者让映射表使用不同的目标名称。
 
## 6. 处理特殊情况
 
图片后缀不同
 
如果同一个资源可能是  .png  或  .webp ，脚本需要自动判断后缀。上面的示例已经支持常见后缀。
 
一个图片对应多个包名
 
如果一张图标需要给多个应用使用，可以在映射表中写多行：
 
``` text
  
icon_001=com.example.app1
icon_001=com.example.app2
```
 
脚本会分别复制成不同包名的文件。
 
多个图片对应同一个包名
 
如果一个包名有多个候选图标，需要人工选择最终使用的图片，或者在脚本中加入优先级规则。
 
包名包含特殊字符
 
包名一般只包含字母、数字、点和下划线，正常情况下不需要额外转义。但如果映射表中出现空格、引号、中文或其他特殊字符，需要先清理。
 
## 7. 生成主题图标目录
 
脚本运行完成后，会得到类似下面的目录：
 
``` text
  
icon_output/
├── com.tencent.mm.png
├── com.tencent.mobileqq.webp
├── com.android.settings.png
└── ...
```
 
然后按照目标主题的要求，把这些文件放入对应位置。常见位置可能是：
 
```text
  
icon/
icons/
drawable/
res/drawable-xxhdpi/
```
 
具体路径取决于手机品牌、主题格式和主题商店的规范。
 
如果主题要求图标必须是 PNG，而原始文件是 WebP，需要使用图片转换工具批量转换。如果主题要求固定尺寸，还需要统一缩放或裁切。
 
## 8. 打包主题文件
 
确认图标名称、目录结构和主题配置文件都正确后，将主题目录压缩成 ZIP。
 
在 MT 管理器中可以直接选中需要打包的文件或文件夹，然后选择压缩。压缩时注意：
 
- 不要把外层多余的文件夹一起打包
- 主题配置文件应位于压缩包要求的根目录
- 文件名不要随意修改
- 如果目标系统要求签名，需要使用对应签名工具重新签名
 
部分品牌的主题包还需要修改 
``` 
manifest.xml、
theme.xml、
description.xml
或其他配置文件，不能只替换图标。
 ```
## 9. 测试和修复
 
先在本地安装或导入主题，检查以下内容：
 
- 图标是否正常显示
- 应用包名是否匹配
- 是否存在重复图标
- 是否有图标缺失
- 图标尺寸是否变形
- 主题是否能正常应用
- 系统更新后是否仍兼容
 
如果某个应用没有显示自定义图标，优先检查：
 
1. 包名是否拼写正确
2. 图片后缀是否符合要求
3. 图片是否放在正确目录
4. 主题配置中是否声明了该图标
5. 是否需要重新打包或签名
6. 是否需要重启桌面或清除主题缓存
 
## 10. 使用 AI 辅助处理
 
AI 可以帮助完成以下工作：
 
- 检查 XML 中的包名和资源名是否对应
- 生成或修复 Shell 脚本
- 批量整理映射表
- 检查重复包名、缺失图片和错误后缀
- 生成 README、使用说明和更新日志
- 根据报错信息排查主题打包问题
 
但 AI 不能保证自动识别所有图标配置。对于复杂的图标包，仍需要人工核对 XML、资源 ID、主题目录和系统兼容性。
 
## 11. 注意事项
 
- 只处理自己拥有使用权或允许二次修改的图标资源
- 不要上传包含个人信息、密钥、账号配置的文件
- 不同手机品牌的主题格式和签名规则不同
- 系统更新后，主题目录、图标命名规则或签名要求可能发生变化
- 批量替换前建议备份原主题和原始图标
- 如果主题商店有审核机制，不要直接上传侵权、付费或未经授权的图标包


### *本文档仅作为分享，如果对你有问题或更好的建议欢迎提出方案与我取得联系：*
``` test
Email：shenjiacheng0206@qq.com

开头请注明来意，欢迎互相交流～
```

```
      ・♡。　 ・ﾟ♡.。
  ♡゜      ﾟ♡゜    ♡
♡*　　　　　　　  ﾟ♡
 ♡。                ♡
　 ♡。　　　　 。♡゜
　　゜♡;　　   ♡゜
　　　　 ﾟ♡゜
　　       /)_/)n
         ( ˶ᵒ̴̶̷̤ꈊ˂̶̤̀˵) ✧ 
　       /u     ﾉ
          しーJ
          
```
