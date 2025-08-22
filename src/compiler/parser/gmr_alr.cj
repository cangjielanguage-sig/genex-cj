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
import genex.compiler.ast.{ Expression,NodeALR }
import genex.compiler.semantics.{ semanticsAlr }
import genex.compiler.generate.{ generateAlr }
import genex.compiler.lex.{ Token,TokenType }

protected func createAlr(psobj:ASTParam):Option<Expression>{
    let gmrObj:Parser = (psobj.gmrObj as Parser).getOrThrow()
    let eTmp:NodeALR = NodeALR(semanticsAlr,generateAlr);
    var tk:Token = Token();
    if(gmrObj.nextToken(tk)){eTmp.setPos(Int64(tk.pos));// <
        var tmp:?Expression = None;
        while(gmrObj.peekToken(tk) && tk.tkType != TokenType.GE_ABR){
            if(tk.tkType == TokenType.GE_COM && gmrObj.nextToken(tk)){
                //出现 , 自动过滤
                continue;
            }
            tmp = gmrObj.parserExpression();
            if(tmp.isNone()){
                //出现空语句，意味着底层构建出现错误
                continue;
            }
            eTmp.mExpressions.add(tmp.getOrThrow());
        }
        if(eTmp.mExpressions.size == 0){
            //错误 <> 不能留空
            psobj.errorMgr.pushError((eTmp.getPos(),9));
        }
        if(!(tk.tkType == TokenType.GE_ABR && gmrObj.nextToken(tk))){
            //错误 <> 未封闭
            psobj.errorMgr.pushError((Int64(tk.pos),10));
        }
    }
    
    return eTmp;
}