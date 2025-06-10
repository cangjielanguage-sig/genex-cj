# Genex设计

## 描述
    Genex采用嵌入语言的编译运行前后端分离形式设计，旨在为开发者提供独立的编译与运行能力。可以说Genex是一个数据生成垂直领域内的简易的脚本语言。

## GenexC design API

### 类描述
    GenexC类是Genex_CJ的编译类，通过向其中提供生成表达式字符串，就可以得到编译后的中间代码或临时对象。
### 类API
```cangjie

public class GenexC
{
    /// @brief 编译规则
    /// @param rule 规则描述文本
    /// @param DotMax .的字符最大生成值
    /// @param RandomMaxLen * + {*,} 的最大随机生成数
    public init(rule:String,dotMax!:Char32 = C_CHAR_MAX,randomMaxLen!:Int64 = 10/*SIZE_MAX*/);

    /// @brief 获取编译结果(指令集)
    /// @return 指令集合内容引用
    /// @note !!! 当本部分返回值被 GenexR 对象捕获后，指令集由 GenexR 托管，本类内失去编译结果信息
    public func getByteCode():CmdManager;

    /// @brief 获取编译结果(字节码)
    /// @return 字节码内容
    /// @note !!! 本部分内容不会托管指令集，可以反复生成
    public func getStrCode():String;

    /// @brief 获取编译错误信息(字符串)
    /// @return 编译错误信息，字符串内容
    public func getErrorInfo():String;

    /// @brief 获取编译错误信息(错误位置,错误类型)
    /// @return (错误位置,错误类型)
    public func getError():Array<(Int64,Int64)>;
};

```

## GenexR design API

### 类描述
    GenexR类是Genex_CJ的执行类，通过向其中提供中间代码或临时对象，就可以得到生成表达式的生成结果。
### 类API
```cangjie

public class GenexR{
    /// @brief 创建执行对象
    /// @param strCode 字节码
    /// @param MaxCharv 最大字符范围
    /// @param seedv 随机种子
    public init(strCode:String);

    /// @brief 创建执行对象
    /// @param cmdr 指令集
    /// @param MaxCharv 最大字符范围
    /// @param seedv 随机种子
    public init(cmdr:CmdManager);

    /// @brief 根据内部指令生成随机数据
    /// @return 返回随机生成的数据
    /// @note 本方法根据种子生成稳定的随机数据，种子相同，随机出的数据相同
    public func generate():U32string;

    /// @brief 根据内部指令生成随机数据
    /// @return 返回随机生成的数据
    /// @note 本方法根据种子生成每次都随机的随机数据，种子和执行次数都相同时，随机出的数据也相同
    public func generateRandom():U32string;

    /// @brief 向内部注册函数
    /// @param funName 函数名
    /// @param fun 函数体
    /// @param mandatory 是否强制执行 false:若函数名已被注册，则本函数注册失败返回false 
    /// @return 成功/失败
    public static func registerFun(funName:String,fun:FunType,mandatory!:Bool = false):Bool;
    public static func registerFun(funName:U32string,fun:FunType,mandatory!:Bool = false):Bool;

    /// @brief 取消注册的函数
    /// @param funName 函数名
    public static func unRegisterFun(funName:String);
    public static func unRegisterFun(funName:U32string);

    /// @brief 释放所有注册的函数
    public static func clearFun();
};


```