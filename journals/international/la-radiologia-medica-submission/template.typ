#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let mode=meta.at("document_part",default:"main")
  let venue="La radiologia medica"
  let lead=3.8pt
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:10pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(width:100%,above:lead+8pt,below:lead,sticky:true)
  show heading.where(level:1):set text(size:10pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:lead,spacing:lead)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  set table(inset:4pt,align:left+top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(leading:lead,spacing:lead)
  show table.cell:set par(leading:lead,spacing:lead)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,it))
  let body-table(body)=context{
    let start=here()
    counter("sciento-table-note").update(0)
    {
      show footnote:f=>{
        counter("sciento-table-note").step()
        context{let mark=numbering("a",counter("sciento-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<sciento-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<sciento-table-note>).after(start).before(here()))
      for m in ns{block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<sciento-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  show: oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);if p.translated!=none{block(p.translated)}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{body-table(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let section(title,k)=if present(k){heading(numbering:none,title);s(k);parbreak()}
  let title()=if has(meta.title){
    let kinds=(research:"Original Article",review:"Review Article",short:"Short Report",letter:"Letter to the Editor",position:"Guidelines / Position Paper")
    block(width:100%,below:5pt,text(size:10pt,kinds.at(meta.at("article_type",default:"research"),default:"Original Article")))
    block(width:100%,below:9pt,text(size:10pt,weight:"bold",meta.title))
  }
  let identity()=if named{
    let corresponding=people.filter(a=>a.at("corresponding",default:false))
    let fallback=people.find(a=>has(a.at("email",default:"")))
    for a in people{
      let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
      let details=units+("department","location","address","email","phone","orcid").map(k=>a.at(k,default:"")).filter(has)
      if a in corresponding or (corresponding.len()==0 and a==fallback){details.push("Corresponding author")}
      block(width:100%,[#strong(a.name)#if details.len()>0{[: #details.join("; ")]}])
    }
    section("Contact details","contact-details")
  }
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:10pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let statement(label,k,required:false)=if required or present(k){heading(numbering:none,label);s(k);parbreak()}
  let title-declarations()=if named{
    heading(numbering:none)[Statements and Declarations]
    statement("Funding","funding",required:true)
    heading(numbering:none)[Competing interests]
    if present("conflicts"){s("conflicts")}else if meta.at("no_conflict",default:false){[The authors declare that they have no conflict of interest.]}
    parbreak()
    statement("Author contributions","author-contributions")
    statement("Ethics approval","ethics")
    statement("Consent to participate","consent")
    statement("Data availability","data-availability",required:meta.at("article_type",default:"research")=="research")
    statement("Materials availability","materials-availability")
    statement("Code availability","code-availability")
  }
  let declarations()={
    heading(numbering:none)[Statements and Declarations]
    let ethics=if named{"ethics"}else{"ethics-blind"}
    let conflict=if named{"conflicts"}else{"conflicts-blind"}
    heading(numbering:none)[Ethical standards]
    if present(ethics){s(ethics)}else if meta.at("no_clinical_data",default:false){[The manuscript does not contain clinical studies or patient data.]}
    parbreak()
    statement("Consent to participate",if named{"consent"}else{"consent-blind"})
    heading(numbering:none)[Conflict of interest]
    if present(conflict){s(conflict)}else if meta.at("no_conflict",default:false){[The authors declare that they have no conflict of interest.]}
    parbreak()
    if not named{
      statement("Funding","funding-blind")
      statement("Data availability","data-availability-blind",required:meta.at("article_type",default:"research")=="research")
      statement("Author contributions","author-contributions-blind")
      statement("Materials availability","materials-availability-blind")
      statement("Code availability","code-availability-blind")
    }
  }
  let abstract()={
    let parts=(("Purpose","abstract-purpose"),("Material and Methods","abstract-methods"),("Results","abstract-results"),("Conclusion","abstract-conclusions"))
    let structured=meta.at("article_type",default:"research")=="research"
    if present("abstract") or parts.any(((_,k))=>present(k)) or has(meta.at("trial_registration",default:"")){
      heading(numbering:none)[Abstract]
      s("abstract")
      if structured and parts.any(((_,k))=>present(k)){
        for (label,k) in parts{block(width:100%,[#strong(label) #s(k)])}
      }else{for (label,k) in parts{if present(k){s(k);parbreak()}}}
      if has(meta.at("trial_registration",default:"")){block([Trial registration: #meta.trial_registration])}
    }
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(" · ")])}
    if meta.at("article_type",default:"research")=="position" and (present("abstract") or present("body")){heading(numbering:none)[Summary Statement];s("summary-statement");parbreak()}else{section("Summary Statement","summary-statement")}
    section("Key Results","key-results")
  }
  if mode=="title"{title();identity();if named{section("Title note","source-note");section("Acknowledgements","acknowledgements");section("Author note","author-note");title-declarations()};return}
  if mode=="supplement"{title();block(venue);identity();heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");section("Supplementary material captions","supplementary-caption");references();return}
  let separate=named and (people.len()>0 or ("source-note","acknowledgements","funding","author-note","contact-details","conflicts","author-contributions","ethics","consent","data-availability").any(present))
  if separate{
    title();identity();section("Title note","source-note");section("Acknowledgements","acknowledgements");section("Author note","author-note");title-declarations();pagebreak(weak:true)
  }
  title()
  if not separate{
    identity()
    section("Title note",if named{"source-note"}else{"source-note-blind"})
    if named{section("Acknowledgements","acknowledgements");section("Author note","author-note");if present("body") or present("abstract"){title-declarations()}}
  }
  abstract()
  oni-run-in-headings({
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    for (i,x) in items.enumerate(){
      if stop!=none and i==stop{section("AI use declaration",if named{"ai-declaration"}else{"ai-declaration-blind"})}
      x
    }
    if stop==none{section("AI use declaration",if named{"ai-declaration"}else{"ai-declaration-blind"})}
  },levels:(4,5))
  s("figures");s("tables")
  if present("appendix"){{set heading(supplement:[Appendix],numbering:"A.1");counter(heading).update(0);show heading.where(level:1):h=>block(width:100%,above:lead+8pt,below:lead,sticky:true,strong([Appendix #counter(heading).display(h.numbering). #h.body]));oni-run-in-headings(s("appendix"),levels:(4,5))}}
  section("Additional notes","notes")
  if present("body") or present("abstract") or ("funding","conflicts","data-availability","materials-availability","code-availability","author-contributions","ethics","consent").any(k=>present(if named{k}else{k+"-blind"})){declarations()}
  references()
  section("Additional figure legends","figure-legends")
  section("Table legends","table-legends")
  section("Supplementary material captions","supplementary-caption")
  if present("supplement"){if mode=="complete"{section("Supplementary material","supplement")}else{block([Supplementary material is supplied separately.])}}
}
