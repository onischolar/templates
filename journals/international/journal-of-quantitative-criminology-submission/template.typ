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
  let jqc=meta.at("target_journal",default:"jqc")=="jqc"
  let venue=if jqc{"Journal of Quantitative Criminology"}else{"Trends in Organized Crime"}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:10pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:3.8pt,spacing:6pt,justify:false)
  set heading(numbering:if jqc{(..nums)=>if nums.pos().len()<=3{numbering("1.1.",..nums.pos())}else{""}}else{none})
  set math.equation(numbering:"(1)",supplement:[Eq.])
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(width:100%,above:11pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:1):h=>if jqc and h.numbering!=none{upper(h)}else{h}
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>emph([#h.body. ])
  set footnote(numbering:"1")
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:3pt,spacing:4pt)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  set table(inset:4pt,align:left+top)
  show figure.caption:set text(size:10pt)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,it))
  let body-table(body)=context{
    let start=here()
    counter("fudan-table-note").update(0)
    {
      show footnote:f=>{
        counter("fudan-table-note").step()
        context{let mark=numbering("a",counter("fudan-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<fudan-table-note>]}
      }
      body
    }
    context{for m in query(selector(<fudan-table-note>).after(start).before(here())){block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}}
  }
  show footnote.entry:e=>context{if not query(<fudan-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  show: oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);if p.translated!=none{block(p.translated)}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{body-table(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let section(title,k)=if present(k){heading(numbering:none,title);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:9pt,text(size:14pt,weight:"bold",meta.title))}
  let identity()=if named{
    for a in people{
      let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
      let affiliation=units+("department","location","address").map(k=>a.at(k,default:"")).filter(has)
      let details=("email","phone","orcid").map(k=>a.at(k,default:"")).filter(has)
      if a.at("corresponding",default:false){details.push("Corresponding author")}
      block(width:100%,[#strong(a.name)#if jqc and affiliation.len()>0{footnote(numbering:n=>"",affiliation.join("; "))}else if affiliation.len()>0{[: #affiliation.join("; ")]}#if details.len()>0{[; #details.join("; ")]}])
    }
    if jqc{for (label,k) in (("Suggested running head","running_title"),("Proof contact postal address","correspondence_address"),("Proof contact telephone","telephone")){let v=meta.at(k,default:"");if has(v){block([#label: #v])}}}
    section("Contact details","contact-details")
  }
  let abstract()={
    let fields=(("Objectives","abstract-objectives"),("Methods","abstract-methods"),("Results","abstract-results"),("Conclusions","abstract-conclusions"))
    if present("abstract") or fields.any(p=>present(p.at(1))){heading(numbering:none)[Abstract];s("abstract");for (label,k) in fields{if jqc{block(width:100%,[#strong(label): #s(k)])}else if present(k){s(k);parbreak()}}}
  }
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:10pt,leading:3.8pt,entry-spacing:6pt)}else{s("bib_manual")}
  }
  let declarations()={
    let pairs=(("Competing interests","conflicts"),("Author contributions","author-contributions"),("Ethics approval","ethics"),("Consent","consent"),("Data availability","data-availability"),("AI use declaration","ai-declaration"))
    {
      heading(numbering:none)[Statements and Declarations]
      for (label,k) in pairs{let key=if named{k}else{k+"-blind"};if k=="conflicts" or (k=="data-availability" and not jqc and meta.at("article_type",default:"research")=="research"){heading(numbering:none,label);s(key);parbreak()}else{section(label,key)}}
    }
  }
  if mode=="title"{title();identity();if named{section("Title note","source-note");section("Acknowledgements","acknowledgements");section("Funding","funding");section("Author note","author-note")};abstract();if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(" · ")])};declarations();return}
  if mode=="supplement"{title();block(venue);identity();heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");references();return}
  title()
  identity()
  section("Title note",if named{"source-note"}else{"source-note-blind"})
  if named{section("Acknowledgements","acknowledgements");section("Funding","funding");section("Author note","author-note");declarations()}
  if jqc and named and people.len()>0 and present("body"){pagebreak(weak:true);counter(footnote).update(0);title()}
  abstract()
  if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(" · ")])}
    oni-run-in-headings(s("body"),levels:(4,5));s("figures");s("tables")
  if present("appendix"){{set heading(supplement:[Appendix],numbering:"A.1");counter(heading).update(0);s("appendix")}}
  if not named{section("Funding","funding-blind")}
  if not named{declarations()}
  section("Additional notes","notes")
  references()
  section("Additional figure legends","figure-legends")
  section("Table legends","table-legends")
  if present("supplement"){if mode=="complete"{section("Supplementary material","supplement")}else{block([Supplementary material is supplied separately.])}}
}
