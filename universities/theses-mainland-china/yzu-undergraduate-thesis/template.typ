#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve the original manuscript heading label on the real semantic heading.
  let labeled(h, target:none) = if target==none {h} else {[#h#target]}

  let b=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let has(k)=k in slots and slots.at(k)!=[]
  let names=if b{()}else{meta.authors.map(x=>x.name)}
  let s=zh-serif
  let hei=latin-serif.slice(0,-2)+zh-sans
  let scheme=g("numbering_scheme")
  let nodes(t)=if t.func()==[].func(){t.children}else{(t,)}
  let root(t)=t.func()==heading and t.depth==1
  let cent(t,n:12pt,f:s,w:"regular")=align(center,{
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
    text([#t],size:n,font:f,weight:w)
  })
  let ns(..a)={
    let ds=a.pos();let i=ds.len();let n=ds.last();let z=numbering("一",n)
    if scheme=="1"{
      if i==1{[#z、]}else if i==2{[（#z）]}else if i==3{[#n.#h(.5em)]}else{[（#n）]}
    }else if scheme=="2"{
      if i==1{[第#(z)章#h(.7em)]}else if i==2{[#z、]}else if i==3{[（#z）]}else{[#n.#h(.5em)]}
    }else if scheme=="3"{
      if i==1{[第#(z)章#h(.7em)]}else if i==2{[第#(z)节#h(.7em)]}else if i==3{[#z、]}else{[（#z）]}
    }else if i==1{[#n.#h(.60em)]}else{[#numbering("1.1",..ds)#h(.55em)]}
  }
  let abstract(label,body,f:zh-kai)=block(width:100%,{
    set par(first-line-indent:0pt,justify:true,leading:6pt,spacing:6pt)
    text(label,font:if f==latin-serif{latin-serif}else{hei},size:12pt,weight:"bold")
    h(.4em);text(body,font:f,size:12pt)
  })
  let named-heading(t,target:none)={
    show heading:it=>block(width:100%,sticky:true,above:12pt,below:12pt,cent(t,n:15pt,f:hei,w:"bold"))
    labeled(heading(t,numbering:none),target:target)
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  if not b and g("cover_pdf")!=""{oni-embed-pdf-pages(g("cover_pdf"))}
  set page(paper:"a4",margin:(top:22mm,bottom:22mm,left:30mm,right:20mm),numbering:none,
    header:align(center,move(dx:-5mm,text([扬州大学本科生毕业设计（论文）],font:s,size:9pt))),
    header-ascent:10mm,
    footer:context align(center,move(dx:-5mm,text(counter(page).display("1"),size:10.5pt,font:latin-serif))),
    footer-descent:7mm - 10.5pt)
  counter(page).update(1)
  set text(font:s,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:6pt,spacing:6pt)
  cent(meta.title,n:18pt,f:hei,w:"bold")
  if not b{
    let by=([#g("cohort") #g("major")],names.join("、"),if g("supervisor")==""{[]}else{[指导教师：#g("supervisor")]})
    if g("cohort")!="" or g("major")!="" or names.len()>0 or g("supervisor")!=""{
      v(10pt);cent([#by.join(h(.75em))],n:12pt,f:zh-fangsong)
    }
  }
  if has("abstract"){
    v(12pt);abstract([摘要：],slots.abstract)
    if meta.keywords_list.len()>0{abstract([关键词：],meta.keywords_list.join("；"))}
  }
  if has("abstract-en"){
    v(12pt);abstract([Abstract: ],slots.at("abstract-en"),f:latin-serif)
    if meta.keywords_en_list.len()>0{abstract([Keywords: ],meta.keywords_en_list.join("; "),f:latin-serif)}
  }
  set heading(numbering:ns)
  show heading:it=>{
    let k=it.level
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
    set text(overhang:false)
    block(width:100%,sticky:true,inset:(top:12pt),below:12pt,
      align(if k==1{center}else{left},text(it,size:if k==1{15pt}else if k==2{14pt}else{12pt},font:hei,weight:"bold")))
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:image):it=>{
    it
  }
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.6em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:s,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:0pt)
  set table(align:center+horizon,stroke:none,inset:(x:3pt,y:4pt))
  show table:set text(font:s,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  show table:it=>{
    let h=it.children.at(0,default:none)
    if h!=none and h.func()==table.header and not it.children.any(x=>x.func()==table.hline){
      table(columns:it.columns,table.header(table.hline(stroke:1pt),..h.children,table.hline(stroke:.5pt)),..it.children.slice(1),table.hline(stroke:1pt))
    }else{it}
  }
  set math.equation(supplement:[式],number-align:right)
  show footnote.entry:set text(font:s,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  slots.body
  if not b and has("acknowledgements"){named-heading([致谢]);slots.acknowledgements}
  if slots.bibliography!=none and slots.bibliography!=[]{
    named-heading([参考文献]);render-bib(slots.bibliography,size:12pt,leading:6pt,entry-spacing:6pt)
  }
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if has("appendix"){pagebreak(weak:true);render-appendix(slots.appendix)}
}
