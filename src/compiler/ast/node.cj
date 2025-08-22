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
package genex.compiler.ast
import genex.compiler.lex.{ TokenType }
import genex.compiler.parser_param.{ ASTParam }

protected enum NodeType{
    //保留节点
    | NODE_ROOT      //根节点
    //值节点
    | NODE_CSTR      //常量字符串
    | NODE_CNUM      //常量整数字符串
    | NODE_RTXT      //规则值文本(.,\w,\W,\d,\D,\s,\S)
    //表达式节点
    | NODE_BLR       //()
    | NODE_MLR       //[]
    | NODE_LLR       //{}
    | NODE_LIMIT     //+,*,?
    | NODE_OR        // |
    | NODE_SUB       // -
    //调用表达式
    | NODE_ALR        //<>

    protected const static func e2Num(tk:NodeType):UInt8{
        return match (tk) {
            case NODE_ROOT => 0u8
            case NODE_CSTR => 1u8
            case NODE_CNUM => 2u8
            case NODE_RTXT => 3u8
            case NODE_BLR => 4u8
            case NODE_MLR => 5u8
            case NODE_LLR => 6u8
            case NODE_LIMIT => 7u8
            case NODE_OR => 8u8
            case NODE_SUB => 9u8
            case NODE_ALR => 10u8
        }
    }
    protected const static func num2e(num:UInt8):NodeType{
        return match (num) {
            case 0u8 => NODE_ROOT
            case 1u8 => NODE_CSTR
            case 2u8 => NODE_CNUM
            case 3u8 => NODE_RTXT
            case 4u8 => NODE_BLR
            case 5u8 => NODE_MLR
            case 6u8 => NODE_LLR
            case 7u8 => NODE_LIMIT
            case 8u8 => NODE_OR
            case 9u8 => NODE_SUB
            case _ => NODE_ALR
        }
    }
    protected operator func ==(right:NodeType):Bool{
        return e2Num(this) == e2Num(right);
    }
    protected operator func !=(right:NodeType):Bool{
        return e2Num(this) != e2Num(right);
    }
};

// ———————————————————————————————————————————————————————————— 优先级
protected enum Precedence{
    | P_LOWEST

    | P_BML      //() [] <>
    | P_LIMIT    //+,*,?,{n},{n,m}
    | P_SUB      // -
    | P_OR       // |
    
    | P_MAX

    protected const static func e2Num(tk:Precedence):UInt8{
        return match (tk) {
            case P_LOWEST => 0u8
            case P_BML => 1u8
            case P_LIMIT => 2u8
            case P_SUB => 3u8
            case P_OR => 4u8
            case P_MAX => 5u8
        }
    }
    protected const static func num2e(num:UInt8):Precedence{
        return match (num) {
            case 0u8 => P_LOWEST
            case 1u8 => P_BML
            case 2u8 => P_LIMIT
            case 3u8 => P_SUB
            case 4u8 => P_OR
            case _ => P_MAX
        }
    }
    protected operator func ==(right:Precedence):Bool{
        return e2Num(this) == e2Num(right);
    }
    protected operator func <(right:Precedence):Bool{
        return e2Num(this) < e2Num(right);
    }
};

protected func tokentypeToPrecedence(tktp:TokenType):Precedence{
    return match (tktp)
    {
        case TokenType.GE_ABL => Precedence.P_BML//# <> #
        case TokenType.GE_BRL => Precedence.P_BML//# () #
        case TokenType.GE_MBL => Precedence.P_BML//# [] #
        case TokenType.GE_ADD => Precedence.P_LIMIT//# + #
        case TokenType.GE_MUL => Precedence.P_LIMIT//# * #
        case TokenType.GE_QUE => Precedence.P_LIMIT//# ? #
        case TokenType.GE_LBL => Precedence.P_LIMIT//# {} #
        case TokenType.GE_SUB => Precedence.P_SUB//# - #
        case TokenType.GE_OR => Precedence.P_OR//# | #
        case _ => Precedence.P_LOWEST
    }
}

// ———————————————————————————————————————————————————————————— 节点
open protected class Node{
    private let ndType:NodeType;
    private var pos:Int64 = 0;

    protected init(typev:NodeType){
        this.ndType = typev;
    }
    protected func setPos(pos:Int64){ this.pos = pos; };
    protected func getPos():Int64{ return this.pos; };
    protected func getType():NodeType{ return this.ndType; };
    protected open func execute(astp:ASTParam):Int64{ return 0; };
};


// 节点 - 表达式 - 生成中间代码
protected type GenerateFn = (astp:ASTParam,nd:Node,step:Int64)->Unit;
// 节点 - 表达式 - 语义分析
protected type SemanticsFn = (astp:ASTParam,nd:Node)->Bool;

//节点 - 表达式
open protected class Expression <: Node{
    protected let gfn:Option<GenerateFn>;
    protected let sfn:Option<SemanticsFn>;
    protected init(typev:NodeType ,sfn:Option<SemanticsFn>,gfn:Option<GenerateFn>){
        super(typev);
        this.sfn = sfn;
        this.gfn = gfn;
    }
    //执行此函数之前，应该确保语法分析正确（即所有节点子节点内容有效）
    protected open func execute(astp:ASTParam):Int64 {
        if(!this.gfn.isNone() && !this.sfn.isNone()){
            if(this.sfn.getOrThrow()(astp,this)){
                this.gfn.getOrThrow()(astp,this,0);
                return 1;
            }
            return 0;
        }
        return -1;
    }
};