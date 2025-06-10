## Class GenexC API

### 编译规则
```cangjie
/// @brief 编译规则
/// @param rule 规则描述文本
/// @param DotMax .的字符最大生成值
/// @param RandomMaxLen * + {*,} 的最大随机生成数
public init(rule:String,dotMax!:Char32 = C_CHAR_MAX,randomMaxLen!:Int64 = 10/*SIZE_MAX*/);
```
### 获取编译结果(指令集)
```cangjie
/// @brief 获取编译结果(指令集)
/// @return 指令集合内容引用
/// @note !!! 当本部分返回值被 GenexR 对象捕获后，指令集由 GenexR 托管，本类内失去编译结果信息
public func getByteCode():CmdManager;
```
### 获取编译结果(字节码)
```cangjie
/// @brief 获取编译结果(字节码)
/// @return 字节码内容
/// @note !!! 本部分内容不会托管指令集，可以反复生成
public func getStrCode():String;
```
### 获取编译错误信息(字符串)
```cangjie
/// @brief 获取编译错误信息(字符串)
/// @return 编译错误信息，字符串内容
public func getErrorInfo():String;
```
### 获取编译错误信息(错误位置,错误类型)
```cangjie
/// @brief 获取编译错误信息(错误位置,错误类型)
/// @return (错误位置,错误类型)
public func getError():Array<(Int64,Int64)>;
```