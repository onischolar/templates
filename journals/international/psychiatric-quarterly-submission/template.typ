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
  let target=meta.at("target_journal",default:"pq")
  let pq=target=="pq"
  let mo=target=="mo"
  let cem=target=="cem"
  let inf=target=="infection"
  let typ=meta.at("article_type",default:"research")
  let venue=if mo{"Medical Oncology"}else if cem{"Clinical and Experimental Medicine"}else if inf{"Infection"}else{"Psychiatric Quarterly"}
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
  let title()=if has(meta.title){block(width:100%,below:9pt,text(size:14pt,weight:"bold",meta.title))}
  let identity()=if named{
    let corresponding=people.filter(a=>a.at("corresponding",default:false))
    let fallback=people.find(a=>has(a.at("email",default:"")))
    for a in people{
      let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
      let fields=if mo and typ=="mo-letter" and mode!="complete"{("location","address","email","phone","orcid")}else{("department","location","address","email","phone","orcid")}
      let details=units+fields.map(k=>a.at(k,default:"")).filter(has)
      if a in corresponding or (corresponding.len()==0 and a==fallback){details.push("Corresponding author")}
      block(width:100%,[#strong(a.name)#if details.len()>0{[: #details.join("; ")]}])
    }
    section("Contact details","contact-details")
  }
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:10pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let declarations()={
    let pairs=(("Funding","funding"),("Competing interests","conflicts"),("Author contributions","author-contributions"),("Ethics approval","ethics"),("Consent","consent"),("Data availability","data-availability"),("Materials availability","materials-availability"),("Code availability","code-availability"))
    let original=if pq{meta.at("original_research",default:true)}else if mo{typ in ("research","mo-research","mo-short")}else if inf{typ in ("research","inf-research","inf-brief")}else{typ in ("research","cem-research")}
    let required(k)=k=="conflicts" or (k=="funding" and not pq) or (k=="data-availability" and original) or (inf and k=="ethics" and meta.at("inf_no_clinical_data",default:false))
    let key(k)=if named{k}else{k+"-blind"}
    if pairs.any(p=>required(p.at(1)) or present(key(p.at(1)))){
      heading(numbering:none)[Statements and Declarations]
      for (label,k) in pairs{
        if required(k) or present(key(k)){heading(level:2,numbering:none,label);if present(key(k)){s(key(k))}else if k=="conflicts" and meta.at("no_conflict",default:false){if inf{[The authors declare that they have no conflict of interest.]}else{[None declared.]}}else if inf and k=="ethics" and meta.at("inf_no_clinical_data",default:false){[The manuscript does not contain clinical studies or patient data.]};parbreak()}
      }
    }
  }
  let abstract()={
    if pq{
      section("Abstract","abstract")
      for k in ("abstract-objective","abstract-methods","abstract-results","abstract-conclusions"){if present(k){s(k);parbreak()}}
      if has(meta.at("trial_registration",default:"")){block([Trial registration: #meta.trial_registration])}
      if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(" · ")])}
      return
    }
    let fields=("abstract-objective","abstract-methods","abstract-results","abstract-conclusions")
    if present("abstract") or fields.any(present) or has(meta.at("trial_registration",default:"")){
      if ((mo and typ=="mo-letter") or (inf and typ=="inf-letter")) and mode!="complete"{block([The abstract is not included in Letters to the Editor.])}else{
        heading(numbering:none)[Abstract];s("abstract");parbreak()
        if (cem and typ in ("research","cem-research")) or (inf and typ in ("research","inf-research","inf-review","inf-mini-review","inf-brief","inf-case")){
          for (label,k) in (("Purpose","abstract-objective"),("Methods","abstract-methods"),("Results","abstract-results"),("Conclusion","abstract-conclusions")){block([#strong(label): #s(k)])}
        }else{for k in fields{if present(k){s(k);parbreak()}}}
        if has(meta.at("trial_registration",default:"")){block([Trial registration: #meta.trial_registration])}
      }
    }
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(" · ")])}
  }
  let cover()=if named{
    heading(numbering:none)[Cover letter];s("cover-letter")
    if (mo and typ in ("mo-review","mo-letter")) or present("publication-history"){heading(level:2,numbering:none,if mo and typ=="mo-letter"{"Relevant original research publications in the past three years"}else{"Relevant research publications"});s("publication-history")}
  }
  if mode=="cover"{title();identity();cover();return}
  if mode=="title"{title();identity();if named{section("Title note","source-note");section("Acknowledgements","acknowledgements");section("Author note","author-note");if pq{declarations()}};return}
  if mode=="supplement"{title();block(venue);identity();heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");section("Supplementary material captions","supplementary-caption");references();return}
  let separate=named and (people.len()>0 or ("source-note","acknowledgements","funding","author-note","contact-details","conflicts","author-contributions","ethics","consent","data-availability").any(present))
  if separate{
    title();identity();section("Title note","source-note");section("Acknowledgements","acknowledgements");section("Author note","author-note");if pq{declarations()};pagebreak(weak:true)
  }
  title()
  if not separate{
    identity()
    section("Title note",if named{"source-note"}else{"source-note-blind"})
    if named{section("Acknowledgements","acknowledgements");section("Author note","author-note");if pq{declarations()}}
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
  if not pq and not inf{references()}
  if (not pq or not named) and (present("body") or present("abstract") or ("funding","conflicts","data-availability","materials-availability","code-availability","author-contributions","ethics","consent").any(k=>present(if named{k}else{k+"-blind"}))){declarations()}
  if pq or inf{references()}
  section("Additional figure legends","figure-legends")
  section("Table legends","table-legends")
  section("Supplementary material captions","supplementary-caption")
  if named and (present("cover-letter") or present("publication-history")){if mode=="complete"{cover()}else{block([The cover letter accompanies the submission separately.])}}
  if present("supplement"){if mode=="complete"{section("Supplementary material","supplement")}else{block([Supplementary material is supplied separately.])}}
}
