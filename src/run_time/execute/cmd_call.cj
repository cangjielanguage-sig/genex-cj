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
package genex.run_time.execute
import genex.run_time.param.{ run_timeParam }
import genex.run_time.fun_mgr.{ FunType }
import genex.run_time.type_ptr.{ TypePtr,PType }
import genex.global.{ CmdBase,CmdCall }
import genex.utile.{ U32string,initU32str }
import std.collection.{ ArrayList }

public func cmdCall(rtPrm:run_timeParam,ncmd:CmdBase):Int64{
    let tmpData:CmdCall = (ncmd as CmdCall).getOrThrow();

    var callResult:U32string = initU32str();
    if(tmpData.data.size > 0 && rtPrm.m_funs.haveFun(tmpData.data[0])){
        let param:ArrayList<U32string> = ArrayList<U32string>(tmpData.data.clone(1..tmpData.data.size));
        let tmpFun:?FunType = rtPrm.m_funs.getFun(tmpData.data[0]);
        if(!tmpFun.isNone()){
            callResult = tmpFun.getOrThrow()(rtPrm.stack,param,{idx:Int64=>
                return rtPrm.random.randomIdx(UInt32(idx + 1 + rtPrm.i));
            });
        }
        
    }
    
    rtPrm.stack.append(TypePtr(PType.P_U32string,callResult));//新生成的结果也要置入栈中
    return 1;
}