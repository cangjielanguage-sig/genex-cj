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
package genex.compiler.parser_param
import genex.global.{ CmdManager }
import genex.utile.{ ErrorMgr }

protected type ErrorInfo = (/*pos*/Int64,/*errorType*/Int64);
type ErrorInfo2Str = (einfo:ErrorInfo)->String;

protected class ASTParam{
    private var info2StrFun:ErrorInfo2Str;
    protected init(cmd:CmdManager,gmr:Any/*Parser*/,rule:String,dotMax:UInt32,RandomMaxLen:Int64,fun!:Option<ErrorInfo2Str> = None){
        this.cmdObj = cmd;
        this.gmrObj = gmr;
        this.dotMax = dotMax;
        this.randomMaxLen = RandomMaxLen;
        if(!fun.isNone()){
            this.info2StrFun = fun.getOrThrow();
        }else{
            this.info2StrFun = { einfo:ErrorInfo =>
                var adds:String = rule;
                adds += '\n';
                for(i in 0..einfo[0]){
                    adds += ' ';
                }
                adds += "^ --- // ERR: ";
                adds += einfo[1].toString();
                return adds;
            }
        }
        this.errorMgr = ErrorMgr<ErrorInfo,ErrorInfo2Str>(this.info2StrFun);
    }

    protected let gmrObj:Any/*Parser*/;
    protected let cmdObj:CmdManager;

    protected var blrCount:Int64 = 0;

    protected var dotMax:UInt32;//. 最大能生成的字符值
    protected var randomMaxLen:Int64;//* + {*,} 最大能生成的数量
    protected let errorMgr:ErrorMgr<ErrorInfo,ErrorInfo2Str>;
    //状态重置
    protected func reset(){ this.errorMgr.clear();this.cmdObj.clear();this.blrCount = 0; }
}