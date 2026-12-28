#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let design=m("document_kind")=="design"
  let title=m("title")
  let name=if meta.is_blind{""}else{meta.authors.map(a=>a.name).first(default:"")}
  set document(title:title,author:if name==""{()}else{(name,)})
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:(top:25mm,bottom:25mm,left:30mm,right:20mm),
    footer:context align(center,text(font:zh-serif,size:12pt,[第 #counter(page).display("1") 页（共 #counter(page).final().first() 页）])),
    footer-descent:10mm,header:none)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:10pt,spacing:10pt)
  let centerline(x,z:16pt,f:zh-sans,w:"bold",lead:8pt)=block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:0pt)
    align(center,text(x,font:f,size:z,weight:w))
  })
  centerline(title)
  v(22pt)
  if not meta.is_blind{
    centerline([重庆工商大学　#m("major")　#m("grade")　#m("class_name")　#name],z:12pt,f:zh-fangsong,w:"regular")
    if m("supervisor")!=""{centerline([指导教师　#m("supervisor")],z:12pt,f:zh-fangsong,w:"regular")}
  }
  if has("abstract"){
    v(22pt)
    {
      set text(font:zh-fangsong)
      set par(first-line-indent:0pt,justify:true)
      [中文摘要：#s("abstract")]
      if meta.keywords_list.len()>0{parbreak();[关键词：#meta.keywords_list.join("；")]}
    }
  }
  if has("abstract-en"){
    {
      set text(font:latin-serif)
      set par(first-line-indent:0pt,justify:false)
      [Abstract: #s("abstract-en")]
      if meta.keywords_en_list.len()>0{parbreak();[Key Words: #meta.keywords_en_list.join("; ")]}
    }
  }
  let nodes(x)=if x.has("children"){x.children}else{(x,)}
  if design and nodes(slots.body).any(x=>x.func()==heading){
    pagebreak(weak:true)
    centerline([目　录])
    v(12pt)
    {
      set par(first-line-indent:0pt,leading:10pt,spacing:10pt)
      outline(title:none,depth:3,indent:1em)
    }
    pagebreak(weak:true)
  }else{v(10pt)}
  let num(..a)={
    let n=a.pos()
    let i=n.last()
    let d=n.len()
    if d==1{[#numbering("一",i)、]}
    else if d==2{numbering("1、",i)}
    else if d==3{numbering("（1）",i)}
    else{numbering("1.1",..n)}
  }
  set heading(numbering:num,supplement:[节])
  show heading.where(level:1):set heading(supplement:[章])
  let body-heading(it)={
    let l=it.level
    let z=(15pt,14pt,12pt).at(l - 1,default:12pt)
    set text(font:if l<=2{zh-sans}else{zh-serif},size:z,weight:if l<=2{"bold"}else{"regular"})
    set par(first-line-indent:0pt,justify:false,leading:calc.max(0pt,22pt-z),spacing:0pt)
    block(width:100%,sticky:true,above:if l==1{21pt}else{10pt},below:10pt,
      if l==1{align(center,it)}else if l==2{block(inset:(left:2em),it)}else{block(inset:(left:2em),it)})
  }
  let reset-heading(it)={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    it
  }
  set figure(numbering:n=>numbering("1.1",counter(heading).get().first(),n),gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt)
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set table(inset:5pt)
  set math.equation(numbering:n=>[(#numbering("1.1",counter(heading).get().first(),n))],supplement:[式])
  show footnote.entry:set text(size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt)
  {
    show heading:body-heading
    show heading.where(level:1):reset-heading
    slots.body
  }
  if has("bibliography"){
    v(44pt)
    {
      show heading:it=>block(width:100%,sticky:true,below:10pt,centerline(it.body,z:14pt))
      heading([参考文献],numbering:none)
    }
    set text(font:zh-fangsong,size:12pt)
    render-bib(s("bibliography"),leading:10pt,entry-spacing:10pt)
  }
  if has("appendix"){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:(..a)=>{
      let n=a.pos()
      if n.len()==1{[附录 #numbering("A",n.first())]}else{numbering("A.1",..n)}
    })
    show heading.where(level:1):it=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      block(width:100%,sticky:true,above:12pt,below:10pt,{
      set text(font:zh-sans,size:16pt,weight:"bold")
      set par(first-line-indent:0pt,justify:false)
      align(left,it)
      })
    }
    show heading.where(level:2):body-heading
    show heading.where(level:3):body-heading
    set figure(numbering:n=>numbering("A1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A1",counter(heading).get().first(),n))])
    if not nodes(s("appendix")).any(x=>x.func()==heading and x.depth==1){heading([附录 A],numbering:none);counter(heading).update(1)}
    s("appendix")
  }
  if has("acknowledgements") and not meta.is_blind{heading([致谢],numbering:none);s("acknowledgements")}
}
