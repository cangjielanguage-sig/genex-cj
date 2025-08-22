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
package genex.runtime.param
import genex.config.{ VMruntimeRANGE,C_CHAR_MAX }
import genex.global.{ CmdManager }
import genex.utile.{ Char32,RcgRandom }
import genex.runtime.fun_mgr.{ FunMgr }
import std.collection.{ HashMap,ArrayList }
import genex.runtime.type_ptr.{ TypePtr }

protected class runtimeParam {
    protected init(funs:FunMgr,cmdr:CmdManager,seed:UInt32,MaxCharv:Char32){
        this.cmd = cmdr;
        this.m_funs = funs;
        this.random = RcgRandom(seed);
        this.MaxChar = MaxCharv;
    }

    //指令集就是运行栈(固定的运行栈)
    protected let cmd:CmdManager;
    protected let m_funs:FunMgr;
    protected let jumpTable:HashMap<Int64,Int64> = HashMap<Int64,Int64>();
    protected var random:RcgRandom;
    protected var i:VMruntimeRANGE = 0;
    protected var m_fatalError:Bool = false;
    protected var MaxChar:Char32 = C_CHAR_MAX;

    protected let stack:ArrayList<TypePtr> = ArrayList<TypePtr>();

    protected let lstMergeStartIdx:ArrayList<Int64> = ArrayList<Int64>();
    protected func reset(){
        this.i = 0;
        this.m_fatalError = false;
        this.random.reset();
        this.jumpTable.clear(); 
        this.lstMergeStartIdx.clear();
    }
};