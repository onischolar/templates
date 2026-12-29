#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let sl(k) = slots.at(k,default:[])
  let has(v) = v != none and v != [] and v != [ ] and v != ""
  let keys = ("topic-statement","rationale","body","innovation","outcomes","research-basis","bibliography")
  let names = ("选题说明","选题依据","研究内容","创新之处","预期成果","研究基础","参考文献")
  let blank = not keys.any(k => has(sl(k)))
  set document(title:meta.title,author:())
  set page(paper:"a4",margin:(left:45.7pt,right:45.6pt,top:72pt,bottom:47pt),
    foreground:pdf.artifact(place(top+left,dy:802.65pt,block(width:210mm,context align(center,text(font:latin-serif,size:9pt,top-edge:9pt,bottom-edge:0pt,counter(page).display("1")))))))
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(leading:8pt,spacing:8pt,justify:true)
  set heading(numbering:"1.1")
  show heading: set text(size:12pt,font:zh-sans)
  show heading: set block(above:8pt,below:8pt,sticky:true)
  show figure.where(kind:image): it => context {
    let line = text.size + par.leading
    if it.placement == none {set block(above:line, below:line);it}
    else {set place(clearance:calc.max(line.to-absolute(),place.clearance.to-absolute()));it}
  }
  v(.6pt)
  block(width:100%,above:0pt,below:0pt,sticky:true,align(center,[
    #set text(size:10.5pt,top-edge:10.5pt)
    #table(
      columns:(85.6pt,197pt,54pt,102.6pt),rows:(39.6pt,),inset:0pt,
      stroke:(x,y)=>(left:if x==0 or x==2 {1pt}else{.75pt},right:if x==1 or x==3 {1pt}else{.75pt},top:1pt,bottom:1pt),
      table.cell(align:top+left,[#pad(left:11.4pt,top:15.1pt)[一级学科名称]]),
      table.cell(align:center+horizon,meta.at("discipline",default:"")),
      table.cell(align:top+left,[
        #place(dx:6.1pt,dy:5.4pt,[项目序号])
        #place(dx:11.4pt,dy:24.7pt,[（留空）])
      ]),
      [],
    )
  ]))
  v(52.3pt)
  block(width:100%,height:32.55pt,above:0pt,below:0pt,sticky:true,
    align(center,text(font:zh-sans,weight:"bold",size:20pt,top-edge:20pt)[广西哲学社会科学研究课题论证活页]))
  block(width:100%,above:0pt,below:0pt,sticky:true,
    inset:(x:5.5pt,top:9.15pt,bottom:7.55pt),
    stroke:.5pt,text(font:zh-sans,size:15pt,top-edge:15pt)[课题名称：#meta.title])
  let number(i)=strong(str(i+1)+(if i < 3 {". "}else{"．"})+"["+names.at(i)+"]")
  let line(v,x,y)=block(width:100%,height:y,above:0pt,below:0pt,pad(left:x,text(v)))
  let narrative = {
    if blank {
      line(strong[本活页参照以下提纲撰写，突出目标导向、问题意识、学科视角，要求逻辑清晰，层次分明，],21pt,31.2pt)
      line(strong[内容翔实，排版规范。除“研究基础”外，本表与《申请书》表二内容一致。总字数不超过7000],0pt,31.2pt)
      line(strong[字（含图表内容）。],0pt,25.7pt)
      line([#number(0) 选题所研究的具体问题、研究视角和核心概念（300 字以内）。],19pt,20pt)
      line([#number(1) 国内外相关研究的学术史梳理及研究进展（略写）；相对于已有研究项目的独],19pt,20pt)
      line([到学术价值和应用价值。],98.4pt,20pt)
      line([#number(2) 本课题的研究对象、主要目标、重点难点、研究计划及其可行性等（框架思路],19pt,20pt)
      line([要列出提纲或目录）。],98.4pt,20pt)
      line([#number(3) 在学术观点、研究方法等方面的特色和创新。],19pt,20pt)
      line([#number(4) 成果形式、宣传转化及预期学术价值和社会效益等。（略写）],19pt,20pt)
      line([#number(5) 申请人前期相关代表性研究成果、核心观点等。（略写）],16.6pt,20pt)
      line([#number(6) 开展本课题研究的主要中外参考文献。（略写）],19pt,12pt)
    } else {
      for (i,k) in keys.enumerate() {
        let val=sl(k)
        block(above:0pt,below:8pt,sticky:has(val),pad(left:19pt,number(i)))
        if has(val) {if k=="bibliography" {render-bib(val)}else{val}}
      }
    }
  }
  block(width:100%,height:if blank {565.25pt}else{auto},above:0pt,below:0pt,breakable:not blank,
    inset:(x:5.5pt,top:if blank {18.2pt}else{8pt},bottom:8pt),stroke:(left:.5pt,right:.5pt,bottom:.5pt),narrative)
  let note-line(v,h:31.2pt)=block(width:100%,height:h,above:0pt,below:0pt,text(v))
  if blank {
    for h in (721.75pt,721.75pt,568pt) {
      pagebreak(weak:true)
      v(.25pt)
      block(width:100%,height:h,above:0pt,below:0pt,stroke:.5pt)
    }
    v(11.1pt)
    pad(left:9.5pt,right:-7pt,[
      #set text(font:zh-kai,size:10.5pt,top-edge:10.5pt)
      #note-line([说明： 1.活页文字表述中不得出现任何可能透露申请人身份的信息。])
      #note-line([2.课题名称要与《申请书》一致，一般不加副标题。前期相关代表性研究成果限报 5 项，只填成果名称、成果])
      #note-line([形式（如专著、论文、研究报告等）、作者排序、是否核心期刊等，不得填写作者姓名、单位、刊物或出版社名])
      #note-line([称、发表时间或刊期等。申请人承担的已结项或在研项目、与本课题无关的成果等不能作为前期成果填写。])
      #note-line([申请人的前期成果不列入参考文献。],h:10.5pt)
    ])
  } else {
    v(11.1pt)
    block(breakable:false,pad(left:9.5pt,right:0pt,[
      #set text(font:zh-kai,size:10.5pt,top-edge:10.5pt)
      #set par(leading:20.7pt,spacing:20.7pt,justify:true)
      说明： 1.活页文字表述中不得出现任何可能透露申请人身份的信息。

      2.课题名称要与《申请书》一致，一般不加副标题。前期相关代表性研究成果限报 5 项，只填成果名称、成果形式（如专著、论文、研究报告等）、作者排序、是否核心期刊等，不得填写作者姓名、单位、刊物或出版社名称、发表时间或刊期等。申请人承担的已结项或在研项目、与本课题无关的成果等不能作为前期成果填写。申请人的前期成果不列入参考文献。
    ]))
  }
}
