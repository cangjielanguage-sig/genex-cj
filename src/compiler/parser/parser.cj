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
package genex.compiler.parser
import genex.compiler.lex.{ TokenType,Token,Lexer }
import genex.compiler.ast.{ NodeRoot,Precedence,Expression,tokentypeToPrecedence }
import genex.global.{ CmdManager }
import genex.utile.{ ErrorMgr,U32string,initU32str }
import genex.compiler.parser_param.{ ASTParam,ErrorInfo }
import std.collection.{ HashMap }

// ———————————————————————————————————————————————————————————— 表达式/语句
//前缀表达式
type PrefixParserFn = (astp:ASTParam)->Option<Expression>;
//中缀表达式
type InfixParserFn = (astp:ASTParam,lv:Expression)->Option<Expression>;
//后缀表达式
//后缀表达式本质上可以由中缀表达式直接处理,不过为了更利于区分，本语言区分处理
type PostfixParserFn = (astp:ASTParam,lv:Expression)->Option<Expression>;

// ———————————————————————————————————————————————————————————— map映射
protected var M_PREFIX_PARSER_FN_CALL:HashMap<UInt8,PrefixParserFn> = HashMap<UInt8,PrefixParserFn>();
protected var M_INFIX_PARSER_FN_CALL:HashMap<UInt8,InfixParserFn> = HashMap<UInt8,InfixParserFn>();
protected var M_POSTFIX_PARSER_FN_CALL:HashMap<UInt8,PostfixParserFn> = HashMap<UInt8,PostfixParserFn>();


// ———————————————————————————————————————————————————————————— 分析主体


protected class Parser{
    private var nowIdx:Int64 = 0;
    private var tks:Array<Token> = [];
    private var tksLen:Int64 = 0;
    private var astParam:Option<ASTParam> = None;

    private func getASTParam():Option<ASTParam>{
        return this.astParam;
    }
    protected init(cmd:CmdManager,rule:U32string){
        let lex:Lexer = Lexer();
        let len:Int64 = rule.size;
        for(i in 0..len){
            lex.pushChar(UInt64(i),rule[i],rule.get(i+1));
        }
        this.tks = lex.getTokens();
        this.tksLen = this.tks.size;
        this.nowIdx = 0;

        if(M_PREFIX_PARSER_FN_CALL.size == 0){
            M_PREFIX_PARSER_FN_CALL = HashMap<UInt8,PrefixParserFn>([
                (TokenType.e2Num(TokenType.GE_STR),                                                 createStr),
                (TokenType.e2Num(TokenType.GE_NUM),                                                 createNum),
                (TokenType.e2Num(TokenType.GE_DOT),                                                 createRuleText),
                (TokenType.e2Num(TokenType.GE_IDw),                                                 createRuleText),
                (TokenType.e2Num(TokenType.GE_IDW),                                                 createRuleText),
                (TokenType.e2Num(TokenType.GE_IDd),                                                 createRuleText),
                (TokenType.e2Num(TokenType.GE_IDD),                                                 createRuleText),
                (TokenType.e2Num(TokenType.GE_IDs),                                                 createRuleText),
                (TokenType.e2Num(TokenType.GE_IDS),                                                 createRuleText),
                (TokenType.e2Num(TokenType.GE_STRR),                                                createRuleText),

                (TokenType.e2Num(TokenType.GE_BRL),                                                 createBlr),
                (TokenType.e2Num(TokenType.GE_MBL),                                                 createMlr),
                (TokenType.e2Num(TokenType.GE_ABL),                                                 createAlr)
            ]);
        }
        if(M_INFIX_PARSER_FN_CALL.size == 0){
            M_INFIX_PARSER_FN_CALL = HashMap<UInt8,InfixParserFn>([
                (TokenType.e2Num(TokenType.GE_OR),                                                  createOr),
                (TokenType.e2Num(TokenType.GE_SUB),                                                 createSub)
            ]);
        }
        if(M_POSTFIX_PARSER_FN_CALL.size == 0){
            M_POSTFIX_PARSER_FN_CALL = HashMap<UInt8,PostfixParserFn>([
                (TokenType.e2Num(TokenType.GE_ADD),                                                 createLimit),
                (TokenType.e2Num(TokenType.GE_MUL),                                                 createLimit),
                (TokenType.e2Num(TokenType.GE_QUE),                                                 createLimit),
                (TokenType.e2Num(TokenType.GE_LBL),                                                 createLlr)
            ]);
        }
    }
    protected func reset(){
        this.tks = [];
        this.nowIdx = 0;
        this.tksLen = 0;
        this.astParam?.reset();
    }

    //获取分析过程中是否存在错误
    protected func haveError():Bool{
        return this.astParam?.errorMgr.haveError() ?? false;
    }
    //获取错误值
    protected func getError():Option<ErrorInfo>{
        let tmp:Option<ErrorInfo> = this.astParam?.errorMgr.popError() ?? None;
        if(!tmp.isNone()){
            return (tmp.getOrThrow()[0],tmp.getOrThrow()[1])
        }else{
            return None;
        }
    }
    //获取错误文本
    protected func getErrorInfo():Option<String>{
        let eTmp:Option<ErrorInfo> = this.astParam?.errorMgr.popError() ?? None
        if(!eTmp.isNone()){
            return this.astParam?.errorMgr.getErrorInfo(eTmp.getOrThrow()) ?? None;
        }
        return None
    }
    protected func peekToken(tk:Token,addidx!:Int64 = 1):Bool{
        let nidx:Int64 = this.nowIdx + addidx - 1;
        if(nidx >= 0 && nidx < this.tksLen){
            tk.tkType = this.tks[nidx].tkType
            tk.str = this.tks[nidx].str
            tk.pos = this.tks[nidx].pos
            return true;
        }
        tk.tkType = TokenType.GE_ERROR
        tk.str = initU32str()
        tk.pos = 0
        return false;
    }
    protected func nextToken(tk:Token):Bool{
        if(this.nowIdx >= 0 && this.nowIdx < this.tksLen){
            tk.tkType = this.tks[this.nowIdx].tkType
            tk.str = this.tks[this.nowIdx].str
            tk.pos = this.tks[this.nowIdx].pos
            this.nowIdx++;
            return true;
        }
        tk.tkType = TokenType.GE_ERROR
        tk.str = initU32str()
        tk.pos = 0
        return false;
    }
    //表达式分析函数
    protected func parserExpression(prec!:Precedence = Precedence.P_LOWEST):Option<Expression>{
        var tkTmp:Token = Token();
        var expTmp:Option<Expression>;
        //1.预读一个token，并且根据此token获取前缀表达式
        if(!this.peekToken(tkTmp)){
            //错误 预期存在的组成部分未存在
            this.getASTParam()?.errorMgr.pushError((Int64(tkTmp.pos),8));
            return None;
        }
        
        if(M_PREFIX_PARSER_FN_CALL.contains(TokenType.e2Num(tkTmp.tkType))){//如果前缀表达式存在，则
            expTmp = M_PREFIX_PARSER_FN_CALL.get(TokenType.e2Num(tkTmp.tkType)).getOrThrow()(this.getASTParam().getOrThrow());
            //2.再次预读下一个未被处理的token，并判断与当前前缀表达式的优先级，若高于当前（值）
            while(!expTmp.isNone() && this.peekToken(tkTmp) && prec < tokentypeToPrecedence(tkTmp.tkType)){
                if(M_INFIX_PARSER_FN_CALL.contains(TokenType.e2Num(tkTmp.tkType))){//如果中缀表达式存在，则
                    expTmp = M_INFIX_PARSER_FN_CALL.get(TokenType.e2Num(tkTmp.tkType)).getOrThrow()(this.getASTParam().getOrThrow(),expTmp.getOrThrow());
                }else{
                    if(M_POSTFIX_PARSER_FN_CALL.contains(TokenType.e2Num(tkTmp.tkType))){
                        expTmp = M_POSTFIX_PARSER_FN_CALL.get(TokenType.e2Num(tkTmp.tkType)).getOrThrow()(this.getASTParam().getOrThrow(),expTmp.getOrThrow());
                    }else{
                        return expTmp;
                    }
                }
            }
            return expTmp; 
        }else{
            //错误 超预期的词法内容
            this.getASTParam()?.errorMgr.pushError((Int64(tkTmp.pos),7));
            this.nextToken(tkTmp)
        }
        return None; 
    }
    protected func generateAST(astparam:ASTParam):Option<NodeRoot>{
        this.astParam = astparam;
        //重置参数状态
        this.astParam?.reset();
        return createRoot(this.astParam.getOrThrow()).getOrThrow() as NodeRoot;
    }
}