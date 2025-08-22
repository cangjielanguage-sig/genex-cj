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
package genex.runtime.type_ptr

/**
* @param 数据类型
*/
public enum PType{
    | P_U32string
    | P_TextRange
    | P_NumRange

    protected const static func e2Num(tk:PType):UInt8{
        return match (tk) {
            case P_U32string => 0u8
            case P_TextRange => 1u8
            case _ => 2u8
        }
    }
    protected const static func num2e(num:UInt8):PType{
        return match (num) {
            case 0u8 => P_U32string
            case 1u8 => P_TextRange
            case _ => P_NumRange
        }
    }
    protected operator func ==(right:PType):Bool{
        return e2Num(this) == e2Num(right);
    }
}
/**
* @param 通用数据（含类型）
*/
public class TypePtr
{
    /**
    * @param 数据类型
    */
    public let ptype:PType;// 0(U32string) 1(textRange)
    /**
    * @param 数据
    */
    public let ptr:Any;
    public init(typev:PType,ptrv:Any){
        this.ptype = typev;
        this.ptr = ptrv;
    }
};