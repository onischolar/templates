#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let title=m("title")
  let person=if named{meta.authors.map(a=>a.name).first(default:"")}else{""}
  let sheet=(paper:"a4",margin:(top:25mm,bottom:20mm,left:25mm,right:20mm))
  let humanities=m("discipline")=="humanities"
  let nodes(x)=if x.has("children"){x.children}else{(x,)}
  set document(title:title,author:if person==""{()}else{(person,)})
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:28pt,justify:true)
  let central(c,z:15pt)=block(width:100%,sticky:true,{
    set par(first-line-indent:0pt,justify:false,leading:8pt,spacing:0pt)
    align(center,text(c,font:zh-sans,size:z,weight:"bold"))
  })
  if named and has(s("cover")){page(..sheet,header:none,footer:none,s("cover"))}
  set page(..sheet,header:none,footer:context align(center,text(size:10.5pt,counter(page).display("1"))),footer-descent:6mm)
  counter(page).update(1)
  let front-heading(c)={
    show heading:it=>central(it.body)
    heading(c,numbering:none)
  }
  if nodes(slots.body).any(x=>x.func()==heading){
    central([目　录],z:16pt)
    v(20pt)
    {
      set par(first-line-indent:0pt,spacing:8pt,leading:6pt)
      show outline.entry:it=>{
        let z=(15pt,14pt,12pt,10.5pt).at(it.level - 1,default:10.5pt)
        text(it,font:zh-sans,size:z,weight:"bold")
      }
      outline(title:none,depth:4,indent:1em)
    }
    pagebreak(weak:true)
  }
  central(title,z:16pt)
  if has(s("abstract")){
    v(20pt)
    front-heading([摘要])
    {
      set text(size:14pt)
      set par(leading:6pt,spacing:26pt)
      s("abstract")
      if meta.keywords_list.len()>0{
        parbreak()
        set par(first-line-indent:0pt)
        [#text([关键词],font:zh-sans,size:15pt,weight:"bold")： #meta.keywords_list.join(" ")]
      }
    }
    pagebreak(weak:true)
  }
  if has(s("abstract-en")){
    set text(font:latin-serif,lang:"en",size:14pt)
    set par(leading:6pt,spacing:26pt)
    if has(m("title_en")){align(center,text(m("title_en"),size:16pt,weight:"bold"))}
    v(20pt)
    {
      show heading:it=>block(width:100%,sticky:true,align(center,text(it.body,size:15pt,weight:"bold")))
      heading([Abstract],numbering:none)
    }
    s("abstract-en")
    if meta.keywords_en_list.len()>0{
      parbreak()
      set par(first-line-indent:0pt)
      [#strong[Keywords:] #meta.keywords_en_list.join(" ")]
    }
    pagebreak(weak:true)
  }
  if not has(s("abstract")) and not has(s("abstract-en")) and slots.body!=[]{v(20pt)}
  let num(..a)={
    let n=a.pos()
    let d=n.len()
    let i=n.last()
    if not humanities{numbering("1.1",..n)}
    else if d==1{numbering("一、",i)}
    else if d==2{numbering("（一）",i)}
    else if d==3{numbering("1、",i)}
    else if d==4{numbering("（1）",i)}
    else{numbering("1.1",..n)}
  }
  set heading(numbering:num)
  show heading.where(level:1):set heading(supplement:[章])
  show heading:it=>{
    let z=(15pt,14pt,12pt,10.5pt).at(it.level - 1,default:10.5pt)
    set text(font:zh-sans,size:z,weight:"bold")
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
    block(width:100%,sticky:true,above:32pt,below:16pt,if it.level==1{align(center,it)}else{pad(left:2em,it)})
  }
  set figure(numbering:n=>numbering("1.1",counter(heading).get().first(),n),gap:6pt)
  show figure:set block(above:20pt,below:20pt)
  show figure.caption:set text(font:zh-kai,size:12pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:3pt)
  set table(inset:4pt)
  set math.equation(numbering:n=>[(#numbering("1.1",counter(heading).get().first(),n))],supplement:[式])
  set footnote(numbering:page-footnotes("①"))
  show footnote.entry:set text(size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:2pt)
  {
    show heading.where(level:1):it=>{
      if it.numbering!=none{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
      it
    }
    slots.body
  }
  if has(s("bibliography")){
    pagebreak(weak:true)
    front-heading([参考文献])
    set text(font:zh-fangsong,size:10.5pt)
    render-bib(s("bibliography"),size:10.5pt,leading:6pt,entry-spacing:6pt)
  }
  if named and has(s("acknowledgements")){
    pagebreak(weak:true)
    front-heading([致　谢])
    s("acknowledgements")
  }
  if has(s("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:(..a)=>{
      let n=a.pos()
      if n.len()==1{[附录 #numbering("A",n.first())]}else{numbering("A.1",..n)}
    })
        show heading.where(level:1):it=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      it
    }
    set figure(numbering:n=>numbering("A1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A1",counter(heading).get().first(),n))])
    if not nodes(s("appendix")).any(x=>x.func()==heading and x.depth==1){heading([附录 A],numbering:none);counter(heading).update(1)}
    s("appendix")
  }
  if named and has(s("declaration")){
    pagebreak(weak:true)
    front-heading([原创性声明])
    s("declaration")
    v(24pt)
    align(right,[学生签名：#h(32mm)])
    v(16pt)
    align(right,[日期：#h(24mm)])
  }
}
