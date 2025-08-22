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
import genex.compiler.ast.{ Expression,NodeNum }
import genex.compiler.semantics.{ semanticsNum }
import genex.compiler.generate.{ generateNum }
import genex.compiler.lex.{ Token,TokenType }
import genex.utile.{ u32string2String }
import std.convert.{ Parsable }

protected func createNum(psobj:ASTParam):Option<Expression>{
    let gmrObj:Parser = (psobj.gmrObj as Parser).getOrThrow()
    let eTmp:NodeNum = NodeNum(semanticsNum,generateNum);
    let tk:Token = Token();
    if(gmrObj.nextToken(tk)){eTmp.setPos(Int64(tk.pos) - tk.str.size + 1);
        eTmp.value = Int64.parse(u32string2String(tk.str))
    }
    
    return eTmp;
}