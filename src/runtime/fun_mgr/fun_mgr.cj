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
package genex.runtime.fun_mgr
import genex.utile.{ U32string,u32string2String }
import std.collection.{ HashMap,ArrayList }
import genex.runtime.type_ptr.{ TypePtr }


public type FunType = (stk:ArrayList<TypePtr>,param:ArrayList<U32string>,rand:(seed:Int64)->Float64)->U32string;

protected class FunMgr{
    private let funMap:HashMap<String , FunType > = HashMap<String , FunType >();

    protected func registerFun(funName:U32string,fun:FunType,mandatory!:Bool = false):Bool{
        let funNameTmp:String = u32string2String(funName)
        if(mandatory){
            this.funMap.add(funNameTmp,fun);
            return true;
        }else{
            if(this.funMap.contains(funNameTmp)){
                return false;
            }
            this.funMap.add(funNameTmp,fun);
            return true;
        }
    }
    protected func unRegisterFun(funName:U32string){
        this.funMap.remove(u32string2String(funName));
    }
    protected func clear(){
        this.funMap.clear()
    }

    protected func haveFun(funName:U32string):Bool{
        if(this.funMap.contains(u32string2String(funName))){
            return true;
        }else{
            return false;
        }
    }
    protected func getFun(funName:U32string):?FunType{
        return this.funMap.get(u32string2String(funName));
    }
};