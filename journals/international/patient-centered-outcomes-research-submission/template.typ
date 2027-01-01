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
  let venue="The Patient – Patient-Centered Outcomes Research"
  let lead=13pt
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(x:1in,y:1in),numbering:"1",number-align:bottom+right)
  set par.line(numbering:"1")
  show table:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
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
    let kinds=(research:"Original Research Article",systematic:"Systematic Review",review:"Review Article",opinion:"Current Opinion",leading:"Leading Article",practical:"Practical Application",letter:"Letter to the Editor",editorial:"Editorial/Commentary")
    block(width:100%,below:5pt,text(size:10pt,kinds.at(meta.at("article_type",default:"research"),default:"Original Research Article")))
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
  let typ=meta.at("article_type",default:"research")
  let declarations()={
    let na=meta.at("not_applicable",default:"").split(", ").map(x=>x.split(",")).flatten()
    heading(numbering:none)[Declarations]
    for (label,k) in (("Funding","funding"),("Conflicts of Interest","conflicts"),("Availability of data and material","data-availability"),("Ethics approval","ethics"),("Consent to participate","consent"),("Consent for publication","consent-publication"),("Code availability","code-availability"),("Author contributions","author-contributions")){
      heading(level:2,numbering:none,label)
      let key=if named{k}else{k+"-blind"}
      if present(key){s(key)}else if label in na{[Not applicable]}
      if k=="data-availability"{let mk=if named{"materials-availability"}else{"materials-availability-blind"};if present(mk){parbreak();s(mk)}}
      parbreak()
    }
  }
  let title-info()={
    title();identity()
    if has(meta.at("running_title",default:"")){block([*Running heading:* #meta.running_title])}
    if named{
      if present("source-note"){footnote(numbering:n=>"")[#s("source-note")]}
      section("Acknowledgements","acknowledgements");section("Author note","author-note")
    }else{if present("source-note-blind"){footnote(numbering:n=>"")[#s("source-note-blind")]}}
  }
  let abstract()={
    let pairs=(("Background","abstract-background"),("Objective","abstract-objective"),("Methods","abstract-methods"),("Results","abstract-results"),("Conclusions","abstract-conclusions"))
    if present("abstract") or pairs.any(((_,k))=>present(k)){
      heading(numbering:none)[Abstract];s("abstract")
      for (label,k) in pairs{if present(k){if typ=="review"{s(k);parbreak()}else{block([#strong(label): #s(k)])}}}
      if has(meta.at("trial_registration",default:"")){block([Trial registration: #meta.trial_registration])}
    }
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(", ")])}
    section("Plain Language Summary","plain-language-summary")
    section("Key Points for Decision Makers","key-points")
  }
  if mode=="title"{title-info();return}
  if mode=="supplement"{title();block(venue);identity();heading(numbering:none)[Supplementary information];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");section("Supplementary material captions","supplementary-caption");references();return}
  title-info()
  if present("body") or present("abstract") or ("abstract-background","abstract-objective","abstract-methods","abstract-results","abstract-conclusions").any(present){pagebreak(weak:true);abstract()}
  counter(footnote).update(0)
  {
    set heading(numbering:"1.1")
    show heading.where(level:4):set heading(numbering:none)
    show heading.where(level:5):set heading(numbering:none)
    oni-run-in-headings(s("body"),levels:(4,5))
  }
  s("figures");s("tables")
  if present("appendix"){{
    set heading(supplement:[Appendix],numbering:"A.1")
    counter(heading).update(0)
    show heading.where(level:1):h=>block(width:100%,above:lead+8pt,below:lead,sticky:true,strong([Appendix #counter(heading).display(h.numbering). #h.body]))
    oni-run-in-headings(s("appendix"),levels:(4,5))
  }}
  section("AI use declaration",if named{"ai-declaration"}else{"ai-declaration-blind"})
  section("Additional notes","notes")
  if present("body") or present("abstract") or ("funding","conflicts","data-availability","ethics","consent","consent-publication","code-availability","author-contributions").any(k=>present(if named{k}else{k+"-blind"})){declarations()}
  references()
  section("Additional figure legends","figure-legends")
  section("Table legends","table-legends")
  section("Supplementary material captions","supplementary-caption")
  if present("supplement"){if mode=="complete"{section("Supplementary information","supplement")}else{block([Supplementary information is supplied separately.])}}
}
