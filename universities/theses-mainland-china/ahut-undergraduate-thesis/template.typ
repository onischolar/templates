#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let independent=m("numbering")!="continuous"
  let continuation(page,last)=if page>0{
    context {
      let f=query(selector(figure.where(kind:table)).before(here())).last(default:none)
      if f!=none and f.caption!=none{
        let n=f.caption.counter.at(f.location()).first()
        block(width:100%,align(right,text([续表#numbering(f.numbering,n)],font:zh-serif,size:10.5pt)))
      }
    }
  }
  show: oni-academic-defaults.with(continued:continuation)
  let named=not meta.is_blind
  let title=m("title")
  let name=if named{meta.authors.map(a=>a.name).first(default:"")}else{""}
  let sheet=(paper:"a4",margin:(top:28mm,bottom:25mm,left:25mm,right:25mm))
  let header-text=[安徽工业大学毕业设计（论文）]
  set document(title:title,author:if name==""{()}else{(name,)})
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let centered(c,z:16pt)=block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
    align(center,text(c,font:zh-sans,size:z,weight:"bold"))
  })
  let form(k)=if named and has(s(k)){page(..sheet,numbering:none,header:none,footer:none,s(k))}
  form("cover")
  form("assignment")
  form("declaration")
  set page(..sheet,numbering:"I",number-align:center+bottom,
    header:align(center,text(header-text,font:zh-serif,size:14pt)),
    footer:context align(center,text(size:10.5pt,counter(page).display("I"))),
    footer-descent:6mm)
  counter(page).update(1)
  let firstabs=has(s("abstract"))
  let enabs=has(s("abstract-en"))
  centered(title,z:18pt)
  if has(m("subtitle")){centered(m("subtitle"),z:14pt)}
  if firstabs{
    v(12pt)
    centered([摘要],z:16pt)
    v(6pt)
    s("abstract")
    if meta.keywords_list.len()>0{
      parbreak()
      set par(first-line-indent:0pt)
      [#strong[关键词：]#meta.keywords_list.join("；")]
    }
    pagebreak(weak:true)
  }
  if enabs{
    if not firstabs{pagebreak(weak:true)}
    set text(font:latin-serif,lang:"en")
    if has(m("title_en")){align(center,text(m("title_en"),font:latin-serif,size:16pt,weight:"bold"))}
    v(12pt)
    align(center,text([Abstract],font:latin-serif,size:16pt,weight:"bold"))
    v(6pt)
    s("abstract-en")
    if meta.keywords_en_list.len()>0{
      parbreak()
      set par(first-line-indent:0pt)
      [#strong[Keywords:] #meta.keywords_en_list.join("; ")]
    }
    pagebreak(weak:true)
  }
  let nodes(x)=if x.has("children"){x.children}else{(x,)}
  if nodes(slots.body).any(x=>x.func()==heading){
    if not firstabs and not enabs{pagebreak(weak:true)}
    centered([目　录],z:18pt)
    v(12pt)
    {
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
      outline(title:none,depth:3,indent:1em)
    }
    pagebreak(weak:true)
  }
  if has(s("symbols")){
    centered([符号表])
    v(12pt)
    s("symbols")
    pagebreak(weak:true)
  }
  set page(..sheet,numbering:"1",number-align:center+bottom,
    header:align(center,text(header-text,font:zh-serif,size:14pt)),
    footer:context align(center,text(size:10.5pt,counter(page).display("1"))),
    footer-descent:6mm)
  counter(page).update(1)
  let num(..ns)={
    let n=ns.pos()
    let i=n.last()
    let d=n.len()
    let kind=m("heading_style")
    if kind=="chinese"{
      if d==1{numbering("一、",i)}else if d==2{numbering("（一）",i)}else if d==3{numbering("1．",i)}else if d==4{numbering("（1）",i)}else{numbering("1.1",..n)}
    }else if kind=="mixed"{
      if d==1{[第#numbering("一",i)章]}else if d==2{numbering("一、",i)}else if d==3{numbering("（一）",i)}else if d==4{numbering("1．",i)}else{numbering("1.1",..n)}
    }else if kind=="named"{
      if d==1{[第#numbering("一",i)章]}else if d==2{[第#numbering("一",i)节]}else if d==3{numbering("一、",i)}else if d==4{numbering("（一）",i)}else{numbering("1.1",..n)}
    }else{
      if d==1{numbering("1．",i)}else if d<=3{numbering("1.1",..n)}else if d==4{numbering("（一）",i)}else{numbering("1.1",..n)}
    }
  }
  set heading(numbering:num,supplement:[节])
  show heading.where(level:1):set heading(supplement:[章])
  show heading.where(level:1,body:[结论]):set heading(numbering:none)
  show heading.where(level:1,body:[结束语]):set heading(numbering:none)
  show heading:it=>{
    let z=(18pt,15pt,14pt).at(it.level - 1,default:12pt)
    set text(font:zh-sans,size:z,weight:"bold")
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
    block(width:100%,sticky:true,above:12pt,below:6pt,if it.level==1{align(center,it)}else{it})
  }
  show heading.where(level:1):it=>{
    if independent and it.numbering!=none{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    it
  }
  set figure(numbering:if independent{n=>numbering("1.1",counter(heading).get().first(),n)}else{"1"},gap:6pt)
  show figure.where(kind:image):set figure(supplement:context if query(figure.where(kind:image)).len()==1{[附图]}else{[图]})
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt)
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt)
  set table(inset:4pt)
  set math.equation(numbering:if independent{n=>[(#numbering("1.1",counter(heading).get().first(),n))]}else{"(1)"},supplement:[式])
  show footnote.entry:set text(size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  slots.body
  if has(s("bibliography")){pagebreak(weak:true);heading([参考文献],numbering:none);render-bib(s("bibliography"),size:12pt,leading:6pt,entry-spacing:6pt)}
  if named and has(s("acknowledgements")){pagebreak(weak:true);heading([致谢],numbering:none);s("acknowledgements")}
  if has(s("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:(..a)=>{
      let n=a.pos()
      if n.len()==1{[附录 #numbering("A",n.first())]}else{numbering("A.1",..n)}
    })
    if independent{
      set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
      set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
      if not nodes(s("appendix")).any(x=>x.func()==heading and x.depth==1){heading([])}
      s("appendix")
    }else{
      if not nodes(s("appendix")).any(x=>x.func()==heading and x.depth==1){heading([])}
      s("appendix")
    }
  }
}
