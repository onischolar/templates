#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let s(k)=slots.at(k,default:[])
 let fs=latin-serif.slice(0,2)+zh-fangsong
 let hei=latin-serif.slice(0,2)+zh-sans
 let kai=latin-serif.slice(0,2)+zh-kai
 set document(title:meta.title,author:())
 set page(paper:"a4",margin:(left:54pt,right:54pt,top:72pt,bottom:72pt),header:none,footer-descent:11.2pt,footer:context align(left,text(size:14pt,str(counter(page).get().first()))))
 set text(font:fs,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
 set par(leading:6pt,spacing:6pt,first-line-indent:(amount:24pt,all:true),justify:false)
 let choice=meta.at("project_type",default:"")
 let mark(key)=box(width:9pt,height:9pt,baseline:0pt,stroke:.5pt,inset:0pt,if choice==key{align(center,text(size:8pt,weight:"bold")[✓])}else{[]})
 let small-grid(c,w,label,value)=grid(columns:(78pt,w - 78pt),rows:(40pt,),stroke:1pt,inset:(x:4pt,y:2pt),align:center+horizon,move(dy:-4pt,text(size:16pt,font:kai,label)),move(dy:-4pt,text(size:14pt,value)))
 v(34.5pt)
 grid(columns:(17.4pt,170pt,100.5pt,196pt,1fr),gutter:0pt,align:left+top,
   [],pad(top:1.6pt,small-grid(none,170pt,[选题序号],meta.at("topic_number",default:""))),[],small-grid(none,196pt,[项目序号],[]),[])
 v(15.9pt)
 block(above:0pt,below:0pt,width:100%,{
   set par(first-line-indent:0pt,justify:false)
   [#text(font:kai,size:18pt)[项 目 类 型] #h(27pt)#text(size:14pt)[#mark("youth")青年项目#h(32pt)#mark("general")一般项目#h(32pt)#mark("cooperation")合作项目]]
 })
 v(22.7pt)
 block(above:0pt,below:0pt,width:100%,inset:(left:196.6pt),{
   set par(first-line-indent:0pt,justify:false)
   text(size:14pt)[#mark("special")专题项目　　#h(8.5pt)#mark("key")重点项目（智库项目）]
 })
 v(63.1pt)
 block(width:100%,above:0pt,below:0pt,align(center,{set par(first-line-indent:0pt);text(font:hei,size:18pt)[陕西省哲学社会科学研究专项论证活页]}))
 v(45.3pt)
 block(width:100%,above:0pt,below:0pt,align(center,{set par(first-line-indent:0pt);text(font:kai,size:18pt)[（2026 版）]}))
 v(39.2pt)
 block(width:100%,above:0pt,below:0pt,inset:(left:5pt),{set par(first-line-indent:0pt);text(font:kai,size:14pt)[项目名称：#meta.title]})
 v(18.1pt)
 let opening=block(above:0pt,below:30.2pt,{
   set par(first-line-indent:0pt,leading:34.8pt,spacing:34.8pt)
   h(32pt);text(weight:"bold",stroke:.12pt)[本论证活页参照以下提纲撰写，要求逻辑清晰，主题突出，层次分明，内容翔实，排版清晰。总字数不超过5000字。]
 })
 let prompt(n,label,content)=block(above:0pt,below:0pt,{
   set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
   [#n.　#text(weight:"bold",stroke:.12pt,label)]
   [ #content]
 })
 let sec(n,label,content,c,end:false)={
   block(sticky:c!=[],above:0pt,below:0pt,prompt(n,label,content))
   c
   if not end {context {if measure(c,width:476pt).height > 0pt {v(6pt)}else{v(30.2pt)}}}
 }
 show heading:it=>block(sticky:true,above:6pt,below:6pt,align(left,text(font:fs,size:12pt,weight:"bold",it.body)))
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set block(breakable:true)
 show figure.where(kind:image):it=>context{let gap=text.size+par.leading;if it.placement==none{block(above:gap,below:gap,it)}else{set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}}
 let first=[
   #opening
   #sec("1","[选题说明]",[选题所研究的具体问题、研究视角和核心概念（300字以内）。],s("topic-explanation"))
   #sec("2","[选题依据]",[国内外相关研究梳理与进展、相对于已有研究的学术价值和应用价值；],s("previous-research"))
   #sec("3","[研究内容]",[研究的主要目标、重点难点、整体框架、研究思路与方法等主要内容；],s("body"))
   #sec("4","[创新之处]",[在学术思想、学术观点、研究方法等方面的特色和创新。],s("innovation"))
   #sec("5","[预期成果]",[成果形式、宣传转化及预期学术价值和社会效益等。],s("outcomes"),end:true)
 ]
 let second=[
   #sec("6","[参考文献]",[开展本课题研究的主要中外参考文献。],if (slots.at("bibliography", default: none) not in (none, [], [ ])){render-bib(s("bibliography"))}else{[]})
   #sec("7","[研究基础]",[项目负责人前期相关研究成果及其与本研究的学术递进关系。],s("research-basis"),end:true)
 ]
 let maybe-blank=s("topic-explanation")==[] and s("previous-research")==[] and s("innovation")==[] and s("outcomes")==[] and s("research-basis")==[] and (slots.at("bibliography", default: none) in (none, [], [ ]))
 let frame(c,height:auto,breakable:true)=pad(left:5.2pt,right:-5.2pt,block(width:487pt,height:height,breakable:breakable,stroke:.5pt,inset:(left:5.5pt,right:5.5pt,top:10.4pt,bottom:7pt),above:0pt,below:0pt,{set align(left+top);c}))
 context { if maybe-blank and measure(s("body"),width:476pt).height == 0pt {
    frame(first,height:299pt,breakable:false)
    pagebreak()
    frame(second,height:232pt,breakable:false)
 } else {frame([#first#second])} }
 block(above:10pt,below:0pt,{
   set text(font:kai,size:10.5pt,top-edge:10.5pt)
   set par(leading:20.7pt,spacing:20.7pt,first-line-indent:0pt)
   grid(columns:(48pt,1fr),gutter:0pt,[说明：],[1.　活页上方的“选题序号”框填写课题指南中的选题数字，“项目序号”框不填，“项目类型”必须勾选。\ 2. 活页文字表述中不得出现任何可能透露申请人身份的信息，否则取消参评资格。\ 3. 项目负责人前期相关成果只填成果名称、成果形式、负责人的作者排序、是否核心期刊等，不得填写作者姓名、单位等。\ 4. 统一使用仿宋小四号字体。])
 })
}
