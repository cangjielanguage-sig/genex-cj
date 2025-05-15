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
package genex.compiler.parser
import genex.compiler.parser_param.{ ASTParam }
import genex.compiler.ast.{ Expression,NodeLLR,ENodeLLRMode }
import genex.compiler.semantics.{ semanticsLlr }
import genex.compiler.generate.{ generateLlr }
import genex.compiler.lex.{ Token,TokenType }
import genex.utile.{ u32string2String }
import std.convert.{ Parsable }

public func createLlr(psobj:ASTParam,lv:Expression):Option<Expression>{
    let gmrObj:Parser = (psobj.gmrObj as Parser).getOrThrow()
    let eTmp:NodeLLR = NodeLLR(semanticsLlr,generateLlr);
    eTmp.lv = lv;
    var tk:Token = Token();
    if(gmrObj.nextToken(tk)){eTmp.setPos(Int64(tk.pos));// {
        var min:UInt32 = 0;
        var max:UInt32 = 0xFFFFFFFF;

        if(gmrObj.peekToken(tk) && tk.tkType == TokenType.GE_COM && gmrObj.nextToken(tk)){// ,
            if(gmrObj.peekToken(tk) && tk.tkType == TokenType.GE_NUM && gmrObj.nextToken(tk)){// Num
                max = UInt32.parse(u32string2String(tk.str))
                //{,num}
                eTmp.minLen = Int64(min);
                eTmp.maxLen = Int64(max);
            }else{
                //错误 应该为数值
                psobj.errorMgr.pushError((eTmp.getPos(),3));
            }
        }else if(gmrObj.peekToken(tk) && tk.tkType == TokenType.GE_NUM && gmrObj.nextToken(tk)){// Num
            min = UInt32.parse(u32string2String(tk.str))
            if(gmrObj.peekToken(tk) && tk.tkType == TokenType.GE_COM && gmrObj.nextToken(tk)){// ,
                if(gmrObj.peekToken(tk) && tk.tkType == TokenType.GE_NUM && gmrObj.nextToken(tk)){// Num
                        max = UInt32.parse(u32string2String(tk.str))
                        //指定 {num,num}
                        if(min > max){
                            let tmp:UInt32 = min;
                            min = max;
                            max = tmp;
                        }
                        eTmp.minLen = Int64(min);
                        eTmp.maxLen = Int64(max);
                }else{
                    //指定 {num,}
                    //{num,}允许保留一个无效
                    eTmp.minLen = Int64(min);
                    eTmp.maxLen = Int64(psobj.randomMaxLen);
                    if(eTmp.minLen > eTmp.maxLen){
                        let tmp = eTmp.minLen;
                        eTmp.minLen = eTmp.maxLen;
                        eTmp.maxLen = tmp;
                    }
                }
            }else if(gmrObj.peekToken(tk) && tk.tkType == TokenType.GE_TIL && gmrObj.nextToken(tk)){// ~
                eTmp.mod = ENodeLLRMode.Tilde // {~} 模式
                if(gmrObj.peekToken(tk) && tk.tkType == TokenType.GE_NUM && gmrObj.nextToken(tk)){// Num
                    max = UInt32.parse(u32string2String(tk.str))
                    //指定 {num~num}
                    if(min > max){
                        let tmp:UInt32 = min;
                        min = max;
                        max = tmp;
                    }
                    eTmp.minLen = Int64(min);
                    eTmp.maxLen = Int64(max);
                }else{
                    //错误 应该为数值
                    psobj.errorMgr.pushError((Int64(tk.pos),3));
                }
            }else{
                //不报错，忽略
                //{num} // 固定次数值
                eTmp.minLen = Int64(min);
                eTmp.maxLen = Int64(min);
            }
        }else{
            //错误 应该为数值
            psobj.errorMgr.pushError((eTmp.getPos(),3));
        }
        if(gmrObj.peekToken(tk) && !(tk.tkType == TokenType.GE_LBR && gmrObj.nextToken(tk))){
            //错误 {} 未封闭
            psobj.errorMgr.pushError((Int64(tk.pos),2));
        }
    }
    return eTmp;
}