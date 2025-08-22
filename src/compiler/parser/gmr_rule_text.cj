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
import genex.compiler.ast.{ Expression,NodeRuleText }
import genex.compiler.semantics.{ semanticsRuleText }
import genex.compiler.generate.{ generateRuleText }
import genex.compiler.lex.{ Token,TokenType }
import genex.utile.{ TextRange }
import genex.config.{ C_CHAR_MAX }

protected func createRuleText(psobj:ASTParam):Option<Expression>{
    let gmrObj:Parser = (psobj.gmrObj as Parser).getOrThrow()
    let eTmp:NodeRuleText = NodeRuleText(semanticsRuleText,generateRuleText);
    let tk:Token = Token();
    if(gmrObj.nextToken(tk)){eTmp.setPos(Int64(tk.pos));
        eTmp.mRtext = match (tk.tkType){
            case TokenType.GE_DOT => TextRange(0,psobj.dotMax);
            case TokenType.GE_STRR => TextRange(tk.str);//字符串范围
            case TokenType.GE_IDw => TextRange(//[0-9A-Z_a-z]
                    [
                        (48/*'0'*/,57/*'9'*/),
                        (65/*'A'*/,90/*'Z'*/),
                        (95/*'_'*/,95/*'_'*/),
                        (97/*'a'*/,122/*'z'*/)
                    ]
                );
            case TokenType.GE_IDW => !TextRange(//[^A-Za-z0-9_]
                    [
                        (48/*'0'*/,57/*'9'*/),
                        (65/*'A'*/,90/*'Z'*/),
                        (95/*'_'*/,95/*'_'*/),
                        (97/*'a'*/,122/*'z'*/)
                    ]
                );
            case TokenType.GE_IDd => TextRange(48/*'0'*/,57/*'9'*/);//[0-9]
            case TokenType.GE_IDD => TextRange(//[^0-9]
                    [
                        (0,47/*U'0' - 1*/),
                        (58/*U'9' + 1*/,C_CHAR_MAX)
                    ]
                );
            case TokenType.GE_IDs => TextRange(9/*\t*/,13/*\r*/);//[\f\n\r\t\v]
            case TokenType.GE_IDS => TextRange(//[^\f\n\r\t\v]
                    [
                        (0,8/*U'\t' - 1*/),
                        (14/*U'\r' + 1*/,C_CHAR_MAX)
                    ]
                );
            case _ => TextRange([])
        }
    }
    
    return eTmp;
}