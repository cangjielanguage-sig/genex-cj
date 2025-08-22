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
import genex.compiler.ast.{ Expression,NodeLimit }
import genex.compiler.semantics.{ semanticsLimit }
import genex.compiler.generate.{ generateLimit }
import genex.compiler.lex.{ Token,TokenType }

protected func createLimit(psobj:ASTParam,lv:Expression):Option<Expression>{
    let gmrObj:Parser = (psobj.gmrObj as Parser).getOrThrow()
    let eTmp:NodeLimit = NodeLimit(semanticsLimit,generateLimit);
    let tk:Token = Token();
    if(gmrObj.nextToken(tk)){eTmp.setPos(Int64(tk.pos));// + * ?
        match (tk.tkType)
        {
        case TokenType.GE_ADD => {=>
                eTmp.minLen = 1;eTmp.maxLen = psobj.randomMaxLen;
            }()
        case TokenType.GE_MUL => {=>
                eTmp.minLen = 0;eTmp.maxLen = psobj.randomMaxLen;
            }()
        case TokenType.GE_QUE => {=>
                eTmp.minLen = 0;eTmp.maxLen = 1;
            }()
        case _ => ()
        }
        eTmp.lv = lv;
    }
    
    return eTmp;
}