#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(quote-inset:(left:.5in))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","complete","title")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  let lead=15.6pt
  let paragraph-gap=lead
  set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:paragraph-gap,justify:false)
  show quote.where(block:true):set par(first-line-indent:0pt,leading:lead)
  show quote.where(block:true):set block(above:lead,below:lead)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:1):set par(first-line-indent:0pt)
  show heading.where(level:2):set par(first-line-indent:0pt)
  show heading.where(level:3):set par(first-line-indent:0pt)
  show heading.where(level:1):set block(width:100%,above:lead,below:lead,sticky:true)
  show heading.where(level:2):set block(width:100%,above:lead,below:lead,sticky:true)
  show heading.where(level:3):set block(width:100%,above:lead,below:lead,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set figure(gap:6pt)
  show image.where(alt:none):set image(alt:"Description not supplied.")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:it=>context{
    if it.kind in (image,table){block(width:100%,below:4pt,sticky:true,align(left)[#strong[#it.supplement #it.counter.display(it.numbering)]#linebreak()#emph(it.body)])}else{it}
  }
  show figure.caption:set block(above:6pt,below:6pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set math.equation(numbering:"(1)")
  // Body commentary is endnotes; the explicitly identified title note stays native.
  set footnote(numbering:"1")
  let title-mark=n=>"*"
  show footnote:f=>{
    if f.numbering==title-mark{f}else{counter("content-note").step();context [#super(str(counter("content-note").get().first()))#metadata((n:counter("content-note").get().first(),body:f.body,location:f.location()))<content-note>]}
  }
  show footnote.entry:e=>context{if not query(<content-note>).any(m=>m.value.location==e.note.location()){e}}
  let print-notes()=context{
    let entries=query(<content-note>).map(m=>m.value)
    if entries.len()>0 or present("notes"){
      heading[Notes]
      for e in entries{block(width:100%,text(size:10pt,[#e.n. #e.body]))}
      s("notes")
    }
  }
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,align(center,[#strong(meta.title)#if present(if named{"title-note"}else{"title-note-blind"}){footnote(numbering:title-mark,s(if named{"title-note"}else{"title-note-blind"}))}]))}
  let identity()=if named{
    set par(first-line-indent:0pt,leading:3.8pt,spacing:6pt)
    for a in people{
      let units=a.affiliation_list.map(u=>u.name).filter(has).dedup()
      block(strong(a.name))
      if units.len()>0{block(units.join("; "))}
      let details=("department","address","location","email","orcid","phone","present_address","note").map(k=>a.at(k,default:"")).filter(has).dedup()
      if details.len()>0{block(details.join("; "))}
    }
    let a=people.find(p=>p.at("corresponding",default:false))
    if a==none{a=people.find(p=>has(p.at("email",default:"")))}
    if a!=none{block([Corresponding author: #a.name#if has(a.at("email",default:"")){[, #a.email]}])}
    section("Contact details","contact-details")
  }
  let abstract()={
    set par(first-line-indent:0pt)
    if present("abstract"){heading(numbering:none)[Abstract];s("abstract");parbreak()}
    if meta.keywords_list.len()>0{block(strong([Keywords: #meta.keywords_list.join(", ")]))}
  }
  let declarations()={
    if named{for (a,k) in (("Acknowledgments","acknowledgements"),("Funding","funding"),("Author contributions","author-contributions")){section(a,k)}}
    for (a,k) in (("Conflicts of interest","conflicts"),("Ethics","ethics"),("Informed consent","consent-participate"),("Data availability","data-availability"),("AI disclosure","ai-use")){section(a,if named{k}else{k+"-blind"})}
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let appendix()=if present("appendix"){context{
    let h=counter(heading).get()
    let f=counter(figure.where(kind:image)).get()
    let tb=counter(figure.where(kind:table)).get()
    let e=counter(math.equation).get()
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):x=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      x
    }
    set figure(numbering:n=>numbering("A",calc.max(1,counter(heading).get().first()))+str(n))
    set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first()))#n)])
    let c=s("appendix")
    if not c.at("children",default:(c,)).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading[Appendix]}
    c;parbreak()
    counter(heading).update(h);counter(figure.where(kind:image)).update(f);counter(figure.where(kind:table)).update(tb);counter(math.equation).update(e)
  }}
  if mode=="supplement"{heading[Supplementary material];s("supplement");s("supplementary");return}
  title();identity()
  if mode=="title"{declarations();return}
  abstract()
  if present("body"){oni-run-in-headings(s("body"),levels:(4,5))};s("figures");s("tables")
  declarations()
  refs()
  appendix()
  section("Additional figure captions","figure-legends")
  section("Additional table notes","table-legends")
  if mode=="complete"{section("Supplementary material","supplement");s("supplementary")}
  else if present("supplement") or present("supplementary"){block([Supplementary material is supplied separately.])}
  print-notes()
}
