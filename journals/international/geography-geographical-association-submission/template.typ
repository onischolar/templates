#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let lead=15.6pt
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:2.54cm,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:.5in,leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure:set block(above:lead,below:lead)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.caption:c=>context{
    let n=if c.numbering==none{none}else{c.counter.display(c.numbering)}
    block(width:100%,sticky:true,[#c.supplement#if n!=none{[ #n]}. #c.body])
  }
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set footnote(numbering:"1")
  show footnote:f=>if f.numbering!="1"{f}else{
    counter("geography-note").step()
    context{
      let n=counter("geography-note").get().first()
      [#super(link(label("geography-note-"+str(n)),str(n)))#metadata((n:n,body:f.body))<geography-note>]
    }
  }
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:e=>if e.note.numbering!="1"{e}
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let notes()=context{
    let items=query(<geography-note>).map(m=>m.value)
    if items.len()>0 or present("notes"){
      heading(numbering:none,[Notes])
      set par(first-line-indent:0pt)
      for x in items{block(width:100%,[#metadata(none)#label("geography-note-"+str(x.n))#str(x.n). #x.body])}
      if present("notes"){s("notes")}
    }
  }
  if mode=="supplement"{
    heading(numbering:none,[Supporting materials])
    if has(meta.title){block(width:100%,strong(meta.title))}
    s("supplement")
    notes()
    if present("bibliography") or present("bib_manual"){
      heading(numbering:none,[References])
      if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
    }
  }else{
  if has(meta.title){block(width:100%,below:lead,sticky:true,align(center,strong(meta.title)))}
  block(width:100%,below:lead,align(center,g("geography_section",d:"Main article")))
  if named{
    set par(first-line-indent:0pt)
    let corr=people.position(a=>a.at("corresponding",default:false))
    if corr==none{corr=people.position(a=>has(a.at("email",default:"")))}
    for (i,a) in people.enumerate(){
      block(width:100%,a.name)
      for u in a.at("affiliation_list",default:()){block(u.name)}
      for v in (a.at("email",default:""),a.at("address",default:"")){if has(v){block(v)}}
      if i==corr{block([Corresponding author])}
    }
  }
  section([Abstract],"abstract")
  if meta.keywords_list.len()>0{block(width:100%,[#strong([Keywords:]) #meta.keywords_list.join("; ")])}
  s("body");s("figures");s("tables")
  if has(g("word_count")){block(width:100%,[*Word count:* #g("word_count")])}
  if named{section("Acknowledgements","acknowledgements")}
  section("Disclosure statement",if named{"conflicts"}else{"conflicts-blind"})
  if named{section("Funding","funding")}
  section("Data availability statement",if named{"data-availability"}else{"data-availability-blind"})
  let ai=if named{"ai-declaration"}else{"ai-declaration-blind"}
  if present(ai){section("Declaration of generative AI use",ai)}
  else if g("ai_not_used",d:false){heading(numbering:none,[Declaration of generative AI use]);[The authors report generative AI was not used in their research or preparation of this manuscript.]}
  if named{
    section("Notes on contributors","author-note")
    if people.any(a=>has(a.at("orcid",default:""))){
      heading(numbering:none,[ORCID])
      for a in people{if has(a.at("orcid",default:"")){block(width:100%,[#a.name #a.orcid])}}
    }
  }
  if present("bibliography") or present("bib_manual"){
    heading(numbering:none,[References])
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  notes()
  if present("appendix"){{
    let append-label=[Appendix]
    set heading(numbering:(..n)=>if n.pos().len()==1{[#append-label #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())},supplement:append-label)
    counter(heading).update(0)
    s("appendix")
  }}
  if mode=="complete"{section("Supporting materials","supplement")}
  else if present("supplement"){block(width:100%,[Supporting materials are supplied separately.])}
  }
}
