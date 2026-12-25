#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let keep-label(source,h) = {
    let tag=if source==none{none}else{source.at("label",default:none)}
    if tag==none{h}else{[#h#tag]}
  }
  show:oni-academic-defaults
  let b=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let ns=if b{()}else{meta.authors.map(a=>a.name)}
  let face=latin-serif+zh-serif
  let hei=latin-sans+zh-sans
  let kai=zh-kai
  let geo=(paper:"a4",margin:(top:25mm,bottom:25mm,left:30mm,right:25mm))
  let new()=pagebreak(weak:true)
  let parts(x)=if x.func()==[].func(){x.children}else{(x,)}
  let body=parts(slots.body)
  let c(x,n:12pt,font:face,weight:"regular")=block(width:100%,align(center,{
    set par(first-line-indent:0pt,justify:false,leading:7pt,spacing:7pt)
    text(x,size:n,font:font,weight:weight)
  }))
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:21pt,spacing:21pt,justify:true)
  page(..geo,header:none,footer:none,numbering:none,{
    v(190pt);c([重庆大学网络教育学院],n:22pt,font:hei,weight:"bold")
    v(22pt);c([毕业设计（论文）],n:26pt,font:hei,weight:"bold")
    v(50pt)
    let linevalue(v,font:kai,n:15pt)=block(width:100%,stroke:(bottom:.6pt),inset:(bottom:3pt),{
      set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
      text(v,font:font,size:n)
    })
    block(inset:(x:37pt),{
      set text(font:hei,size:15pt,weight:"bold")
      grid(columns:(3em,1fr),column-gutter:8pt,[题目],linevalue(meta.title,font:hei,n:16pt))
    })
    if not b{
      v(35pt)
      let fields=(([学生所在校外学习中心],g("centre")),([批次 层次 专业],g("cohort")),
        ([学　　　　号],g("student_id")),([学　　　　生],ns.join("、")),([指　导　教　师],g("supervisor")),([起　止　日　期],g("period")))
      block(inset:(x:37pt),{
        set text(font:face,size:15pt)
        grid(columns:(10.1em,1fr),row-gutter:18pt,column-gutter:7pt,align:left+horizon,..fields.map(((k,v))=>(k,linevalue(v))).flatten())
      })
    }
  })
  let foot(f)=context c(counter(page).display(f))
  let num(..xs)=if xs.pos().len()==1{numbering("1.",..xs.pos())}else{numbering("1.1",..xs.pos())}
  set heading(numbering:num)
  show heading:x=>{
    let l=x.level
    let print=if l<=3{x}else{x.body}
    set text(size:if l==1{14pt}else{12pt},font:if l<=2{hei}else{face},weight:"bold")
    set par(first-line-indent:0pt,leading:19pt,spacing:19pt,justify:false)
    block(width:100%,above:8pt,below:8pt,sticky:true,print)
  }
  set page(..geo,header:none,footer:foot("I"),footer-descent:6mm,numbering:"I")
  counter(page).update(1)
  if "abstract" in slots{
    {show heading:x=>c([摘　要],n:14pt,font:hei,weight:"bold");heading([中文摘要],numbering:none)}
    v(15pt);slots.abstract
    if meta.keywords_list.len()>0{
      block(above:18pt,{set par(first-line-indent:0pt);[#strong[关键词：]#meta.keywords_list.join("　")]})
    }
  }
  if "abstract-en" in slots{
    new();c([Abstract],n:14pt,weight:"bold");v(15pt)
    set text(font:latin-serif,lang:"en");slots.at("abstract-en")
    if meta.keywords_en_list.len()>0{block(above:18pt,{set par(first-line-indent:0pt);[#strong[Keywords: ]#meta.keywords_en_list.join("; ")]})}
  }
  if body.any(x=>x.func()==heading and x.depth<=3){
    new();c([目　录],n:14pt,font:hei,weight:"bold");v(13pt)
    show outline.entry:r=>link(r.element.location(),{
      set par(first-line-indent:0pt,leading:12.5pt,spacing:12.5pt,justify:false)
      r.indented(r.prefix(),[#r.body()#h(4pt)#box(width:1fr,repeat[·])#h(4pt)#r.page()])
    })
    outline(title:none,depth:3,indent:0pt)
  }
  new()
  set page(..geo,header:none,footer:foot("1"),footer-descent:6mm,numbering:"1")
  counter(page).update(1);counter(heading).update(0)
  set figure.caption(separator:h(.6em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  set table(align:center+horizon,inset:(x:3pt,y:3pt))
  show footnote.entry:set text(font:face,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
  slots.body
  let sec(t,x)={new();heading(t,numbering:none);x}
  if slots.at("bibliography",default:none) not in (none,[],[ ]){
    sec([参考文献],render-bib(slots.bibliography,size:12pt,leading:12.5pt,entry-spacing:12.5pt))
  }
  if "appendix" in slots{
    let special(x)=if x.func()==heading{keep-label(x,heading(x.body,level:calc.max(2,x.depth),numbering:none,outlined:false))}else{x}
    sec([附录],parts(slots.appendix).map(special).join())
  }
  if not b{
    if "acknowledgements" in slots{sec([致　谢],slots.acknowledgements)}
    for k in ("assignment_pdf","proposal_pdf","materials_pdf"){
      if g(k)!=""{new();oni-embed-pdf-pages(g(k))}
    }
  }
}
