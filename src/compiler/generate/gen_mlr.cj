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
package genex.compiler.generate
import genex.compiler.parser_param.{ ASTParam }
import genex.compiler.ast.{ Node,Expression,NodeType,NodeMLR,NodeRuleText,NodeSub }
import genex.utile.{ U32string,TextRange }
import genex.global.{ VM_CMD,CmdBase,CmdPushRange}
import std.collection.{ ArrayList }

protected func generateMlr(astp:ASTParam,nd:Node,step:Int64){
    let nNode:NodeMLR = (nd as NodeMLR).getOrThrow();

    var tmp:TextRange = TextRange([]);
    for (i in 0..nNode.mExpressions.size){
        if(nNode.mExpressions[i].getType() == NodeType.NODE_RTXT){
            tmp = tmp + (nNode.mExpressions[i] as NodeRuleText).getOrThrow().mRtext.getOrThrow()
        }else if(nNode.mExpressions[i].getType() == NodeType.NODE_SUB){
            tmp = tmp + (nNode.mExpressions[i] as NodeSub).getOrThrow().mRtext
        }
    }
    if(nNode.reversal){ tmp = !tmp }
    //范围入栈
    astp.cmdObj.append(CmdPushRange(tmp));
    //生成一次前面的内容
    astp.cmdObj.append(CmdBase(VM_CMD.CMD_GENERATE));
}