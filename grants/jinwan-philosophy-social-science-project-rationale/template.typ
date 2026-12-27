#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let sl(k) = slots.at(k,default:[])
  let has(v) = v != none and v != [] and v != [ ] and v != ""
  let keys = ("research-context","body","previous-results","bibliography")
  let blank = not keys.any(k => has(sl(k)))
  set document(title:meta.title,author:())
  set page(paper:"a4",margin:(left:72pt,right:73.28pt,top:72pt,bottom:79pt))
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(leading:4pt,spacing:4pt,justify:true)
  set heading(numbering:"1.1")
  show heading: set text(size:12pt,font:zh-sans)
  show heading: set block(above:4pt,below:4pt,sticky:true)
  show figure.where(kind:image): it => context {
    let line = text.size + par.leading
    if it.placement == none {block(above:line,below:line,it)}
    else {set place(clearance:calc.max(line.to-absolute(),place.clearance.to-absolute()));it}
  }
  block(width:100%,height:32.4pt,above:0pt,below:0pt,sticky:true,[
    #place(dx:18.1pt,dy:8.45pt,text(font:zh-sans,size:16pt,top-edge:16pt)[附件 2])
    #place(dx:183pt,dy:12.45pt,text(size:12pt,top-edge:12pt)[登记号：])
  ])
  let headline(v) = block(width:100%,height:28.95pt,above:0pt,below:0pt,sticky:true,
    align(center,text(font:zh-serif,weight:"bold",size:22pt,top-edge:22pt,v)))
  headline([金湾区 2026-2027 年度哲学社会科学规划])
  headline([课题设计论证（活页）])
  block(width:100%,height:51.1pt,above:0pt,below:0pt,sticky:true,
    align(center,pad(top:7.95pt,text(font:zh-kai,weight:"bold",fill:rgb("#ff0000"),size:14pt,top-edge:14pt)[（本表不得出现申报者姓名、单位等有关信息，否则取消资格审查）])))
  block(width:100%,height:100pt,above:0pt,below:0pt,sticky:true,
    [
      #pad(left:18.1pt,right:18.1pt,top:2pt,text(font:zh-sans,size:16pt,top-edge:16pt)[课题名称(必填)：#meta.title])
      #if blank { place(dx:18.1pt,dy:28.65pt,line(length:3.5pt,stroke:.8pt)) }
    ])
  let note-line(v) = block(width:100%,height:16pt,above:0pt,below:0pt,text(v))
  let guidance = [
    #set text(font:zh-serif,size:10.5pt,top-edge:10.5pt)
    #note-line(strong[一、本表格填写内容：])
    #note-line([1.本课题国内外研究现状评述，选题意义和价值。])
    #note-line([2.本课题研究的主要内容和重点难点，主要观点和创新之处，基本思路和方法。])
    #note-line([3.课题负责人近年来的前期相关研究成果和主要参考文献（两类共限填 20 项）。])
    #note-line(strong[二、注意事项：])
    #note-line([1.活页文字表述中不得直接或间接透露个人相关背景材料。])
    #note-line([2.“前期相关研究成果”只填写成果形式、成果数量、发表刊物或出版社名称、独著或合著等信])
    #note-line([息，不能填写成果名称、作者姓名及单位、发表时间等直接或间接透露申请人背景资料的信息。])
    #note-line([3.课题负责人的相关著作不列入参考文献。])
    #note-line([4.本表用于匿名评审。])
    #note-line([5.限 4000 字以内。])
  ]
  let frame = (top:1pt,left:1pt,right:1pt,bottom:.5pt)
  block(width:100%,height:if blank {448.75pt}else{auto},above:0pt,below:0pt,breakable:not blank,
    inset:(x:5.5pt,top:if blank {3.8pt}else{6pt},bottom:6pt),stroke:frame,[
      #if not blank {
        let names = ("1. 研究现状、选题意义和价值","2. 研究内容、重点难点、观点创新与研究方法","3. 前期相关研究成果","主要参考文献")
        for (i,k) in keys.enumerate() {
          let val = sl(k)
          block(above:4pt,below:4pt,sticky:has(val),strong(names.at(i)))
          if has(val) {
            if k == "bibliography" {render-bib(val)} else {val}
          }
        }
        v(8pt)
      }
      #guidance
    ])
  if blank {
    pagebreak(weak:true)
    v(.5pt)
    block(width:100%,height:688.75pt,above:0pt,below:0pt,stroke:frame)
  }
}
