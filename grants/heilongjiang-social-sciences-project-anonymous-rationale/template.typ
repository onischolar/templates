#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = context {
  show:oni-academic-defaults
  let sl(k)=slots.at(k,default:[])
  let has(v)=v != none and v != [] and v != [ ] and v != ""
  let keys=("topic-statement","rationale","body","innovation","outcomes","research-basis","bibliography")
  let names=("选题说明","选题依据","研究内容","创新之处","预期成果","研究基础","参考文献")
  let refs=slots.at("bib_entries",default:()).len()>0 or has(sl("bibliography"))
  let blank=not keys.any(k=>has(sl(k))) and not refs
  let raw-title=meta.at("title",default:"")
  let project-title=if raw-title==none{""}else{raw-title}
  set document(title:project-title,author:())
  set page(paper:"a4",margin:(left:62.6pt,right:64.7pt,top:85.4pt,bottom:75.55pt),
    foreground:pdf.artifact(place(top+left,dy:781.4pt,block(width:210mm,context align(center,move(dx:7.2pt,text(font:latin-serif,size:9pt,top-edge:9pt,bottom-edge:0pt,counter(page).display("1"))))))))
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(leading:8pt,spacing:8pt,justify:false)
  set table(align:left+top)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>context {
    show figure.caption:cap=>block(sticky:true,breakable:false,cap)
    if it.placement==none and measure(block(width:457pt,it)).height <= 180pt {block(breakable:false,it)} else {it}
  }
  set heading(numbering:"1.1")
  show heading: set text(size:12pt,font:zh-sans)
  show heading: set block(above:8pt,below:8pt,sticky:true)
  show figure.where(kind:image): it => context {
    let line=text.size+par.leading
    if it.placement==none {block(above:line,below:line,it)}
    else {set place(clearance:calc.max(line.to-absolute(),place.clearance.to-absolute()));it}
  }
  let scoring={
    set text(font:zh-serif,size:10.5pt,top-edge:10.5pt)
    set par(leading:8.8pt,spacing:8.8pt)
    table(columns:(29.8pt,118.3pt,118.5pt,112.5pt,26.2pt,71.3pt),
      rows:(31pt,30.9pt,80.6pt),stroke:.7pt,inset:(x:3.4pt,y:1pt),align:center+horizon,
      table.cell(colspan:6,text(font:zh-sans,size:16pt,top-edge:16pt,weight:"bold")[黑龙江省社科研究规划项目评审意见表]),
      table.cell(rowspan:2,[评#linebreak()价#linebreak()指#linebreak()标]),
      [选题方面],[论证方面],[研究基础],
      table.cell(rowspan:2,[分#linebreak()数]),
      table.cell(rowspan:2,[]),
      [主要考察选题的学术价#linebreak()值或应用价值，对国内#linebreak()外研究状况的论述和评#linebreak()价。],
      [主要考察研究内容、基#linebreak()本观点、研究思路、研#linebreak()究方法、创新之处。],
      [主要考察课题负责人#linebreak()的研究积累和成果。],
    )
  }
  v(10.4pt)
  block(width:476.6pt,above:0pt,below:0pt,breakable:false,move(dx:4.5pt,scoring))
  v(29.6pt)
  let title(v,h)=block(width:100%,height:h,above:0pt,below:0pt,sticky:true,
    align(center,move(dx:8.35pt,text(font:zh-sans,size:16pt,top-edge:16pt,v))))
  title([黑龙江省哲学社会科学研究规划项目],20pt)
  title([《课题论证》活页],30.6pt)
  let title-row=text(font:zh-sans,size:16pt,top-edge:16pt)[课题名称：#project-title]
  let title-h=calc.max(50.6pt,measure(block(width:457pt,title-row)).height+14pt)
  block(width:100%,height:title-h,above:0pt,below:0pt,sticky:true,
    inset:(x:5.5pt,top:7.8pt),stroke:.5pt,title-row)
  let number(i)=strong(str(i+1)+(if i < 3 {". "}else{"．"})+"["+names.at(i)+"]")
  let line(v,x,y,size:12pt)=block(width:100%,height:y,above:0pt,below:0pt,pad(left:x,text(size:size,top-edge:size,v)))
  let narrative={
    if blank {
      line([本表参照以下提纲撰写，突出目标导向、问题意识、学科视角，要求逻辑清晰，层次分明，内],21pt,19.3pt,size:10.5pt)
      line([容翔实，排版规范。除“研究基础”外，本表与《申请书》表二内容一致，总字数不超过 7000],0pt,19.3pt,size:10.5pt)
      line([字。],0pt,40.4pt,size:10.5pt)
      line([#number(0) 选题所研究的具体问题、研究视角和核心概念。（300 字以内）],19.1pt,20pt)
      line([#number(1) 国内外相关研究的学术史梳理及研究进展（略写）；相对于已有研],18.7pt,20pt)
      line([究特别是国家社科基金和省社科规划项目已立同类项目的独到学术价],96pt,20pt)
      line([值和应用价值。],96pt,20pt)
      line([#number(2) 本课题的研究对象、主要目标、重点难点、研究计划及其可行性],18.7pt,20pt)
      line([等。（框架思路要列出研究提纲或目录）],109.3pt,20pt)
      line([#number(3) 在学术观点、研究方法等方面的特色和创新。],19.1pt,20pt)
      line([#number(4) 成果形式、宣传转化及预期学术价值和社会效益等。（略写）],16.7pt,20pt)
      line([#number(5) 申请人前期相关代表性研究成果、核心观点等。（略写）],16.7pt,20pt)
      line([#number(6) 开展本课题研究的主要中外参考文献。（略写）],16.7pt,12pt)
    } else {
      for (i,k) in keys.enumerate() {
        let val=sl(k)
        block(above:0pt,below:8pt,sticky:has(val) or (k=="bibliography" and refs),pad(left:18.7pt,number(i)))
        if k=="bibliography" and refs {render-bib(val,size:12pt,leading:8pt)}
        else if k!="bibliography" and has(val){val}
      }
    }
  }
  block(width:100%,height:if blank {calc.max(270pt,397.2pt - (title-h - 50.6pt))}else{auto},above:0pt,below:0pt,breakable:not blank,
    inset:(x:5.5pt,top:if blank {13pt}else{8pt},bottom:8pt),stroke:(left:.5pt,right:.5pt,bottom:.5pt),narrative)
  let mark(v)=underline(strong(v),stroke:.6pt)
  let note-line(v,dx:0pt,h:31.2pt)=block(width:100%,height:h,above:0pt,below:0pt,pad(left:dx,text(v)))
  if blank {
    pagebreak(weak:true)
    block(width:100%,height:424pt,above:0pt,below:0pt,stroke:.5pt)
    v(23.4pt)
    pad(left:8.4pt,right:-25.9pt,[
      #set text(font:zh-serif,size:10.5pt,top-edge:10.5pt)
      #note-line([说明： 1.活页文字表述中#mark[不得出现任何可能透露申请人身份的信息]。])
      #note-line([2.课题名称要与《申请书》一致，一般不加副标题。前期相关代表性研究成果限报 5 项，只填成],dx:37.8pt)
      #note-line([果名称、成果形式（如论文、专著、研究报告等）、作者排序、是否核心期刊等，#mark[不得填写作者姓名、单]])
      #note-line([#mark[位、刊物或出版社名称、发表时间或刊期]等。申请人承担的已结项或在研项目、与本课题无关的成果等不])
      #note-line([能作为前期成果填写。申请人的前期成果不列入参考文献。],h:10.5pt)
    ])
  } else {
    v(11pt)
    block(breakable:false,pad(left:8.4pt,[
      #set text(font:zh-serif,size:10.5pt,top-edge:10.5pt)
      #set par(leading:20.7pt,spacing:20.7pt,justify:true)
      说明： 1.活页文字表述中#mark[不得出现任何可能透露申请人身份的信息]。

      2.课题名称要与《申请书》一致，一般不加副标题。前期相关代表性研究成果限报 5 项，只填成果名称、成果形式（如论文、专著、研究报告等）、作者排序、是否核心期刊等，#mark[不得填写作者姓名、单位、刊物或出版社名称、发表时间或刊期]等。申请人承担的已结项或在研项目、与本课题无关的成果等不能作为前期成果填写。申请人的前期成果不列入参考文献。
    ]))
  }
}
