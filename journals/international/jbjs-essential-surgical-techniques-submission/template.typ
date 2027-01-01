#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let mode=meta.at("document_part",default:"complete")
  let kind=meta.at("article_type",default:"procedure")
  let lead=3.55pt
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Calibri",)+latin-sans,size:11pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:13.55pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(width:100%,above:10pt,below:5pt,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%,sticky:true)
  set table(align:left+top,inset:4pt)
  let section(title,k)=if present(k){heading(numbering:none,title);s(k);parbreak()}
  let writing-ai=if named{"ai-declaration"}else{"ai-declaration-blind"}
  let note=(if named{s("acknowledgements")}else{none},if present(writing-ai){[#strong[AI use:] #s(writing-ai)]}else{none}).filter(has)
  let title()=if has(meta.title){block(width:100%,below:10pt,[#strong(meta.title)#if people.len()==0 and note.len()>0 and mode in ("main","complete"){footnote(note.join(parbreak()))}])}
  let identity()=if named{
    let all-degrees=meta.at("author_degrees",default:"");let ds=if has(all-degrees){all-degrees.split(";")}else{()}
    let labels=people.enumerate().map(((i,a))=>{
      let own-degrees=("degree","credentials").map(k=>a.at(k,default:"")).filter(has).join(", ")
      let suffix=(own-degrees,ds.at(i,default:"")).filter(has).dedup().join(", ")
      if has(suffix){a.name+", "+suffix}else{a.name}
    })
    if labels.len()>0{block([#strong(labels.join(", "))#if note.len()>0{footnote(note.join(parbreak()))}])}
    if people.len()==0 and has(all-degrees){block([#all-degrees])}
    else if ds.len()>people.len(){block(ds.slice(people.len()).join("; "))}
    for a in people{
      let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
      let details=units+("department","location","address","email").map(k=>a.at(k,default:"")).filter(has)
      if has(a.at("present_address",default:"")){details.push("Present address: "+a.present_address)}
      if details.len()>0{block([#a.name: #details.join("; ")])}
    }

  }
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:11pt,leading:lead,entry-spacing:10pt,hanging-indent:.25in)}else{s("bib_manual")}
  }
  let field(l,k)=if present(k){heading(numbering:none,l);s(k);parbreak()}
  let proc-fields=(([Background:], "abstract-background"),([Description:], "abstract-description"),([Alternatives:], "alternatives"),([Rationale:], "rationale"),([Expected Outcomes:], "expected-outcomes"),([Important Tips], "important-tips"))
  let pp-fields=(( [Description:], "abstract-description"),([Use Cases:], "use-cases"),([Pearls], "pearls"),([Pitfalls], "pitfalls"))
  let selected=if kind=="pearls"{pp-fields}else{proc-fields}
  let excluded=if kind=="pearls"{proc-fields.filter(x=>x.last()!="abstract-description")}else{pp-fields.filter(x=>x.last()!="abstract-description")}
  let abstract()={
    if present("abstract") or selected.any(x=>present(x.last())){
      heading(numbering:none)[Abstract]
      if present("abstract"){s("abstract");parbreak()}
      for (l,k) in selected{field(l,k)}
    }
    field([Acronyms and Abbreviations],"abbreviations")
  }
  let other-content()={
    for (l,k) in excluded{field(l,k)}
    if present("body"){heading(numbering:none)[Additional narrative];oni-run-in-headings(s("body"),levels:(4,5))}
    if present("appendix"){{set heading(supplement:[Appendix],numbering:"A.1");counter(heading).update(0);show heading.where(level:1):h=>block(width:100%,above:10pt,below:5pt,sticky:true,strong([Appendix #counter(heading).display(h.numbering). #h.body]));s("appendix")}}
    section("Notes","notes")
    s("figures");s("tables")
    section("Supplementary material","supplement")
  }
  if mode=="additional"{title();other-content();references();return}
  if mode=="cover"{title();if named{s("cover-letter")};return}
  title();identity()
  field([Published outcomes of this procedure can be found at:],"outcomes-citations")
  abstract()
  if mode=="complete"{other-content()}
  else if not present("abstract") and not selected.any(x=>present(x.last())) and present("body"){oni-run-in-headings(s("body"),levels:(4,5))}
  section("Methods-related AI disclosure",if named{"ai-methods-declaration"}else{"ai-methods-declaration-blind"})
  if mode=="complete"{if named{section("Author contributions","author-contributions")};section("Disclosures",if named{"conflicts"}else{"conflicts-blind"});section("Funding",if named{"funding"}else{"funding-blind"})}
  references()
  if named and mode=="complete"{section("Cover letter","cover-letter")}
}
