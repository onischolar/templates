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
  let venue="Pediatric Nephrology"
  let lead=15.6pt
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Arial",)+latin-sans,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead+8pt,below:lead,sticky:true)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set footnote(numbering:"1")
  show footnote.entry:set text(size:12pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:lead,spacing:lead)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  set table(inset:4pt,align:left+top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(leading:lead,spacing:lead)
  show table.cell:set par(leading:lead,spacing:lead)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,it))
  let body-table(body)=context{
    let start=here()
    counter("pn-table-note").update(0)
    {
      show footnote:f=>{
        counter("pn-table-note").step()
        context{let mark=numbering("a",counter("pn-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<pn-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<pn-table-note>).after(start).before(here()))
      for m in ns{block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<pn-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let letter-main=meta.at("article_type",default:"research")=="letter" and mode!="complete"
  show figure.where(kind:image):set figure(alt:"Figure omitted from Letter to the Editors; retained in the complete manuscript.") if letter-main
  show figure.where(kind:table):set figure(alt:"Table omitted from Letter to the Editors; retained in the complete manuscript.") if letter-main
  show: oni-figures.with(layout:p=>{
    if letter-main{block([Figures and tables are not accepted for Letters to the Editors; this display is retained in the complete manuscript.]);return}
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);if p.translated!=none{block(p.translated)}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{body-table(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let section(title,k)=if present(k){heading(numbering:none,title);s(k);parbreak()}
  let title()=if has(meta.title){
    let kinds=(research:"Original article",clinical-insight:"Clinical insight",review:"Review",educational-review:"Educational review",systematic-review:"Systematic review / meta-analysis",management:"Management dilemma",editorial:"Invited editorial commentary",letter:"Letter to the Editors",research-letter:"Research letter")
    block(width:100%,below:5pt,text(size:12pt,kinds.at(meta.at("article_type",default:"research"),default:"Original Article")))
    block(width:100%,below:9pt,text(size:12pt,weight:"bold",meta.title))
  }
  let identity()=if named{
    let corresponding=people.filter(a=>a.at("corresponding",default:false))
    let fallback=people.find(a=>has(a.at("email",default:"")))
    for a in people{
      let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
      let details=(if meta.at("multicenter",default:false){()}else{units})+("department","location","address","email","phone","orcid").map(k=>a.at(k,default:"")).filter(has)
      if has(a.at("present_address",default:"")){details.push("Present address: "+a.present_address)}
      if a in corresponding or (corresponding.len()==0 and a==fallback){details.push("Corresponding author")}
      block(width:100%,[#strong(a.name)#if meta.at("multicenter",default:false) and units.len()>0{footnote(units.join("; "))}#if details.len()>0{[: #details.join("; ")]}])
    }
    for (k,l) in (("correspondence_address",[Postal address]),("correspondence_phone",[Telephone]),("correspondence_fax",[Fax])){if has(meta.at(k,default:"")){block([#l: #meta.at(k)])}}
    section("Contact details","contact-details")
  }
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let safe(k)=if named{k}else{k+"-blind"}
  let declarations()={
    heading(numbering:none)[Statements and Declarations]
    let pairs=(("Funding","funding"),("Competing interests","conflicts"),("Ethics approval","ethics"),("Consent to participate","consent"),("Consent for publication","consent-publication"),("Data availability","data-availability"),("Materials availability","materials-availability"),("Code availability","code-availability"),("Author contributions","author-contributions"))
    for (l,k) in pairs{
      if k in ("funding","conflicts","ethics") or present(safe(k)){
        heading(level:2,numbering:none,l)
        if present(safe(k)){s(safe(k))}else if named and k=="ethics" and meta.at("no_clinical_data",default:false){[The manuscript does not contain clinical studies or patient data.]}else if named and k=="conflicts" and meta.at("no_conflict",default:false){[The authors declare that they have no conflict of interest.]}
        parbreak()
      }
    }
  }
  let abstract()={
    let kind=meta.at("article_type",default:"research")
    let basic=(([Background],(s("abstract-background"),s("abstract-objectives")).filter(has).join([ ])),([Methods],(s("abstract-study-design"),s("abstract-methods"),s("abstract-data-sources"),s("abstract-eligibility"),s("abstract-participants-interventions"),s("abstract-appraisal-synthesis")).filter(has).join([ ])),([Results],s("abstract-results")),([Conclusions],(s("abstract-conclusions"),s("abstract-discussion"),s("abstract-case-presentation"),s("abstract-limitations")).filter(has).join([ ])))
    let prisma=(([Background],s("abstract-background")),([Objectives],s("abstract-objectives")),([Data sources],s("abstract-data-sources")),([Study eligibility criteria],s("abstract-eligibility")),([Participants and interventions],s("abstract-participants-interventions")),([Study appraisal and synthesis methods],(s("abstract-study-design"),s("abstract-methods"),s("abstract-appraisal-synthesis")).filter(has).join([ ])),([Results],s("abstract-results")),([Limitations],s("abstract-limitations")),([Conclusions and implications of key findings],(s("abstract-conclusions"),s("abstract-discussion"),s("abstract-case-presentation")).filter(has).join([ ])),([Systematic review registration number],s(safe("systematic-review-registration"))))
    let labels=if kind=="systematic-review"{prisma}else{basic}
    if present("abstract") or labels.any(x=>has(x.last())){
      if kind in ("editorial","letter","research-letter") and mode!="complete"{block([This article type does not require an abstract; the supplied abstract remains in the complete manuscript.])}
      else{
        heading(numbering:none)[Abstract]
        if kind in ("research","systematic-review"){
          if present("abstract"){s("abstract");parbreak()}
          for (l,v) in labels{if has(v) or kind=="research"{[*#l:* #v];parbreak()}}
        }else{(s("abstract"),..labels.map(x=>x.last())).filter(has).join([ ])}
      }
    }
    if kind!="systematic-review" and present(safe("systematic-review-registration")){block([Systematic review registration: #s(safe("systematic-review-registration"))])}
    if present(safe("trial-registration")){block([Trial registration: #s(safe("trial-registration"))])}
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(" · ")])}
    if kind=="clinical-insight" or present("summary-what-is-new"){block(width:100%,stroke:.5pt,inset:8pt,above:8pt,below:8pt,{strong[Summary – What is new];parbreak();s("summary-what-is-new")})}
  }
  if mode=="visual"{set page(numbering:none);show figure.where(kind:image):f=>f.body;s("graphical-abstract");return}

  if mode=="title"{title();identity();if named{section("Title note","source-note");section("Acknowledgements","acknowledgements");section("Author note","author-note")};return}
  if mode=="cover"{title();identity();if named{s("cover-letter");section("Relevant publications from the last three years","relevant-prior-publications")};return}
  if mode=="supplement"{title();block(venue);identity();heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");section("Reporting checklist","equator-checklist");section("Supplementary material captions","supplementary-caption");section("Supplemental legends","supplement-legends");references();return}
  let separate=named and (people.len()>0 or ("source-note","acknowledgements","funding","author-note","contact-details","conflicts","author-contributions","ethics","consent","data-availability").any(present))
  if separate{
    title();identity();section("Title note","source-note");section("Acknowledgements","acknowledgements");section("Author note","author-note");pagebreak(weak:true)
  }
  title()
  if not separate{
    identity()
    section("Title note",if named{"source-note"}else{"source-note-blind"})
    if named{section("Acknowledgements","acknowledgements");section("Author note","author-note")}
  }
  abstract()
  if letter-main{context if query(table).len()>0{block([Letters to the Editors cannot include tables. Remove the uncaptioned table before submitting this letter.])}}
  section("Abbreviations","abbreviations")
  oni-run-in-headings({
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)<=2 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods],[Methodology]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)<=items.at(mi).at("depth",default:1))}
    for (i,x) in items.enumerate(){
      if stop!=none and i==stop and present(safe("ai-declaration")){heading(level:calc.min(3,items.at(mi).depth+1),numbering:none)[AI use declaration];s(safe("ai-declaration"));parbreak()}
      x
    }
    if stop==none and present(safe("ai-declaration")){if mi==none{section("AI use declaration",safe("ai-declaration"))}else{heading(level:calc.min(3,items.at(mi).depth+1),numbering:none)[AI use declaration];s(safe("ai-declaration"));parbreak()}}
  },levels:(4,5))
  s("figures");s("tables")
  section("Key summary points","key-summary-points");section("Multiple choice questions","multiple-choice-questions");section("Answers","multiple-choice-answers");section("Key management points and grade of evidence","management-key-points")
  if present("appendix"){{set heading(supplement:[Appendix],numbering:"A.1");counter(heading).update(0);show heading.where(level:1):h=>block(width:100%,above:lead+8pt,below:lead,sticky:true,strong([Appendix #counter(heading).display(h.numbering). #h.body]));oni-run-in-headings(s("appendix"),levels:(4,5))}}
  section("Additional notes","notes")
  section("Animal care",safe("animal-care"));section("Reporting guidelines","reporting-guidelines");section("Reporting checklist","reporting-checklist")
  if named{section("Preprint","preprint");section("Prior presentation","prior-presentation")}
  if present("body") or present("abstract") or ("funding","conflicts","data-availability","materials-availability","code-availability","author-contributions","ethics","consent").any(k=>present(if named{k}else{k+"-blind"})){declarations()}
  references()
  section("Additional figure legends","figure-legends")
  section("Table legends","table-legends")
  section("Supplementary material captions","supplementary-caption");section("Supplemental legends","supplement-legends")
  if named and (present("cover-letter") or present("relevant-prior-publications")){if mode=="complete"{section("Cover letter","cover-letter");section("Relevant publications from the last three years","relevant-prior-publications")}else{block([Cover letter and relevant previous publications are supplied separately.])}}
  if present("graphical-abstract"){if mode=="complete"{section("Graphical abstract","graphical-abstract")}else{block([The graphical abstract is supplied separately in the journal PowerPoint format.])}}
  if present("supplement") or present("equator-checklist"){if mode=="complete"{section("Supplementary material","supplement");section("Reporting checklist","equator-checklist")}else if meta.at("article_type",default:"research")=="research-letter"{block([Supplementary material cannot be submitted with Research Letters; it remains in the complete manuscript.])}else{block([Supplementary material and reporting checklist are supplied separately.])}}
}
