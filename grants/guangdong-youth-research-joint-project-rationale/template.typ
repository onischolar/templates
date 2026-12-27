#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let sl(k) = slots.at(k,default:[])
  let has(v) = v != none and v != [] and v != [ ] and v != ""
  let main = sl("body")
  let refs = sl("bibliography")
  let conditions = sl("research-conditions")
  let blank = not (has(main) or has(refs) or has(conditions))
  set document(title:meta.title,author:())
  set page(paper:"a4",margin:(left:59.7pt,right:59.7pt,top:72pt,bottom:if blank {46pt}else{72pt}))
  set text(font:zh-kai,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(leading:6pt,spacing:6pt,justify:true)
  set heading(numbering:"1.1")
  show heading: set text(size:12pt,font:zh-sans)
  show heading: set block(above:6pt,below:6pt,sticky:true)
  show figure.where(kind:image): it => context {
    let line = text.size + par.leading
    if it.placement == none {block(above:line,below:line,it)}
    else {set place(clearance:calc.max(line.to-absolute(),place.clearance.to-absolute()));it}
  }
  block(width:100%,height:31.6pt,above:0pt,below:0pt,sticky:true,
    pad(left:30.4pt,top:7.3pt,text(size:15pt,top-edge:15pt,font:zh-sans)[附件 #text(font:latin-serif)[3]]))
  let title(v,h) = block(width:100%,height:h,above:0pt,below:0pt,sticky:true,
    align(center,text(font:zh-serif,weight:"bold",size:22pt,top-edge:22pt,v)))
  title([#text(font:latin-serif,weight:"regular")[2026]年度广东省青少年研究共建课题],34.6pt)
  title([论证活页],26.05pt)
  let field(v,top,bottom,stroke) = block(width:100%,above:0pt,below:0pt,sticky:true,
    inset:(x:5.5pt,top:top,bottom:bottom),stroke:stroke,text(font:zh-sans,size:15pt,top-edge:15pt,v))
  field([课题指南序号：#meta.at("guide_number",default:"")],9.15pt,7.55pt,.5pt)
  field([课题名称：#meta.title],9.15pt,7.55pt,(left:.5pt,right:.5pt,bottom:.5pt))
  let line(v,x,y) = block(width:100%,height:y,above:0pt,below:0pt,pad(left:x,text(v)))
  let design = [一、#strong[课题设计论证（1000-3000 字）：]]
  let assurance = strong[二、完成项目的条件和保证：]
  let narrative = {
    if blank {
      line(strong[本表与《申请书》相关内容一致，篇幅不够可另附页。],0pt,18pt)
      line([#design 本课题研究的选题依据，同类课题国内外相关],21pt,18pt)
      line([研究状况；研究内容、研究对象、研究方法、框架思路、重点难点、主要目标、研究计],0pt,18pt)
      line([划及其可行性；理论意义和实践意义；本课题的创新之处；预期成果、成果去向及预期],0pt,18pt)
      line([社会效益等；主要中外参考文献。],0pt,18pt)
      line([#assurance 主持人和主要成员曾完成哪些重要研究课题；已有与本],21pt,18pt)
      line([课题相关的研究成果；完成本课题的研究能力和保障条件等。],0pt,12pt)
    } else {
      block(above:0pt,below:6pt,sticky:has(main) or has(refs),pad(left:21pt,design))
      if has(main) {main}
      if has(refs) {
        block(above:6pt,below:6pt,sticky:true,strong[主要中外参考文献])
        render-bib(refs)
      }
      block(above:6pt,below:6pt,sticky:has(conditions),pad(left:21pt,assurance))
      if has(conditions) {conditions}
    }
  }
  block(width:100%,height:if blank {416.5pt}else{auto},above:0pt,below:0pt,breakable:not blank,
    inset:(x:5.5pt,top:3.95pt,bottom:8pt),stroke:(left:.5pt,right:.5pt,bottom:.5pt),narrative)
  let note(v, gap:31.2pt) = block(width:100%,height:gap,above:0pt,below:0pt,text(v))
  pad(left:30.4pt,right:30.4pt,top:11.15pt,[
    #set text(font:zh-kai,size:10.5pt,top-edge:10.5pt)
    #set par(leading:20.7pt,spacing:20.7pt,justify:true)
    #if blank {
      set pad(right:-7pt)
      note([说明：1.活页文字表述中不得直接或间接透露个人姓名及所在单位等相关信息否则取消参])
      note([评资格。2.课题名称要与《申请书》一致。前期相关研究成果只填成果名称、成果形式])
      note([（如论文、专著、研究报告等）、作者排序、是否核心期刊等，#strong[不得填写作者姓名、单位]])
      note([#strong[刊物或出版社名称、发表时间或刊期]等。申请人承担的已结项或在研项目、与本课题无关])
      note([的成果等不能作为前期成果填写。申请人的前期成果不列入参考文献。],gap:10.5pt)
    } else [
      说明：1.活页文字表述中不得直接或间接透露个人姓名及所在单位等相关信息否则取消参评资格。2.课题名称要与《申请书》一致。前期相关研究成果只填成果名称、成果形式（如论文、专著、研究报告等）、作者排序、是否核心期刊等，#strong[不得填写作者姓名、单位刊物或出版社名称、发表时间或刊期]等。申请人承担的已结项或在研项目、与本课题无关的成果等不能作为前期成果填写。申请人的前期成果不列入参考文献。
    ]
  ])
}
