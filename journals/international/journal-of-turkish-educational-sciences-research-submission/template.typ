#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let tr=g("lang",d:"tr").starts-with("tr")
  let l(t,e)=if tr{t}else{e}
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let font=("Palatino Linotype",)+latin-serif
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center)
  set text(font:font,size:10pt,top-edge:10pt,bottom-edge:0pt)
  set par(leading:10.25pt,spacing:10.25pt,first-line-indent:12.5mm,justify:true)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold",top-edge:10pt)
  show heading:set par(first-line-indent:0pt,justify:false,leading:10.25pt,spacing:10.25pt)
  show heading:set block(width:100%,sticky:true,above:20.25pt,below:10.25pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  show figure:set block(above:10pt,below:10pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:3.5pt,spacing:3.5pt)
  show figure.caption:set text(size:10pt,top-edge:10pt)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,below:if c.kind==table{4pt}else{0pt},align(center,{
    let tag=[#c.supplement #c.counter.display(c.numbering).]
    if c.kind==table{strong(tag)}else{emph(tag)}
    [ #c.body]
  }))
  set figure(numbering:"1")
  set table(align:left+top,inset:4pt)
  show table.cell:set text(size:10pt,top-edge:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
  show table.cell.where(y:0):set text(weight:"bold",style:"italic")
  show footnote.entry:set text(font:font,size:10pt,top-edge:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:10.25pt,spacing:10.25pt)
  set math.equation(numbering:"(1)")
  let title(t)=block(width:100%,sticky:true,above:0pt,below:10pt,align(center,{
    set text(hyphenate:false)
    set par(first-line-indent:0pt,leading:5.6pt,spacing:5.6pt,justify:false)
    text(size:16pt,top-edge:16pt,weight:"bold",t)
  }))
  title(meta.title)
  if named and authors.len()>0{
    align(center,authors.map(a=>a.name).join(", "))
    for a in authors{
      let details=(a.at("affiliation_list",default:()).map(u=>u.name).join("; "),a.at("email",default:""),a.at("orcid",default:"")).filter(has)
      if details.len()>0{align(center,details.join(", "))}
    }
  }
  let keys=g("keywords_list",d:()).join(", ")
  let abst(contents,k,other:false)=if has(contents) or has(k){
    block(width:100%,above:8pt,below:8pt,{
      set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:true)
      if has(contents){
        block(sticky:true,strong(if other{l([Abstract],[Öz])}else{l([Öz],[Abstract])}))
        contents
        parbreak()
      }
      if has(k){align(left,[#strong(if other{l([Keywords],[Anahtar Kelimeler])}else{l([Anahtar Kelimeler],[Keywords])}): #k])}
    })
  }
  abst(s("abstract"),keys)
  let same=s(if tr{"abstract-tr"}else{"abstract-en"})
  let trans=s(if tr{"abstract-en"}else{"abstract-tr"})
  if has(same){abst(same,"")}
  if has(g("translated_title")){title(g("translated_title"))}
  abst(trans,g("translated_keywords"),other:true)
  s("body")
  s("figures")
  s("tables")
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(l([Kaynaklar],[References]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:10.25pt,entry-spacing:10.25pt,hanging-indent:12.5mm)}else{s("bib_manual")}
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:l([Ek],[Appendix]))
    show heading.where(level:1):h=>block(width:100%,sticky:true,context [#l([Ek],[Appendix]) #counter(heading).display(h.numbering). #h.body])
    set figure(numbering:n=>numbering("A.1",calc.max(counter(heading).get().first(),1),n))
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(counter(heading).get().first(),1),n))])
    let reset()={counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
    for el in s("appendix").at("children",default:(s("appendix"),)){
      if el.func()==heading and el.at("depth",default:el.at("level",default:1))==1{reset()}
      el
    }
  }
  if has(s("extended-abstract")){
    heading(l([Extended Summary],[Extended Summary]))
    s("extended-abstract")
  }
  let public(k)=s(if named{k}else{k+"-blind"})
  let statement(t,v,optional:false)=if not optional or has(v){
    heading(t,level:1,numbering:none)
    if has(v){v}else if named{l([Uygulanamaz.],[Not applicable.])}else{l([Anonim değerlendirme için belirtilmemiştir.],[Withheld for anonymous review.])}
    parbreak()
  }
  if has(s("body")){
    statement(l([Araştırmacıların Katkı Oranı Beyanı],[Author Contribution Statement]),public("author-contributions"))
    statement(l([Destek ve Teşekkür Beyanı],[Funding and Acknowledgment Statement]),if named{(s("funding"),s("acknowledgements")).filter(has).join(parbreak())}else{s("funding-blind")})
    statement(l([Çatışma Beyanı],[Conflict of Interest Statement]),public("competing-interests"))
    statement(l([Etik Kurul Beyanı],[Ethical Approval Statement]),public("ethics"))
    statement(l([Şeffaflık Beyanı],[Transparency Statement]),public("ai-disclosure"),optional:true)
  }
}
