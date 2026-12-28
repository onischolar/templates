#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let ms=meta.lang_code=="ms"
  let t(m,e)=if ms {m} else {e}
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named {meta.authors} else {()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:meta.lang_code)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:0pt)
  let field(label,v)=if has(v) {
    heading(numbering:none,label)
    v
    parbreak()
  }
  let pair(label,v)=if has(v) {
    parbreak()
    [#strong(label) #v]
    parbreak()
  }
  show heading:set text(size:12pt,top-edge:12pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:27.6pt,below:lead)
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(style:"italic")
  show figure.where(kind:image):set figure(supplement:t([Rajah],[Figure]))
  show figure.where(kind:table):set figure(supplement:t([Jadual],[Table]))
  show figure.caption:set block(width:100%)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  show figure.caption:set align(left)
  show figure:set block(above:12pt,below:12pt)
  set table(align:left+top,inset:(x:5pt,y:5pt))
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show footnote.entry:set text(size:10pt,top-edge:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:3pt)
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+right)
  set heading(numbering:none)
  show heading.where(level:1):h=>block(width:100%,sticky:true,above:27.6pt,below:lead,strong(upper(h.body)))
  let author-name(i,a)=a.name
  let title-line(c)=if has(c){block(width:100%,sticky:true,below:lead,align(left,strong(c)))}
  title-line(meta.title)
  title-line(g("translated_title"))
  if named {
    let names=authors.enumerate().map(((i,a))=>[#author-name(i,a)#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}])
    if names.len()>0{strong(names.join(", "));parbreak()}
    for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
    for a in authors.filter(a=>a.at("corresponding",default:false)){pair([Correspondence],a.at("email",default:""))}
  }
  let same=if ms{s("abstract-ms")}else{s("abstract-en")}
  let primary=if has(s("abstract")) and has(same){[#s("abstract")#parbreak()#same]}else if has(s("abstract")){s("abstract")}else{same}
  let translated=if ms{s("abstract-en")}else{s("abstract-ms")}
  let keys=meta.at("keywords_list",default:()).join("; ")
  let keys2=if has(g("translated_keywords")){g("translated_keywords")}else{meta.at("keywords_en_list",default:()).join("; ")}
  let abs(label,body,key-label,words,lang)=if has(body){set text(lang:lang);field(label,body);pair(key-label,words)}
  abs(t([ABSTRAK],[ABSTRACT]),primary,t([Kata kunci:],[Keywords:]),keys,if ms{"ms"}else{"en"})
  abs(t([ABSTRACT],[ABSTRAK]),translated,t([Keywords:],[Kata kunci:]),keys2,if ms{"en"}else{"ms"})
  let art-data(f,group)=context {
    let p=oni-parts(f)
    let data=if p==none {(body:f.body,title:if f.caption==none {none}else{f.caption.body},translated:none,note:none,footnotes:none)} else {p}
    pdf.artifact([#metadata((kind:f.kind,n:f.counter.at(f.location()).first(),numbering:f.numbering,supplement:f.supplement,label:f.at("label",default:none),body:data.body,title:data.title,translated:data.translated,note:data.note,footnotes:data.footnotes,group:group))<art-item>])
  }
  let raw-data(tbl,group)=pdf.artifact([#metadata((kind:table,n:none,numbering:none,supplement:t([Jadual],[Table]),label:none,body:tbl,title:none,translated:none,note:none,footnotes:none,group:group))<art-item>])
  show ref:r=>context {
    let data=query(<art-item>).map(m=>m.value).find(v=>v.label==r.target)
    if data!=none and query(<art-item>).map(m=>m.value).filter(v=>v.kind==data.kind and v.n!=none).len()==1{link(r.target,data.supplement)}else{r}
  }
  let capture(c,group:0)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context {
      art-data(f,group)
      let num=if f.numbering!=none and query(<art-item>).map(m=>m.value).filter(v=>v.kind==f.kind and v.n!=none).len()!=1 {numbering(f.numbering,f.counter.at(f.location()).first())} else {[]}
      block(above:6pt,below:6pt,[#t([Letakkan], [Insert]) #f.supplement #num #t([di sini], [here])])
    }
    show table:tbl=>{raw-data(tbl,group);pdf.artifact(block(above:6pt,below:6pt,t([Letakkan jadual di sini], [Insert table here])))}
    c
  }
  let replay(kind:none,legend:false,fresh:true,group:none)=context {
    for (i,item) in query(<art-item>).map(m=>m.value).filter(v=>(kind==none or v.kind==kind) and (group==none or v.group==group)).enumerate() {
      if fresh {pagebreak(weak:true)}
      let caption-label=item.supplement
      let title=if item.numbering!=none and item.n!=none {block(width:100%,above:if item.kind==image {5pt}else{0pt},below:5pt,sticky:kind==table or item.kind==table,[#strong[#caption-label#if query(<art-item>).map(m=>m.value).filter(v=>v.kind==item.kind and v.n!=none).len()!=1 {[ #numbering(item.numbering,item.n)]}.] #if item.title!=none {item.title}])} else {item.title}
      if item.kind==table {title}
      if not legend {if item.kind==table {item.body} else {align(center,item.body)}}
      if item.kind==image {title}
      if item.translated!=none {block(item.translated)}
      if item.note!=none {block(item.note)}
      item.footnotes
    }
  }
  if has(s("body")){capture(s("body"))}
  if named{field(t([PENGHARGAAN],[Acknowledgments]),s("acknowledgements"))}
  if has(s("bibliography")) or has(s("bib_manual")) {
    heading(numbering:none,t([RUJUKAN],[References]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:12.7mm)}else{s("bib_manual")}
  }
  if has(s("figures")){capture(s("figures"),group:1)}
  if has(s("tables")){capture(s("tables"),group:1)}
  replay()
  if has(s("appendix")) {
    pagebreak(weak:true)
    set heading(numbering:"A.1",supplement:t([Lampiran],[Appendix]))
    counter(heading).update(0)
    show heading.where(level:1):h=>block(width:100%,sticky:true,align(left,context [#t([Lampiran],[Appendix]) #counter(heading).display(h.numbering) #h.body]))
    set figure(numbering:n=>numbering("A.1",calc.max(counter(heading).get().first(),1),n))
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(counter(heading).get().first(),1),n))])
    let reset()={counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
    let nodes=s("appendix").at("children",default:(s("appendix"),))
    for el in nodes {
      if el.func()==heading and el.at("depth",default:el.at("level",default:1))==1 {reset()}
      el
    }
  }
}
