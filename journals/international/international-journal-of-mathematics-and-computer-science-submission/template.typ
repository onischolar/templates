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
  set page(paper:"us-letter",margin:(inside:89pt,outside:134pt,top:176pt,bottom:46pt),header-ascent:34pt,header:context{
    let n=counter(page).get().first()
    if n>1{
      let r=if calc.odd(n){if has(g("short_title")){g("short_title")}else{meta.title}}else if named{if has(g("short_authors")){g("short_authors")}else{authors.map(a=>a.name).join(", ")}}else{""}
      pdf.artifact(text(size:12pt,if calc.odd(n){[#r #h(1fr) #n]}else{[#n #h(1fr) #r]}))
    }
  })
  set text(font:("Latin Modern Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:2.5pt,spacing:2.5pt,first-line-indent:(amount:17.5pt,all:false),justify:true)
  set heading(numbering:"1.1")
  show heading:set text(weight:"bold",size:17.2pt)
  show heading:set block(above:12pt,below:9pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(weight:"bold",size:14.4pt)
  show heading.where(level:3):set text(weight:"bold",size:12pt)
  set math.equation(numbering:n=>context{numbering(if query(selector(<ijmcs-appendix>).before(here())).len()>0{"(A.1)"}else{"(1.1)"},calc.max(1,counter(heading).get().first()),n)},number-align:right)
  let kinds=env-kinds.filter(k=>k not in ("proof","algorithm"))
  let envnum(n)=context{numbering(if query(selector(<ijmcs-appendix>).before(here())).len()>0{"A.1"}else{"1.1"},calc.max(1,counter(heading).get().first()),calc.max(1,kinds.map(k=>counter(figure.where(kind:k)).get().first()).sum()))}
  show heading.where(level:1):h=>{if h.numbering!=none{for k in kinds{counter(figure.where(kind:k)).update(0)}};h}
  show figure.where(kind:"theorem"):set figure(numbering:envnum)
  show figure.where(kind:"lemma"):set figure(numbering:envnum)
  show figure.where(kind:"proposition"):set figure(numbering:envnum)
  show figure.where(kind:"corollary"):set figure(numbering:envnum)
  show figure.where(kind:"definition"):set figure(numbering:envnum)
  show figure.where(kind:"example"):set figure(numbering:envnum)
  show figure.where(kind:"remark"):set figure(numbering:envnum)
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering!=none and r.supplement==auto{link(r.target,[Equation #numbering(if query(selector(<ijmcs-appendix>).before(e.location())).len()>0{"(A.1)"}else{"(1.1)"},calc.max(1,counter(heading).at(e.location()).first()),counter(math.equation).at(e.location()).first())])}else if e!=none and e.func()==figure and e.kind in kinds and e.numbering!=none and r.supplement==auto{
      let p=e.location()
      let pat=if query(selector(<ijmcs-appendix>).before(p)).len()>0{"A.1"}else{"1.1"}
      link(r.target,[#e.supplement #numbering(pat,calc.max(1,counter(heading).at(p).first()),kinds.map(k=>counter(figure.where(kind:k)).at(p).first()).sum())])
    }else{r}
  }
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10.95pt)
  set figure(gap:6pt)
  set figure.caption(separator:[: ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:2.6pt,spacing:2.6pt)
  show figure.caption:set align(center)
  show figure.caption:set text(size:12pt)
  set table(inset:3pt)
  show table:set text(size:11pt)
  show table:set par(first-line-indent:0pt,leading:2.6pt,spacing:2.6pt)
  show raw.where(block:true):set block(above:7pt,below:7pt)
  show figure.where(kind:"algorithm"):set block(above:7pt,below:7pt)
  show regex("[!-~]{48,}"):x=>x.text.clusters().chunks(9).map(v=>v.join("")).join(sym.zws)
  let title-block()={
    align(center,block(above:0pt,below:12pt,strong(text(size:17.2pt,meta.title))))
  }
  if mode=="supplement"{
    title-block();head([Supplementary material],s("supplementary"))
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:2.5pt,entry-spacing:2.5pt)}else{s("bib_manual")};return
  }
  if mode=="cover-letter"{
    title-block()
    if named{block(authors.map(a=>a.name).join(", "));head([Cover letter],s("cover-letter"))}
    return
  }
  title-block()
  if named{
    align(center,block(above:4pt,text(size:12pt,weight:"bold",authors.map(a=>[#a.name#if has(marks(a)){super(marks(a))}#if a.at("corresponding",default:false){super("*")}]).join(", "))))
    for (i,u) in all-units.enumerate(){align(center,block(above:2pt,text(size:12pt,[#super(str(i+1)) #u])))}
    for a in authors{
      let fields=(a.at("address",default:""),a.at("present_address",default:""),a.at("orcid",default:""),a.at("note",default:""),a.at("email",default:"")).filter(has)
      if fields.len()>0{align(center,block(above:3pt,text(size:12pt,[#a.name: #fields.join("; ")])))}
    }
    s("title-note");s("author-note")
  }
  if has(g("submission_date")){align(center,[(Received #g("submission_date"))])}
  if has(s("abstract")){
    block(inset:(x:29pt),above:12pt,below:12pt,[
      #set text(size:10.95pt)
      #set par(first-line-indent:16pt,leading:2.6pt,spacing:2.6pt)
      #align(center,strong[Abstract])
      #s("abstract")
    ])
  }
  let front=if meta.keywords_list.len()>0 or has(g("msc_primary")) or has(g("msc_secondary")){[
    #if meta.keywords_list.len()>0{block([*Key words and phrases:* #meta.keywords_list.join(", ")])}
    #if has(g("msc_primary")) or has(g("msc_secondary")){block([*AMS (MOS) Subject Classifications:* #g("msc_primary") #g("msc_secondary")])}
  ]}else{[]}
  if has(front){footnote(numbering:n=>[],front);counter(footnote).update(0)}
  slots.body
  s("tables");s("figures")
  if has(s("appendix")){
    [#metadata(none)<ijmcs-appendix>]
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
  if named{head([Acknowledgment],s("acknowledgements"))}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:2.5pt,entry-spacing:2.5pt)}else{s("bib_manual")}
  }
  if mode=="complete" and has(s("supplementary")){pagebreak(weak:true);head([Supplementary material],s("supplementary"))}
  if named and has(s("cover-letter")){
    if mode=="complete"{pagebreak(weak:true);head([Cover letter],s("cover-letter"))}
  }
}
