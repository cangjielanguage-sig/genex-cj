/**
 * Copyright 2025 RaoZiJun
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *    http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 *
 * Runtime Library Exception to the Apache 2.0 License:
 *
 * As an exception, if you use this Software to compile your source code and
 * portions of this Software are embedded into the binary product as a result,
 * you may redistribute such product without providing attribution as would
 * otherwise be required by Sections 4(a), 4(b) and 4(d) of the License.
 */
package genex.runtime
import genex.config.{ C_CHAR_MAX }
import genex.runtime.fun_mgr.{ FunMgr,FunType }
import genex.runtime.param.{ runtimeParam }
import genex.runtime.execute.{ exeRun }
import genex.global.{ CmdManager }
import genex.utile.{ U32string,initU32str,RcgRandom,string2U32string }



let funs:FunMgr = FunMgr();
/**
*  @brief 运行时
*/
public class GenexR{
    //指令集
    private var cmd:CmdManager;
    private let runParam:runtimeParam;
    private var seed:UInt32 = 0;
    private var offset:UInt32 = 0;

    /**
     *  @brief 创建执行对象
     *  @param strCode 字节码
     *  @param MaxCharv 最大字符范围
     *  @param seedv 随机种子
     */
    public init(strCode:String){
        this.cmd = CmdManager(strCode);
        this.seed = 0;
        this.runParam = runtimeParam(funs,this.cmd,seed,C_CHAR_MAX);
    }
    /**
     *  @brief 创建执行对象
     *  @param cmdr 指令集
     *  @param MaxCharv 最大字符范围
     *  @param seedv 随机种子
     */
    public init(cmdr:CmdManager){
        this.cmd = cmdr
        this.seed = 0;
        this.runParam = runtimeParam(funs,this.cmd,seed,C_CHAR_MAX);
    }
    /**
     *  @brief 根据内部指令生成随机数据
     *  @return 返回随机生成的数据
     *  @note 本方法根据种子生成稳定的随机数据，种子相同，随机出的数据相同
     */
    public func generate():U32string{
        this.runParam.reset();//初始化生成状态
        exeRun(this.runParam);
        let tmp:U32string = initU32str();
        for(element in this.runParam.stack){
            tmp.add(all:(element.ptr as U32string).getOrThrow())
        }
        this.runParam.stack.clear();
        return tmp;
    }
    /**
     *  @brief 根据内部指令生成随机数据
     *  @return 返回随机生成的数据
     *  @note 本方法根据种子生成每次都随机的随机数据，种子和执行次数都相同时，随机出的数据也相同
     */
    public func generateRandom():U32string{
        this.offset += UInt32(this.runParam.i);
        this.runParam.random = RcgRandom(this.offset + this.seed);
        this.runParam.reset();
        exeRun(this.runParam);
        let tmp:U32string = initU32str();
        for(element in this.runParam.stack){
            tmp.add(all:(element.ptr as U32string).getOrThrow())
        }
        this.runParam.stack.clear();
        return tmp;
    }
    /**
     *  @brief 向内部注册函数
     *  @param funName 函数名
     *  @param fun 函数体
     *  @param mandatory 是否强制执行 false:若函数名已被注册，则本函数注册失败返回false 
     *  @return 成功/失败
     */
    public static func registerFun(funName:String,fun:FunType,mandatory!:Bool = false):Bool{
        return funs.registerFun(string2U32string(funName),fun,mandatory:mandatory);
    }
    /**
     *  @brief 向内部注册函数
     *  @param funName UTF-32函数名
     *  @param fun 函数体
     *  @param mandatory 是否强制执行 false:若函数名已被注册，则本函数注册失败返回false 
     *  @return 成功/失败
     */
    public static func registerFun(funName:U32string,fun:FunType,mandatory!:Bool = false):Bool{
        return funs.registerFun(funName,fun,mandatory:mandatory);
    }
    /**
     *  @brief 取消注册的函数
     *  @param funName 函数名
     */
    public static func unRegisterFun(funName:String){
        return funs.unRegisterFun(string2U32string(funName));
    }
    /**
     *  @brief 取消注册的函数
     *  @param funName UTF-32函数名
     */
    public static func unRegisterFun(funName:U32string){
        return funs.unRegisterFun(funName);
    }
    /**
     *  @brief 释放所有注册的函数
     */
    public static func clearFun(){
        return funs.clear();
    }
};
