#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"",())
  let mode=g("document_part",d:"manuscript")
  let safe(k)=if named{s(k)}else{s(k+"-blind")}
  let head(label,v)={if has(v){heading(numbering:none,label);v}}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let all-units=authors.map(units).flatten().dedup()
  let marks(a)=units(a).map(u=>str(all-units.position(v=>v==u)+1)).join(",")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:17.5mm,top:22mm,bottom:32mm),numbering:"1",number-align:bottom+center,header:context{
    let n=counter(page).get().first()
    if n>1{
      let r=if calc.odd(n){if has(g("short_title")){g("short_title")}else{meta.title}}else if named{if has(g("short_authors")){g("short_authors")}else{authors.map(a=>a.name).join(", ")}}else{""}
      pdf.artifact(align(center,text(font:latin-sans,size:10pt,r)))
    }
  })
  set text(font:("Latin Modern Roman",)+latin-serif,size:10.95pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:2.6pt,spacing:2.6pt,first-line-indent:(amount:6mm,all:true),justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(weight:"bold",size:10.95pt)
  show heading:set block(above:12pt,below:9pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)",number-align:left)
  let kinds=env-kinds.filter(k=>k!="proof")
  let envnum(n)=context{numbering(if query(<caim-appendix>).len()>0 and query(selector(<caim-appendix>).before(here())).len()>0{"A.1"}else{"1.1"},calc.max(1,counter(heading).get().first()),n)}
  show heading.where(level:1):h=>{if h.numbering!=none{for k in kinds{counter(figure.where(kind:k)).update(0)}};h}
  show figure.where(kind:"theorem"):set figure(numbering:envnum)
  show figure.where(kind:"lemma"):set figure(numbering:envnum)
  show figure.where(kind:"proposition"):set figure(numbering:envnum)
  show figure.where(kind:"corollary"):set figure(numbering:envnum)
  show figure.where(kind:"definition"):set figure(numbering:envnum)
  show figure.where(kind:"example"):set figure(numbering:envnum)
  show figure.where(kind:"remark"):set figure(numbering:envnum)
  show figure.where(kind:"algorithm"):set figure(numbering:envnum)
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering!=none and r.supplement==auto{link(r.target,[Equation #numbering(e.numbering,..counter(math.equation).at(e.location()))])}else if e!=none and e.func()==figure and e.kind in kinds and e.numbering!=none and r.supplement==auto{
      let p=e.location()
      let pat=if query(selector(<caim-appendix>).before(p)).len()>0{"A.1"}else{"1.1"}
      link(r.target,[#e.supplement #numbering(pat,calc.max(1,counter(heading).at(p).first()),counter(figure.where(kind:e.kind)).at(p).first())])
    }else{r}
  }
  set footnote(numbering:"a")
  show footnote.entry:set text(size:9pt)
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:2.6pt,spacing:2.6pt)
  show figure.caption:set align(center)
  show figure.caption:set text(size:9pt)
  set table(inset:3pt)
  show table:set text(size:10pt)
  show table:set par(first-line-indent:0pt,leading:2.6pt,spacing:2.6pt)
  show raw.where(block:true):set block(above:7pt,below:7pt)
  show regex("[!-~]{48,}"):x=>x.text.clusters().chunks(9).map(v=>v.join("")).join(sym.zws)
  let title-block()={
    align(center,block(above:0pt,below:12pt,strong(text(size:14.35pt,meta.title))))
  }
  if mode=="supplement"{
    title-block();head([Supplementary material],s("supplementary"))
    if has(s("bibliography")){render-bib(s("bibliography"),size:10.95pt,leading:1.25pt,entry-spacing:1.25pt)}else{s("bib_manual")};return
  }
  if mode=="cover-letter"{
    title-block()
    if named{block(authors.map(a=>a.name).join(", "));head([Cover letter],s("cover-letter"))}
    return
  }
  align(center,text(font:latin-sans,size:9pt,g("article_type",d:"Research Article")))
  title-block()
  if named{
    align(center,block(above:4pt,text(size:10pt,weight:"bold",authors.map(a=>[#a.name#if has(marks(a)){super(marks(a))}#if a.at("corresponding",default:false){super("*")}]).join(", "))))
    for (i,u) in all-units.enumerate(){align(center,block(above:2pt,text(size:10pt,[#super(str(i+1)) #u])))}
    let corresponding=authors.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:"")))
    if corresponding.len()==0 and authors.len()==1 and has(authors.first().at("email",default:"")){corresponding=authors}
    for a in corresponding{align(center,text(size:10pt,[#super("*") Email address for correspondence: #a.email]))}
    for a in authors{
      let fields=(a.at("address",default:""),a.at("present_address",default:""),a.at("orcid",default:""),a.at("note",default:"")).filter(has)
      let mail=if mode=="complete" and a not in corresponding{a.at("email",default:"")}else{""}
      if fields.len()>0 or has(mail){align(center,block(above:2pt,text(size:9pt,[#a.name: #(fields+if has(mail){(mail,)}else{()}).join("; ")])))}
    }
    if mode!="complete" and authors.any(a=>a not in corresponding and has(a.at("email",default:""))){block(text(size:9pt)[Additional author email addresses are supplied in the complete manuscript.])}
    s("title-note");s("author-note")
  }
  if has(s("abstract")){
    heading(numbering:none)[Abstract]
    block(inset:(left:6mm),above:4pt,below:5pt,text(size:9pt,s("abstract")))
  }
  if meta.keywords_list.len()>0{block(inset:(left:6mm),above:4pt,text(size:9pt,[#emph[Keywords:] #meta.keywords_list.join(", ")]))}
  if has(g("msc_primary")) or has(g("msc_secondary")){block(inset:(left:6mm),above:4pt,below:12pt,text(size:9pt,[#emph[AMS subject classification:] #g("msc_primary") #g("msc_secondary")]))}
  slots.body
  s("tables");s("figures")
  if has(s("appendix")){
    [#metadata(none)<caim-appendix>]
    counter(heading).update(0)
    set heading(numbering:"A.1.",supplement:[Appendix])
    show heading.where(level:1):h=>context{
      for k in kinds{counter(figure.where(kind:k)).update(0)}
      block(above:12pt,below:9pt,sticky:true,strong([Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body]))
    }
    s("appendix")
  }
  if named{
    head([Funding],s("funding"))
    head([Author contributions],s("author-contributions"))
  }
  head([Data availability],safe("data-availability"))
  head([Conflict of interest],safe("competing-interests"))
  head([AI declaration],s("ai-declaration"))
  if mode!="complete" and has(s("supplementary")){block([Supplementary material is supplied separately.])}
  if mode!="complete" and named and has(s("cover-letter")){block([The cover letter is supplied separately.])}
  if named{head([Acknowledgements],s("acknowledgements"))}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10.95pt,leading:1.25pt,entry-spacing:1.25pt)}else{s("bib_manual")}
  }
  if mode=="complete" and has(s("supplementary")){pagebreak(weak:true);head([Supplementary material],s("supplementary"))}
  if named and has(s("cover-letter")){
    if mode=="complete"{pagebreak(weak:true);head([Cover letter],s("cover-letter"))}
  }
}
