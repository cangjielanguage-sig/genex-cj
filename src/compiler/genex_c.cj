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
package genex.compiler
import genex.compiler.parser_param.{ ASTParam }
import genex.compiler.ast.{ NodeRoot }
import genex.compiler.parser.{ Parser }
import genex.global.{ CmdManager }
import genex.config.{ C_CHAR_MAX }
import genex.utile.{ Char32,string2U32string }
import std.collection.{ ArrayList }

/**
*  @brief 编译器
*/
public class GenexC
{
    private let cmd:CmdManager;
    private let astp:ASTParam;
    private let gmr:Parser;
    private let astRoot:?NodeRoot;
    

    /**
     *  @brief 编译规则
     *  @param rule 规则描述文本
     *  @param DotMax .的字符最大生成值
     *  @param RandomMaxLen * + {*,} 的最大随机生成数
     */
    public init(rule:String,dotMax!:Char32 = C_CHAR_MAX,randomMaxLen!:Int64 = 10/*SIZE_MAX*/){
        this.cmd = CmdManager();
        this.gmr = Parser(this.cmd,string2U32string(rule));
        this.astp = ASTParam(this.cmd,this.gmr,rule,dotMax,randomMaxLen);
        this.astRoot = this.gmr.generateAST(this.astp);
        if(!this.astRoot.isNone() && !this.astp.errorMgr.haveError()){
            this.astRoot.getOrThrow().execute(this.astp);
        }
    };

    /**
     *  @brief 获取编译结果(指令集)
     *  @return 指令集合内容引用
     *  @note !!! 当本部分返回值被 GenexR 对象捕获后，指令集由 GenexR 托管，本类内失去编译结果信息
     */
    public func getByteCode():CmdManager{
        return  this.cmd;
    }
    /**
     *  @brief 获取编译结果(字节码)
     *  @return 字节码内容
     *  @note !!! 本部分内容不会托管指令集，可以反复生成
     */
    public func getStrCode():String{
        return this.cmd.getData2Str();
    }
    /**
     *  @brief 获取编译错误信息(字符串)
     *  @return 编译错误信息，字符串内容
     */
    public func getErrorInfo():String{
        var tmp:String = "";
        while (this.gmr.haveError()){
            //翻转顺序
            tmp += this.gmr.getErrorInfo().getOrThrow();
        }
        return tmp;
    }
    /**
     *  @brief 获取编译错误信息(错误位置,错误类型)
     *  @return (错误位置,错误类型)
     */
    public func getError():Array<(Int64,Int64)>{
        let tmp:ArrayList<(Int64,Int64)> = ArrayList<(Int64,Int64)>();
        while (this.gmr.haveError()){
            //翻转顺序
            tmp.add(this.gmr.getError().getOrThrow());
        }
        return tmp.toArray();
    }
};