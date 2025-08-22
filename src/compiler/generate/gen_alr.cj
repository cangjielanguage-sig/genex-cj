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
import genex.utile.{ U32string,u32string2String }
import genex.global.{ CmdCall,CmdPushNRange,CmdBase,VM_CMD }
import std.collection.{ ArrayList }
import std.convert.{ Parsable }

protected func generateAlr(astp:ASTParam,nd:Node,step:Int64){
    let nNode:NodeALR = (nd as NodeALR).getOrThrow();

    //生成函数调用命令
    let strv:ArrayList<U32string> = ArrayList<U32string>();
    for (i in 0..nNode.mExpressions.size){
        if(nNode.mExpressions[i].getType() == NodeType.NODE_CSTR){
            strv.add((nNode.mExpressions[i] as NodeStr).getOrThrow().value);
        }
    }

    if(strv.size == 2){
        // {~} 模式判定
        let idx0V = u32string2String(strv[0])
        let idx1V = u32string2String(strv[1])
        if(!UInt32.tryParse(idx0V).isNone() && !UInt32.tryParse(idx1V).isNone()){
            var min = UInt32.parse(idx0V)
            var max = UInt32.parse(idx1V)
            if(min > max){
                let tmp:UInt32 = min;
                min = max;
                max = tmp;
            }
            //数值范围入栈
            astp.cmdObj.append(CmdPushNRange(min,max));
            //生成一次前面的内容
            astp.cmdObj.append(CmdBase(VM_CMD.CMD_GENERATE));
        }
    }else{
        //插入一个函数执行指令
        astp.cmdObj.append(CmdCall(strv.toArray()));
    }
}