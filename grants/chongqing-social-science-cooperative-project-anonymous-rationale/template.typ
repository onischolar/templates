#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let sl(k)=slots.at(k,default:[])
  let has(v)=v != none and v != [] and v != [ ] and v != ""
  let keys=("topic-statement","rationale","body","innovation","outcomes","bibliography")
  let names=("选题说明","选题依据","研究内容","创新之处","预期成果","参考文献")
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
    if it.placement==none {block(above:line,below:line,it)}
    else {set place(clearance:calc.max(line.to-absolute(),place.clearance.to-absolute()));it}
  }
  v(13.6pt)
  block(width:100%,height:33.45pt,above:0pt,below:0pt,sticky:true,
    align(center,text(font:zh-serif,weight:"bold",size:22pt,top-edge:22pt)[重庆市社会科学规划（合作）项目论证活页]))
  block(width:100%,above:0pt,below:0pt,sticky:true,inset:(x:5.5pt,top:9.15pt,bottom:7.55pt),stroke:.5pt,
    text(font:zh-sans,size:15pt,top-edge:15pt)[项目名称：#meta.title])
  let number(i)=strong(str(i+1)+(if i < 3 {". "}else{"."})+"["+names.at(i)+"]")
  let line(v,x,y,size:12pt)=block(width:100%,height:y,above:0pt,below:0pt,pad(left:x,text(size:size,top-edge:size,v)))
  let summary = [
    #line(strong[本活页参照以下提纲撰写，突出目标导向、问题意识、学科视角，要求逻辑清晰，层次分明，内容翔],21pt,31.2pt,size:10.5pt)
    #line(strong[实，排版规范。本表与《申请书》表二内容一致，总字数不超过 5000 字。],0pt,25pt,size:10.5pt)
  ]
  let narrative={
    summary
    if blank {
      line([#number(0) #strong[选题所研究的具体问题、研究视角和核心概念（300 字以内）。]],19pt,20pt)
      line([#number(1) 国内外相关研究的学术史梳理及研究进展（略写）；相对于已有研究的独],19pt,20pt)
      line([到学术价值和应用价值。],91.5pt,20pt)
      line([#number(2) 本项目研究的主要目标、重点难点、整体框架、研究计划及其可行性等。],19pt,20pt)
      line([（框架思路要列出提纲或目录）],91.5pt,20pt)
      line([#number(3) 在学术观点、研究方法等方面的特色和创新。],19pt,20pt)
      line([#number(4) 成果形式、宣传转化及预期学术价值和社会效益等。（略写）],19pt,20pt)
      line([#number(5) 开展本项目研究的主要中外参考文献。（略写）],19pt,12pt)
    } else {
      for (i,k) in keys.enumerate() {
        let val=sl(k)
        block(above:0pt,below:8pt,sticky:has(val),pad(left:19pt,number(i)))
        if has(val) {if k=="bibliography" {render-bib(val)}else{val}}
      }
    }
  }
  block(width:100%,height:if blank {596.5pt}else{auto},above:0pt,below:0pt,breakable:not blank,
    inset:(x:5.5pt,top:if blank {18.95pt}else{8pt},bottom:8pt),stroke:(left:.5pt,right:.5pt,bottom:.5pt),narrative)
  v(11.15pt)
  block(breakable:false,pad(left:-.2pt,[
    #set text(font:zh-kai,size:10.5pt,top-edge:10.5pt)
    #set par(leading:20.7pt,spacing:20.7pt,justify:false)
    #block(width:100%,above:0pt,below:20.7pt,[说明： 1.活页文字表述中不得出现任何可能透露申请人身份的信息。])
    #block(width:100%,above:0pt,below:0pt,pad(left:36pt,[2.课题名称要与《申请书》一致，一般不加副标题。]))
  ]))
}
