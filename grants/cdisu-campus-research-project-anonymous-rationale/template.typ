#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let val(k)=meta.at(k,default:"")
  let role=latin-serif.slice(0,2)+zh-sans
  set document(title:meta.title,author:())
  set page(paper:"a4",margin:(left:45.7pt,right:45.58pt,top:56.7pt,bottom:56.7pt),
    background:context place(top+left,dy:803pt,block(width:595.28pt,align(center,text(font:latin-serif,size:9pt,top-edge:9pt,bottom-edge:0pt,counter(page).display("1"))))))
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt,overhang:false)
  set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
  set heading(numbering:none)
  show std.heading: set text(size:12pt)
  show heading:set block(sticky:true)
  show raw.where(block:true):oni-raw-block
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  block(width:100%,height:95.75pt,above:0pt,below:0pt,inset:(top:13pt),
    align(center,text(font:zh-serif,size:18pt,weight:"bold",top-edge:18pt)[成都外国语学院校级科研项目课题论证活页]))
  let labels=("选题说明","选题依据","研究内容","创新之处","预期成果","研究基础","参考文献")
  let lines=(
    ([选题所研究的具体问题、研究视角和核心概念（300 字以内）。],),
    ([国内外相关研究的学术史梳理及研究进展（略写）；相对于已有研究同类],[项目的独到学术价值和应用价值。]),
    ([课题研究的主要目标、重点难点、整体框架、研究计划及其可行性等。],[（框架思路要列出提纲或目录）]),
    ([在学术观点、研究方法等方面的特色和创新。],),
    ([成果形式、宣传转化及预期学术价值和社会效益等。（略写）],),
    ([申请人前期相关代表性研究成果、核心观点等。（略写）],),
    ([开展本课题研究的主要中外参考文献。（略写）],),
  )
  let first-row(i,t)=context {
    let indent=if i==5 {16.7pt}else{19.1pt}
    let label=text(font:zh-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,weight:"bold",str(i+1)+(if i < 3 {". "}else{"．"})+"["+labels.at(i)+"]")
    let tt=text(font:zh-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,t)
    let w=measure(box(tt)).width+2pt
    let remain=493.1pt - indent - 79.4pt
    block(height:20pt,above:0pt,below:0pt,pad(left:indent,grid(columns:(79.4pt,1fr),align:top,label,scale(x:if w>remain {remain / w*100%}else{100%},origin:top+left,reflow:true,box(width:w,tt)))))
  }
  let keys=("topic-statement","rationale","body","innovation","outcomes","foundation","bibliography")
  let row(t,indent:0pt,size:12pt,h:20pt,font:zh-serif)=context {
    let tt=text(font:font,size:size,top-edge:size,bottom-edge:0pt,t)
    let w=measure(box(tt)).width+1pt
    let avail=493.1pt - indent
    block(height:h,above:0pt,below:0pt,pad(left:indent,scale(x:if w>avail {avail / w*100%}else{100%},y:100%,origin:top+left,reflow:true,box(width:w,tt))))
  }
  let works=range(1,6).map(i=>("work"+str(i)+"_")).map(p=>(val(p+"title"),val(p+"type"),val(p+"rank"),val(p+"core"))).filter(x=>x.first()!="")
  context {
    let ti=[#text(font:role,size:15pt,top-edge:15pt)[课题名称：]#text(font:zh-serif,size:15pt,val("title"))]
    let title-height=calc.max(31.7pt,measure(block(width:493pt,ti)).height+12pt)
    block(width:100%,height:title-height,stroke:.5pt,inset:(x:5.45pt,top:7pt,bottom:7pt),above:0pt,below:0pt,ti)
    let c={
      block(sticky:true,above:0pt,below:0pt,{
        row([#strong[本活页参照以下提纲撰写，突出目标导向、问题意识、学科视角，要求逻辑清晰，层次分明，内容翔]],indent:21pt,size:10.5pt,h:31.2pt)
        row([#strong[实，排版规范。除“研究基础”外，本表与《申请书》表二内容一致，总字数不超过 7000 字。]],size:10.5pt,h:24.7pt)
      })
      for i in range(7){
        block(height:20pt * lines.at(i).len(),sticky:true,above:0pt,below:0pt,{
          for (j,t) in lines.at(i).enumerate(){if j==0 {first-row(i,t)}else{row(t,indent:98.5pt)}}
        })
        if i < 6 {context {let c0=s(keys.at(i));if measure(block(width:493.1pt,c0)).height>.1pt {block(above:5pt,below:5pt,c0)}}}
        if i==5 {for (j,w) in works.enumerate(){par([#(j+1). #w.join("；")])}}
        if i==6 and (slots.at("bibliography", default: none) not in (none, [], [ ])) {block(above:6pt,render-bib(s("bibliography")))}
      }
    }
    let h=calc.max(200pt,561.9pt - (title-height - 31.7pt))
    let natural=measure(block(width:493.1pt,c)).height+24pt
    block(width:100%,height:if natural>h {auto}else{h},breakable:natural>h,stroke:.5pt,inset:(x:5.45pt,top:17pt,bottom:7pt),above:0pt,below:0pt,c)
  }
  v(9pt)
  {
    set text(font:zh-kai,size:10.5pt,top-edge:10.5pt)
    set par(leading:20.7pt,spacing:20.7pt,first-line-indent:0pt)
    [说明： 1.活页文字表述中不得出现任何可能透露申请人身份的信息。]
    parbreak()
    pad(left:25.3pt,[
      2.课题名称要与《申报书》一致，一般不加副标题。前期相关代表性研究成果限报 5 项，只填成果名称、成果形式（如论文、专著、研究报告等）、作者排序、是否核心期刊等，#strong[不得填写作者姓名、单位、刊物或出版社名称、发表时间或刊期]等。申请人承担的已结项或在研项目、与本课题无关的成果等不能作为前期成果填写。申请人的前期成果不列入参考文献。
    ])
  }
}
