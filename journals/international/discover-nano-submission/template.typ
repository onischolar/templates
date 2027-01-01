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
  let target=meta.at("target_journal",default:"nano")
  let journal=if target=="sustainability"{"Discover Sustainability"}else if target=="applied"{"Discover Applied Sciences"}else{"Discover Nano"}
  let lead=5pt
  let dn=typ=="data-note"
  let sz=12pt
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:if dn{"us-letter"}else{"a4"},margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-sans,size:sz,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(size:sz,weight:"bold")
  show heading:set block(width:100%,above:lead+8pt,below:lead,sticky:true)
  show heading.where(level:1):set text(size:if dn{18pt}else{sz})
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set footnote(numbering:"1")
  show footnote.entry:set text(size:sz,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:lead,spacing:lead)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  set table(inset:4pt,align:left+top)
  show figure.caption:set text(size:sz)
  show figure.caption:set par(leading:lead,spacing:lead)
  show table.cell:set par(leading:lead,spacing:lead)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,it))
  let body-table(body)=context{
    let start=here()
    counter("discover-table-note").update(0)
    {
      show footnote:f=>{
        counter("discover-table-note").step()
        context{let mark=numbering("a",counter("discover-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<discover-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<discover-table-note>).after(start).before(here()))
      for m in ns{block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<discover-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  show: oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);if p.translated!=none{block(p.translated)}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{body-table(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let section(title,k)=if present(k){heading(numbering:none,title);s(k);parbreak()}
  let title()=if has(meta.title){if mode in ("main","complete","title"){let labels=(research:"Research",brief:"Brief Report",case:"Case Study",methodology:"Methodology",perspective:"Perspective",review:"Review",data-note:"Data Note");block(width:100%,below:4pt,text(style:"italic",labels.at(typ,default:"Research")))};block(width:100%,below:9pt,text(size:if dn{26pt}else{sz},weight:"bold",meta.title))}
  let identity()=if named{
    let corresponding=people.filter(a=>a.at("corresponding",default:false))
    let fallback=people.find(a=>has(a.at("email",default:"")))
    for a in people{
      let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
      let corr=a in corresponding or (corresponding.len()==0 and a==fallback)
      let details=units+(("department","location","address","phone","orcid")+if not dn or corr{("email",)}else{()}).map(k=>a.at(k,default:"")).filter(has)
      if a in corresponding or (corresponding.len()==0 and a==fallback){details.push("Corresponding author")}
      block(width:100%,[#strong(a.name)#if details.len()>0{[: #details.join("; ")]}])
    }
    section("Contact details","contact-details")
  }
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:sz,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let key(k)=if named{k}else{k+"-blind"}
  let declarations()={
    heading(numbering:none)[Declarations]
    for (label,k) in (("Funding","funding"),("Author contributions","author-contributions"),("Competing interests","conflicts"),("Ethics approval","ethics"),("Human and animal research compliance","human-animal-compliance"),("Consent to participate","consent"),("Consent for publication","consent-publication"),("Materials availability","materials-availability"),("Data availability","data-availability"),("Code availability","code-availability")){
      if k in ("conflicts","funding","author-contributions") or k=="data-availability"{heading(numbering:none,label);s(key(k));parbreak()}else{section(label,key(k))}
    }
  }
  let abstract()={
    let parts=("abstract","abstract-objective","abstract-methods","abstract-results","abstract-conclusions","abstract-data-description")
    if dn{
      heading(numbering:none)[Abstract]
      block([*Objectives:* #s("abstract-objective") #s("abstract")]);parbreak()
      block([*Data description:* #s("abstract-data-description") #s("abstract-methods") #s("abstract-results") #s("abstract-conclusions")]);parbreak()
    }else if parts.any(present){heading(numbering:none)[Abstract];parts.filter(present).map(s).join([ ]);parbreak()}
    if present("trial-registration"){block([*Trial registration:* #s("trial-registration")])}
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(" · ")])}
  }
  let title-page()={
    title();identity();let k=key("source-note")
    if present(k){footnote(numbering:n=>"")[#s(k)]}
    if named{section("Acknowledgments","acknowledgements");section("Author note","author-note")}
  }
  let cover-fields=("cover-letter","reviewer-suggestions","reviewer-exclusions","reuse-material")
  let cover()=if named{heading(numbering:none)[Cover letter];s("cover-letter");section("Suggested reviewers","reviewer-suggestions");section("Excluded reviewers","reviewer-exclusions");section("Re-use of material","reuse-material")}
  if mode=="cover"{title-page();cover();return}
  if mode=="title"{title-page();abstract();return}
  let supplement()={heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);s("supplement");section("Supplementary material captions","supplementary-caption")}
  if mode=="supplement"{title();block(journal);identity();supplement();references();return}
  let data-text(body)={
    if mode=="main"{
      show figure.where(kind:table):set figure(alt:"Table belongs in the data repository.")
      show figure.where(kind:image):set figure(alt:"Figure belongs in the data repository.")
      show figure:f=>context{
        if f.kind==image or f.kind==table{
          let num=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
          block(width:100%,above:5pt,below:5pt,[#f.supplement #num from the source manuscript belongs in the data repository, not the Data Note.])
        }else{f}
      }
      show table:t=>block([Additional table belongs in the data repository, not the Data Note.])
      body
    }else{set figure(numbering:"S1");body}
  }
  if dn{
    title-page();abstract();counter(footnote).update(0)
    heading(numbering:none)[Objective];data-text(s("data-objective"));parbreak()
    heading(numbering:none)[Data description];data-text({s("data-description");s("body")});parbreak()
    // Table 1 is the author-provided, prescribed data-file index.
    block(width:100%,sticky:true,strong[Table 1. Overview of data files/data sets.])
    if present("data-index"){s("data-index")}else{
      table(columns:(1fr,2fr,1.55fr,2.2fr),table.header([Label],[Name of data file/data set],[File types (file extension)],[Data repository and identifier (DOI or accession number)]),[],[],[],[])
    }
    if present("figures") or present("tables"){data-text({s("figures");s("tables")})}
    heading(numbering:none)[Limitations];data-text(s("data-limitations"));parbreak()
    heading(numbering:none)[Abbreviations];s("abbreviations");parbreak()
    if present("appendix"){if mode=="main"{block([Appendix material belongs in the data repository, not the Data Note.])}else{{set heading(supplement:[Appendix],numbering:"A.1");counter(heading).update(0);show heading.where(level:1):h=>block(width:100%,above:lead+8pt,below:lead,sticky:true,strong([Appendix #counter(heading).display(h.numbering). #h.body]));data-text(s("appendix"))}}}
    section("Additional notes","notes");section("AI use declaration",key("ai-declaration"))
    declarations();references()
    if mode=="complete"{section("Additional figure legends","figure-legends");section("Table legends","table-legends");if present("supplement") or present("supplementary-caption"){supplement()};if named{cover()}}
    else{if ("supplement","supplementary-caption","figure-legends","table-legends").any(present){block([Additional data and captions accompany the deposited data in the repository.])}}
    return
  }
  title-page();abstract();section("Abbreviations","abbreviations")
  for (label,k) in (("Objective","data-objective"),("Data description","data-description")){section(label,k)}
  counter(footnote).update(0)
  oni-run-in-headings({
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    let tail()={
      for (label,k) in (("AI use declaration","ai-declaration"),){
        let field=if k in ("sequence-accession","protein-accession"){k}else{key(k)}
        if present(field){heading(level:2,numbering:none,label);s(field);parbreak()}
      }
    }
    for (i,x) in items.enumerate(){if stop!=none and i==stop{tail()};x}
    if stop==none{tail()}
  },levels:(4,5))
  section("Data-file overview","data-index");s("figures");s("tables");section("Limitations","data-limitations")
  if present("appendix"){{
    set heading(supplement:[Appendix],numbering:"A.1");counter(heading).update(0)
    show heading.where(level:1):h=>block(width:100%,above:lead+8pt,below:lead,sticky:true,strong([Appendix #counter(heading).display(h.numbering). #h.body]))
    s("appendix")
  }}
  section("Additional notes","notes")
  declarations()
  references()
  section("Additional figure legends","figure-legends");section("Table legends","table-legends");if mode!="complete"{section("Supplementary material captions","supplementary-caption")}
  if named and cover-fields.any(present){if mode=="complete"{cover()}else{block([The cover letter accompanies the submission separately.])}}
  if ("supplement","supplementary-caption").any(present){if mode=="complete"{supplement()}else{if present("supplement"){block([Supplementary material is supplied separately.])}}}
}
