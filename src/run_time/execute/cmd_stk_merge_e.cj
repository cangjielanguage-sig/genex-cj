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
import genex.run_time.type_ptr.{ TypePtr,PType }
import genex.global.{ CmdBase }
import genex.utile.{ U32string,initU32str }

public func cmdStkMergeE(rtPrm:run_timeParam,ncmd:CmdBase):Int64{
    if(rtPrm.lstMergeStartIdx.size > 0 && rtPrm.stack.size > rtPrm.lstMergeStartIdx[rtPrm.lstMergeStartIdx.size - 1]){
        let step:Int64 = rtPrm.stack.size - rtPrm.lstMergeStartIdx[rtPrm.lstMergeStartIdx.size - 1];
        rtPrm.lstMergeStartIdx.remove(rtPrm.lstMergeStartIdx.size - 1);

        var tmp:U32string = initU32str();
        for(i in 0..step){
            if(rtPrm.stack.size > 0){
                let tPtr:TypePtr = rtPrm.stack[rtPrm.stack.size - 1];rtPrm.stack.remove(rtPrm.stack.size - 1);
                let strPtr:U32string = (tPtr.ptr as U32string).getOrThrow();
                //一定是字符串类型
                strPtr.appendAll(tmp);
                tmp = strPtr;
            }
        }
        rtPrm.stack.append(TypePtr(PType.P_U32string,tmp));//新生成的结果也要置入栈中
    }else{
        // 入栈一个空字符串，以满足生成要求
        rtPrm.stack.append(TypePtr(PType.P_U32string,initU32str()));
    }
    return 1;
}