#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let sl(k)=slots.at(k,default:[])
  let has(v)=v != none and v != [] and v != [ ] and v != ""
  let keys=("topic-statement","rationale","body","innovation","outcomes","research-basis","bibliography")
  let names=("选题说明","选题依据","研究内容","创新之处","预期成果","研究基础","参考文献")
  let blank=not keys.any(k=>has(sl(k)))
  set document(title:meta.title,author:())
  set page(paper:"a4",margin:(left:45.7pt,right:45.6pt,top:56.7pt,bottom:56.7pt),
    foreground:pdf.artifact(place(top+left,dy:802.65pt,block(width:210mm,context align(center,text(font:latin-serif,size:9pt,top-edge:9pt,bottom-edge:0pt,counter(page).display("1")))))))
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(leading:8pt,spacing:8pt,justify:true)
  set heading(numbering:"1.1")
  show heading: set text(size:12pt,font:zh-sans)
  show heading: set block(above:8pt,below:8pt,sticky:true)
  show figure.where(kind:image): it => context {
    let line=text.size+par.leading
    if it.placement==none {set block(above:line, below:line);it}
    else {set place(clearance:calc.max(line.to-absolute(),place.clearance.to-absolute()));it}
  }
  v(.5pt)
  block(width:100%,above:0pt,below:0pt,sticky:true,
    pad(left:322.5pt,[
      #set text(size:10.5pt,top-edge:10.5pt)
      #table(columns:(63pt,87.5pt),rows:(32.2pt,),align:top+left,inset:0pt,
        stroke:(x,y)=>(left:if x==0 {1pt}else{.75pt},right:if x==1 {1pt}else{.75pt},top:1pt,bottom:1pt),
        [#pad(left:10.6pt,top:11.4pt)[项目序号]],[])
    ]))
  v(31.5pt)
  block(width:100%,height:31.65pt,above:0pt,below:0pt,sticky:true,
    align(center,move(dx:-2pt,text(font:zh-serif,weight:"bold",size:18pt,top-edge:18pt)[辽宁省社会科学规划基金项目论证活页])))
  block(width:100%,above:0pt,below:0pt,sticky:true,inset:(x:5.5pt,top:9.15pt,bottom:7.55pt),stroke:.5pt,
    text(font:zh-sans,size:15pt,top-edge:15pt)[项目名称：#meta.title])
  let number(i)=strong(str(i+1)+(if i < 3 {". "}else{"．"})+"["+names.at(i)+"]")
  let line(v,x,y,size:12pt)=block(width:100%,height:y,above:0pt,below:0pt,pad(left:x,text(size:size,top-edge:size,v)))
  let summary = [
    #line([本表参照以下提纲撰写，要求逻辑清晰，主题突出，层次分明，内容翔实，排版清晰。重大委托项目、重点],21pt,31.2pt,size:10.5pt)
    #line([建设学科项目总字数不超过 15000 字，其他类项目总字数不超过 7000 字。],0pt,25pt,size:10.5pt)
  ]
  let narrative={
    summary
    if blank {
      line([#number(0) 选题所研究的具体问题、研究视角和核心概念（300 字以内）。],16.6pt,20pt)
      line([#number(1) 国内外相关研究的学术史梳理及研究动态（略写）；本项目相对于已有研究的],16.6pt,20pt)
      line([独到学术价值和应用价值等，特别是相对于辽宁省社会科学规划基金已立同类项目的新进展。],0pt,20pt)
      line([#number(2) 本项目的研究对象、框架思路、重点难点、主要目标、研究计划及其可行性等。],16.6pt,20pt)
      line([（框架思路要列出研究提纲或目录）],0pt,20pt)
      line([#number(3) 在学术思想、学术观点、研究方法等方面的特色和创新。],16.6pt,20pt)
      line([#number(4) 成果形式、使用去向及预期社会效益等。（略写）],16.6pt,20pt)
      line([#number(5) 申请人前期相关代表性研究成果、核心观点等。（略写）],16.6pt,20pt)
      line([#number(6) 开展本项目研究的主要中外参考文献。（略写）],16.6pt,12pt)
    } else {
      for (i,k) in keys.enumerate() {
        let val=sl(k)
        block(above:0pt,below:8pt,sticky:has(val),pad(left:16.6pt,number(i)))
        if has(val) {if k=="bibliography" {render-bib(val)}else{val}}
      }
    }
  }
  block(width:100%,height:if blank {451.3pt}else{auto},above:0pt,below:0pt,breakable:not blank,
    inset:(x:5.5pt,top:if blank {18.95pt}else{8pt},bottom:8pt),stroke:(left:.5pt,right:.5pt,bottom:.5pt),narrative)
  let note(v,x,h:31.2pt)=block(width:100%,height:h,above:0pt,below:0pt,pad(left:x,text(v)))
  v(11.15pt)
  block(breakable:false,pad(left:-.2pt,right:-8pt,[
    #set text(font:zh-kai,size:10.5pt,top-edge:10.5pt)
    #set par(leading:20.7pt,spacing:20.7pt,justify:true)
    #if blank {
      note([说明： 1.活页文字表述中不得直接透露个人信息或相关背景资料，否则取消参评资格。],0pt)
      note([2.项目名称要与《申请书》《汇总表》一致，一般不加副标题。前期相关代表性研究成果限报 5 项，只填成],36pt)
      note([果名称、成果形式（如论文、专著、研究报告等）、作者排序、是否核心期刊等，#strong[不得填写作者姓名、单位、刊]],25.5pt)
      note([#strong[物或出版社名称、发表时间或刊期]等。申请人承担的已结项或在研项目、与本项目无关的成果等不能作为],25.5pt)
      note([前期成果填写。申请人的前期成果不列入参考文献。],25.5pt,h:10.5pt)
    } else [
      说明： 1.活页文字表述中不得直接透露个人信息或相关背景资料，否则取消参评资格。

      #pad(left:25.5pt,par(first-line-indent:(amount:10.5pt,all:true),[2.项目名称要与《申请书》《汇总表》一致，一般不加副标题。前期相关代表性研究成果限报 5 项，只填成果名称、成果形式（如论文、专著、研究报告等）、作者排序、是否核心期刊等，#strong[不得填写作者姓名、单位、刊物或出版社名称、发表时间或刊期]等。申请人承担的已结项或在研项目、与本项目无关的成果等不能作为前期成果填写。申请人的前期成果不列入参考文献。]))
    ]
  ]))
}
