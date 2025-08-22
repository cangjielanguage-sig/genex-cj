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
package genex.utile
import genex.config.{ C_CHAR_MAX }
import std.collection.{ ArrayList }
import std.math.{ floor }

protected type pair = (UInt32 , UInt32)

func getRangeState(lv:pair,rv:pair,connect!:Bool = false):Int8{
    if(
        (rv[0] <= lv[0] && lv[0] <= rv[1]) || 
        (rv[0] <= lv[1] && lv[1] <= rv[1]) ||
        (lv[0] <= rv[0] && rv[0] <= lv[1]) || 
        (lv[0] <= rv[1] && rv[1] <= lv[1]) || 
        ( connect &&
            (
                //下面两个用于实现连接
                lv[1] + 1 == rv[0] ||
                rv[1] + 1 == lv[0]
            )
        )
    ){
        return 0//两范围相交
    }else if(lv[1] < rv[0]){
        return -1//左值 整体小于 右值
    }/*else if(lv[0] > rv[1]){
        return 1//左值 整体大于 右值
    }*/
    return 1//左值 整体大于 右值
}
func getRangeMerge(lv:pair,rv:pair):pair{
    return (min(lv[0], rv[0]),max(lv[1], rv[1]))
}
func getRangeExclude(lv:pair,rv:pair):Array<pair>{
    var tmp:ArrayList<pair> = ArrayList<pair>()
    if(lv[0] >= rv[0]){
        if(lv[1] > rv[1]){
            tmp.clear()
            tmp.add((rv[1] + 1, lv[1]))
        }else if(lv[1] <= rv[1]){
            tmp.clear()
        }
    }else if(lv[0] < rv[0]){
        tmp.clear()
        tmp.add((lv[0], rv[0] - 1))
        if(lv[1] > rv[1]){
            tmp.add((rv[1] + 1, lv[1]))
        }
    }
    return tmp.toArray()
}
func bubbleSortAndStr2Arr(a:U32string):ArrayList<pair>{
    let rangeTmp:ArrayList<pair> = ArrayList<pair>()
    var len:Int64 = 0
    var n:Int64 = a.size
    for (i in 0..n){
        for (j in n - 1..i : -1){
            if (a[j] < a[j - 1]){
                let tem:Char32 = a[j-1]
                a[j-1] = a[j]
                a[j] = tem
            }else if(a[j] == a[j - 1]){
                a.remove(at:j)
                n--
            }
        }
        //上面完成一次排序,此处插入一个范围
        rangeTmp.add((a[i],a[i]))
        len++
        if(i > 0 && rangeTmp[len - 2][1] + 1 == rangeTmp[len - 1][0]){
            //合并前后项
            rangeTmp[len - 2] = getRangeMerge(rangeTmp[len - 2],rangeTmp[len - 1])
            //移除当前项
            rangeTmp.remove(at:rangeTmp.size - 1)
            len--
        }
    }
    return rangeTmp
}

protected class TextRange{
    //始终表达的意思是：有效的随机区域范围
    private var range:ArrayList<pair> = ArrayList<pair>()

    //默认构造函数默认为全域
    protected init() {
        range = ArrayList<pair>([(0u32,C_CHAR_MAX)])
    }
    protected init(startv:Char32,endv:Char32) {
        range = ArrayList<pair>([(startv,endv)])
    }
    protected init(endv:Char32) {
        range = ArrayList<pair>([(0u32,endv)])
    }
    protected init(str:U32string) {
        let tmpStr:U32string = str.clone()
        range = bubbleSortAndStr2Arr(tmpStr)
    }
    protected init(range:Array<pair>) {
        this.range = ArrayList<pair>(range/*.clone()*/)
    }
    protected init(range:ArrayList<pair>) {
        this.range = range/*.clone()*/
    }
    protected init(obj:TextRange) {
        this.range = obj.range.clone()
    }

    protected func getRangeChar(maxValue:Char32,randFun:(idx:Int64)->Float64):Char32{
        if(this.range.size == 0 || this.range[0][0] > maxValue){
            return 0
        }
        //根据范围确定可随机的选项索引
        var maxLen:Int64 = 0
        for (i in 1..this.range.size) {
            if(this.range[i][0] <= maxValue){
                maxLen++
            }else{
                break
            }
        }
        let idx:Int64 = Int64(floor(randFun(0) * Float64(maxLen)))
        //获取范围，若大范围超过最大限定，则生成新的限定
        var rangeTmp:pair = this.range[idx]
        if(rangeTmp[1] > maxValue){
            rangeTmp = (rangeTmp[0],maxValue)
        }
        return UInt32(floor(randFun(1) * Float64(rangeTmp[1] - rangeTmp[0]) + Float64(rangeTmp[0])))
    }

    // 获取最大最小值
    protected func isNull(maxValue:Char32):Bool{
        return this.range.size == 0 || this.range[0][0] > maxValue
    }

    // 获取字符化的范围描述文本
    protected func range2str():U32string{
        let tmp:U32string = initU32str()
        for (e in range) {
            tmp.add(e[0])
            tmp.add(0x2C/*','*/)
            tmp.add(e[1])
            tmp.add(0x2C/*','*/)
        }
        return tmp
    }

    // 获取字符化的范围描述文本
    protected func str2range(data:U32string){
        this.range = ArrayList<pair>()
        let vdata:ArrayList<U32string>
        vdata = ArrayList<U32string>(split(data,0x2C/*','*/))
        if(vdata.size % 2 == 0){
            for (i in 0..vdata.size : 2) {
                this.range.add(
                    (
                        vdata[i][0],
                        vdata[i+1][0]
                    )
                )
            }
        }
    }

    protected operator func +(rhs:TextRange){
        var lidx:Int64 = 0
        var ridx:Int64 = 0
        var lLen:Int64 = this.range.size
        var rLen:Int64 = rhs.range.size

        var tmpLen:Int64 = 0
        let rangeTmp:ArrayList<pair> = ArrayList<pair>()
        while(lidx <= lLen && ridx <= rLen){
            var li:Int64 = 
                if(lidx >= lLen){
                    lLen - 1
                }else{
                    lidx
                }
            var ri:Int64 = 
                if(ridx >= rLen){
                    rLen - 1
                }else{
                    ridx
                }

            //此处将两个范围内的数据按序合并到一个数组内
            if(lidx < lLen && ridx < rLen){
                if(this.range[li][0] < rhs.range[ri][0]){
                    //范围左值小
                    rangeTmp.add(this.range[li])
                    tmpLen++
                    lidx++
                }else if(this.range[li][0] > rhs.range[ri][0]){
                    //范围右值小
                    rangeTmp.add(rhs.range[ri])
                    tmpLen++
                    ridx++
                }else{
                    //范围起始一样时
                    if(this.range[li][1] < rhs.range[ri][1]){
                        //左值结束小
                        rangeTmp.add(rhs.range[ri])
                        tmpLen++
                    }else if(this.range[li][1] > rhs.range[ri][1]){
                        //右值结束小
                        rangeTmp.add(this.range[li])
                        tmpLen++
                    }else{
                        //范围完全一致
                        rangeTmp.add(this.range[li])
                        tmpLen++//随便存左值右值都行
                    }
                    lidx++
                    ridx++
                }
            }else if(lidx < lLen){
                rangeTmp.add(this.range[li])
                tmpLen++
                lidx++
            }else if(ridx < rLen){
                rangeTmp.add(rhs.range[ri])
                tmpLen++
                ridx++
            }else{
                //跳出
                lidx++
                ridx++
            }
            //此处遍历数组内前后相邻项进行合并
            if(tmpLen > 1 && getRangeState(rangeTmp[tmpLen - 2],rangeTmp[tmpLen - 1],connect:true/*含衔接情况*/) == 0/*前后有相交或衔接*/){
                //合并前后项
                rangeTmp[tmpLen - 2] = getRangeMerge(rangeTmp[tmpLen - 2],rangeTmp[tmpLen - 1])
                //移除当前项
                rangeTmp.remove(at:rangeTmp.size - 1)
                tmpLen--
            }
        }
        return TextRange(rangeTmp)
    }
    protected operator func -(rhs:TextRange){
        var ridx:Int64 = 0
        var rLen:Int64 = rhs.range.size
        let rangeTmp:ArrayList<pair> = this.range.clone()
        var tmpLen:Int64 = rangeTmp.size
        var lidx:Int64 = 0

        while(lidx < tmpLen && ridx < rLen){
            let state:Int8 = getRangeState(rangeTmp[lidx],rhs.range[ridx])
            if(state == 1/*左值大于右值*/){
                ridx++//右值取后续值
            }else if(state == 0/*有相交则进行减运算*/){
                let sub:Array<pair> = getRangeExclude(rangeTmp[lidx],rhs.range[ridx])
                rangeTmp.remove(at:lidx)
                rangeTmp.add(all:sub,at:lidx)
                tmpLen = tmpLen - 1 + sub.size
                //上面将减的结果置回结果集
                lidx = lidx - 1 + sub.size
            }else{//左值小于右值
                lidx++
            }
        }
        return TextRange(rangeTmp)
    }
    protected operator func &(rhs:TextRange){
        var haveL:Bool = false
        var haveH:Bool = false
        var low:Char32 = 0x0
        var high:Char32 = C_CHAR_MAX
        if(!this.isNull(C_CHAR_MAX)){
            haveL = true
            low = this.range[0][0]
        }
        if(!rhs.isNull(C_CHAR_MAX)){
            haveH = true
            high = rhs.range[rhs.range.size - 1][1]
        }
        if(haveL && haveH){
            let min:Char32 = min<Char32>(low,high)
            let max:Char32 = max<Char32>(low,high)
            return TextRange(min,max)
        }else if(haveL){
            return TextRange(low,low)
        }else if(haveH){
            return TextRange(high,high)
        }else{
            return TextRange([])
        }
    }
    protected operator func !(){
        let rangeTmp:ArrayList<pair> = ArrayList<pair>()
        var nowStart:Char32 = 0x0
        for (it in this.range) {
            if(nowStart != it[0]){
                rangeTmp.add((nowStart,it[0] - 1))
                if(it[1] + 1 <= C_CHAR_MAX){
                    nowStart = it[1] + 1
                }else{
                    nowStart = C_CHAR_MAX + 1
                    break
                }
            }else{
                nowStart = it[1] + 1
            }
        }
        if(nowStart <= C_CHAR_MAX){
            rangeTmp.add((nowStart,C_CHAR_MAX))
        }
        return TextRange(rangeTmp)
    }
}