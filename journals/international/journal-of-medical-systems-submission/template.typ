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
  let typ=meta.at("article_type",default:"research")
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
  let title()=if has(meta.title){block(width:100%,below:9pt,text(size:10pt,weight:"bold",meta.title))}
  let identity()=if named{
    let corresponding=people.filter(a=>a.at("corresponding",default:false))
    let fallback=people.find(a=>has(a.at("email",default:"")))
    for a in people{
      let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
      let details=units+(if typ=="correspondence" and mode!="complete"{("location","email","orcid")}else{("department","location","address","email","phone","orcid")}).map(k=>a.at(k,default:"")).filter(has)
      if a in corresponding or (corresponding.len()==0 and a==fallback){details.push("Corresponding author")}
      block(width:100%,[#strong(a.name)#if details.len()>0{[: #details.join("; ")]}])
    }
    section("Contact details","contact-details")
  }
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:10pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let key(k)=if named{k}else{k+"-blind"}
  let declarations()={
    heading(numbering:none)[Statements and Declarations]
    for (label,k) in (("Competing interests","conflicts"),("Funding","funding"),("Ethics approval","ethics"),("Consent to participate","consent"),("Consent for publication","consent-publication"),("Data availability","data-availability"),("Materials availability","materials-availability"),("Code availability","code-availability"),("Author contributions","author-contributions")){
      if k=="conflicts" or (k=="data-availability" and typ=="research"){heading(numbering:none,label);s(key(k));parbreak()}else{section(label,key(k))}
    }
    if present(key("ai-declaration")){heading(numbering:none)[AI use disclosure];[See the AI use declaration.];parbreak()}
  }
  let abstract()={
    let parts=(("Background","abstract-objective"),("Methods","abstract-methods"),("Results","abstract-results"),("Conclusions","abstract-conclusions"))
    let filled=present("abstract") or parts.any(p=>present(p.last()))
    let nominal=typ in ("research","review","education")
    if nominal or mode=="complete" or mode=="title"{
      if filled{heading(numbering:none)[Abstract];s("abstract");parbreak();for (label,k) in parts{if present(k){block([#strong(label): #s(k)])}}}
      if has(meta.at("trial_registration",default:"")){block([Trial registration: #meta.trial_registration])}
    }else if filled or has(meta.at("trial_registration",default:"")){
      block([This article type does not include an abstract; it remains available in the complete manuscript.])
    }
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(" · ")])}
  }
  let title-page()={
    title();identity();let k=key("source-note")
    if present(k){footnote(numbering:n=>"")[#s(k)]}
    if named{section("Acknowledgments","acknowledgements");section("Author note","author-note")}
  }
  let cover()=if named{heading(numbering:none)[Cover letter];s("cover-letter")}
  if mode=="cover"{title-page();cover();return}
  if mode=="title"{title-page();section("Author contributions",key("author-contributions"));return}
  let supplement()={heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");section("Reporting checklist","reporting-checklist");s("supplement");section("Supplementary material captions","supplementary-caption")}
  if mode=="supplement"{title();block([Journal of Medical Systems]);identity();supplement();references();return}
  title-page();abstract()
  counter(footnote).update(0)
  oni-run-in-headings({
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    let tail()={
      let reporting=meta.at("reporting_guideline",default:"")
      if has(reporting){heading(level:2,numbering:none)[Reporting guideline];reporting; if present("reporting-checklist"){[. The completed checklist is supplied as supplementary material.]};parbreak()}
      for (label,k) in (("Search strategies","search-strategies"),("Data provenance and governance","data-provenance"),("Inclusion and exclusion criteria; label definitions","cohort-labels"),("Training, validation and test sets","dataset-splits"),("Baseline comparators","baseline-comparators"),("Calibration","calibration"),("Reproducibility plan","reproducibility-plan")){if present(k){heading(level:2,numbering:none,label);s(k);parbreak()}}
      let safe=key("ai-declaration");if present(safe){heading(level:2,numbering:none)[AI use declaration];s(safe);parbreak()}
    }
    for (i,x) in items.enumerate(){if stop!=none and i==stop{tail()};x}
    if stop==none{tail()}
  },levels:(4,5))
  s("figures");s("tables")
  if ("appendix","model-card","dataset-datasheet").any(present){{
    set heading(supplement:[Appendix],numbering:"A.1");counter(heading).update(0)
    show heading.where(level:1):h=>block(width:100%,above:lead+8pt,below:lead,sticky:true,strong([Appendix #counter(heading).display(h.numbering). #h.body]))
    s("appendix")
    for (label,k) in (("Model card","model-card"),("Dataset datasheet","dataset-datasheet")){if present(k){heading(level:1,label);s(k);parbreak()}}
  }}
  section("Additional notes","notes")
  if present("body") or present("abstract"){declarations()}
  references()
  section("Additional figure legends","figure-legends");section("Table legends","table-legends");if mode!="complete"{section("Supplementary material captions","supplementary-caption")}
  if named and present("cover-letter"){if mode=="complete"{cover()}else{block([The cover letter accompanies the submission separately.])}}
  if ("supplement","reporting-checklist","supplementary-caption").any(present){if mode=="complete"{supplement()}else{if present("reporting-checklist"){block([The completed reporting checklist is supplied separately as supplementary material.])};if present("supplement"){block([Supplementary material is supplied separately.])}}}
}
