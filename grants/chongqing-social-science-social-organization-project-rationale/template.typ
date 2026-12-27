#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let sl(k)=slots.at(k,default:[])
  let has(v)=v != none and v != [] and v != [ ] and v != ""
  let keys=("topic-statement","rationale","body","innovation","outcomes","bibliography")
  let names=("选题说明","选题依据","研究内容","创新之处","预期成果","参考文献")
  let blank=not keys.any(k=>has(sl(k)))
  set document(title:meta.title,author:())
  set page(paper:"a4",margin:(left:62.2pt,right:62.1pt,top:104.9pt,bottom:99.2pt))
  set text(font:zh-fangsong,lang:"zh",size:16pt,top-edge:16pt,bottom-edge:0pt)
  set par(leading:9pt,spacing:9pt,justify:true)
  set heading(numbering:"1.1")
  show heading: set text(size:16pt,font:zh-sans)
  show heading: set block(above:9pt,below:9pt,sticky:true)
  show figure.where(kind:image): it => context {
    show grid:g=>block(breakable:false,sticky:true,g)
    let line=text.size+par.leading
    if it.placement==none {block(above:line,below:line,it)}
    else {set place(clearance:calc.max(line.to-absolute(),place.clearance.to-absolute()));it}
  }
  block(width:100%,height:53.6pt,above:0pt,below:0pt,sticky:true,
    pad(left:18.4pt,top:18.9pt,text(font:zh-sans,size:16pt,top-edge:16pt)[附件 #text(font:latin-serif)[3]]))
  block(width:100%,height:33.45pt,above:0pt,below:0pt,sticky:true,
    align(center,text(font:zh-serif,weight:"bold",size:22pt,top-edge:22pt)[重庆市社会科学规划社会组织项目活页]))
  block(width:100%,above:0pt,below:0pt,sticky:true,inset:(x:5.5pt,top:12.05pt,bottom:10.55pt),stroke:.5pt,
    text(font:zh-sans,size:15pt,top-edge:15pt)[项目名称：#meta.title])
  let number(i)=strong(str(i+1)+".【"+names.at(i)+"】")
  let line(v,x,y)=block(width:100%,height:y,above:0pt,below:0pt,pad(left:x,text(v)))
  let summary = [
    #line([本活页参照以下提纲撰写，突出目标导向、问题意识、学科视角，],21pt,25pt)
    #line([要求逻辑清晰，层次分明，内容翔实，排版规范。本表与《申请书》表],0pt,25pt)
    #line([二内容一致，总字数不超过 5000 字。],0pt,25pt)
  ]
  let narrative={
    summary
    if blank {
      line([#number(0) 选题所研究的具体问题、研究视角和核心概念],21pt,25pt)
      line([（300 字以内）。],0pt,25pt)
      line([#number(1) 国内外相关研究的学术史梳理及研究进展（略],21pt,25pt)
      line([写）；相对于已有研究的独到学术价值和应用价值。],0pt,25pt)
      line([#number(2) 本项目研究的主要目标、重点难点、整体框架、研],21pt,25pt)
      line([究计划及其可行性等。（框架思路要列出提纲或目录）],0pt,25pt)
      line([#number(3) 在学术观点、研究方法等方面的特色和创新。],21pt,25pt)
      line([#number(4) 成果形式、宣传转化及预期学术价值和社会效益],21pt,25pt)
      line([等。（略写）],0pt,25pt)
      line([#number(5) 开展本项目研究的主要中外参考文献。（略写）],21pt,55.9pt)
      line([（可另附页）],32pt,16pt)
    } else {
      for (i,k) in keys.enumerate() {
        let val=sl(k)
        block(above:0pt,below:9pt,sticky:has(val),pad(left:21pt,number(i)))
        if has(val) {if k=="bibliography" {render-bib(val)}else{val}}
      }
      block(above:9pt,below:0pt,pad(left:32pt,[（可另附页）]))
    }
  }
  block(width:100%,height:if blank {446.6pt}else{auto},above:0pt,below:0pt,breakable:not blank,
    inset:(x:5.5pt,top:if blank {4.25pt}else{8pt},bottom:8pt),stroke:(left:.5pt,right:.5pt,bottom:.5pt),narrative)
  v(4.55pt)
  block(breakable:false,pad(left:35.5pt,right:0pt,[
    #set text(font:zh-fangsong,size:14pt,top-edge:14pt)
    #block(width:100%,above:0pt,below:7pt,[说明：1.活页文字表述中不得出现任何可能透露申请人身份的信息。])
    #block(width:100%,above:0pt,below:0pt,pad(left:48.9pt,[2.课题名称要与《申请书》一致，一般不加副标题。]))
  ]))
}
