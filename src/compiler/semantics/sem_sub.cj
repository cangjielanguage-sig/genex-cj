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
package genex.compiler.semantics
import genex.compiler.parser_param.{ ASTParam }
import genex.compiler.ast.{ Node,NodeSub,NodeType }

protected func semanticsSub(astp:ASTParam,nd:Node):Bool{
    /*//以下代码仅作示例，内容含义无需深究
    let nNode:NodeSub = (nd as NodeSub).getOrThrow();
    if(
        !nNode.lv.isNone() && !nNode.rv.isNone() && 
        (
            nNode.lv.getOrThrow().getType() != NodeType.NODE_RTXT || 
            nNode.rv.getOrThrow().getType() != NodeType.NODE_RTXT
        )
    ){
        //错误 - 左右侧应为字符值而非运算符
        astp.errorMgr.pushError((nNode.getPos(),100));
        return false;
    }*/
    return true;
}