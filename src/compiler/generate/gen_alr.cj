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
import genex.compiler.ast.{ Node,Expression,NodeType,NodeALR,NodeStr }
import genex.utile.{ U32string }
import genex.global.{ CmdCall }
import std.collection.{ ArrayList }

public func generateAlr(astp:ASTParam,nd:Node,step:Int64){
    let nNode:NodeALR = (nd as NodeALR).getOrThrow();

    //生成函数调用命令
    let strv:ArrayList<U32string> = ArrayList<U32string>();
    for (i in 0..nNode.mExpressions.size){
        if(nNode.mExpressions[i].getType() == NodeType.NODE_CSTR){
            strv.append((nNode.mExpressions[i] as NodeStr).getOrThrow().value);
        }
    }
    //插入一个函数执行指令
    astp.cmdObj.append(CmdCall(strv.toArray()));
}