## Class GenexR API

### 创建执行对象
```cangjie
/// @brief 创建执行对象
/// @param strCode 字节码
/// @param MaxCharv 最大字符范围
/// @param seedv 随机种子
public init(strCode:String);
```
### 创建执行对象
```cangjie
/// @brief 创建执行对象
/// @param cmdr 指令集
/// @param MaxCharv 最大字符范围
/// @param seedv 随机种子
public init(cmdr:CmdManager);
```
### 根据内部指令生成随机数据
```cangjie
/// @brief 根据内部指令生成随机数据
/// @return 返回随机生成的数据
/// @note 本方法根据种子生成稳定的随机数据，种子相同，随机出的数据相同
public func generate():U32string;
```
### 根据内部指令生成随机数据
```cangjie
/// @brief 根据内部指令生成随机数据
/// @return 返回随机生成的数据
/// @note 本方法根据种子生成每次都随机的随机数据，种子和执行次数都相同时，随机出的数据也相同
public func generateRandom():U32string;
```
### 向内部注册函数
```cangjie
/// @brief 向内部注册函数
/// @param funName 函数名
/// @param fun 函数体
/// @param mandatory 是否强制执行 false:若函数名已被注册，则本函数注册失败返回false 
/// @return 成功/失败
public static func registerFun(funName:String,fun:FunType,mandatory!:Bool = false):Bool;
public static func registerFun(funName:U32string,fun:FunType,mandatory!:Bool = false):Bool;
```
### 取消注册的函数
```cangjie
/// @brief 取消注册的函数
/// @param funName 函数名
public static func unRegisterFun(funName:String);
public static func unRegisterFun(funName:U32string);
```
### 释放所有注册的函数
```cangjie
/// @brief 释放所有注册的函数
public static func clearFun();
```