#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let mode=meta.at("document_part",default:"main")
  let typ=meta.at("article_type",default:"research")
  let lead=15.6pt
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:none,number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:false)
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"regular")
  show heading:set block(width:100%,above:lead+6pt,below:lead,sticky:true)
  show heading.where(level:1):set text(weight:"bold")
  show heading.where(level:2):set text(weight:"bold",style:"italic")
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"bold",style:"italic")
  show heading.where(level:5):set text(style:"italic")
  set table(inset:4pt,align:left+top)
  show table.cell:set text(size:12pt)
  show table.cell:set par(leading:lead,spacing:lead)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(numbering:"I")
  set figure(gap:5pt)
  set figure.caption(separator:[ ])
  set footnote(numbering:"1")
  show footnote.entry:set text(size:12pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:lead,spacing:lead)
  let body-table(body)=context{
    let start=here()
    counter("pharm-table-note").update(0)
    {
      show footnote:f=>{
        counter("pharm-table-note").step()
        context{let mark=numbering("a",counter("pharm-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<pharm-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<pharm-table-note>).after(start).before(here()))
      for m in ns{block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<pharm-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  show: oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,if p.kind==table{align(center,[#strong(p.number) #p.title])}else{[#strong(p.number) #p.title]});if p.translated!=none{block(p.translated)}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{body-table(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let section(label,k)=if present(k){heading(numbering:none,label);s(k);parbreak()}
  let key(k)=if named{k}else{k+"-blind"}
  let title()=if has(meta.title){block(width:100%,below:lead,align(center,strong(meta.title)))}
  let cover-details()=if has(meta.at("resubmission_note",default:"")){heading(numbering:none)[Prior rejection and resubmission];block(meta.resubmission_note)}
  let title-page()={
    title()
    if named{
      let corr=people.filter(a=>a.at("corresponding",default:false))
      let fallback=people.find(a=>has(a.at("email",default:"")))
      for a in people{
        let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
        let details=units+("department","location","address").map(k=>a.at(k,default:"")).filter(has)
        block([#strong(a.name)#if details.len()>0{footnote(numbering:"1")[#details.join("; ")]}#if a in corr or (corr.len()==0 and a==fallback){[ — Corresponding author]}])
        for (label,k) in (("E-mail","email"),("ORCID","orcid")){if has(a.at(k,default:"")){block([#label: #a.at(k)])}}
      }
      for (label,k) in (("Mailing address","correspondence_address"),("Telephone","correspondence_phone"),("Fax","correspondence_fax"),("Running head","short_title")){if has(meta.at(k,default:"")){block([#strong(label): #meta.at(k)])}}
      section("Contact details","contact-details");section("Author note","author-note");section("Title note","source-note")
    }
  }
  let abstract()={
    let fields=("abstract-objective","abstract-methods","abstract-results","abstract-conclusions")
    if present("abstract") or fields.any(present){
      heading(numbering:none)[Abstract];s("abstract");parbreak()
      if typ=="research"{for (label,k) in (("Purpose","abstract-objective"),("Methods","abstract-methods"),("Results","abstract-results"),("Conclusions","abstract-conclusions")){block([#strong(label): #s(k)])}}
      else{for k in fields{if present(k){s(k);parbreak()}}}
    }
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(", ")])}
    section("Abbreviations","abbreviations");section("Notation","symbols")
  }
  let declarations()={
    if named{section("Acknowledgments","acknowledgements");section("Author contributions","author-contributions")}
    heading(numbering:none)[Compliance with Ethical Standards]
    if named and present("funding"){heading(level:2,numbering:none)[Funding];s("funding");parbreak()}
    heading(level:2,numbering:none)[Conflict of interest]
    if named and present("conflicts"){s("conflicts")}else if meta.at("no_conflict",default:false){[None declared.]};parbreak()
    if named{section("Data availability","data-availability")}
  }
  let manuscript-body()={
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    let methods-tail()={
      for (label,k) in (("Ethical approval","ethics"),("Informed consent","consent"),("AI use declaration","ai-declaration")){
        let safe=key(k);if present(safe){heading(level:2,numbering:none,label);s(safe);parbreak()}
      }
    }
    for (i,x) in items.enumerate(){if stop!=none and i==stop{methods-tail()};x}
    if stop==none{methods-tail()}
    section("Consent for publication",key("consent-publication"))
    s("figures");s("tables")
    if present("appendix"){{
      set heading(supplement:[Appendix],numbering:"A.1")
      counter(heading).update(0)
      show heading.where(level:1):h=>block(width:100%,above:lead+6pt,below:lead,sticky:true,[*Appendix #counter(heading).display(h.numbering) #h.body*])
      s("appendix")
    }}
  }
  let position-note(kind,n)=block(width:100%,align(center,[#kind #if n!=none{n} #[is placed after the figure legends.]]))
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture(doc,only:false)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let alts=if f.kind==image{graphic-alt(v.body).filter(has)}else{()}
      let alt=if alts.len()>0{alts.join("; ")}else if has(f.at("alt",default:none)){f.alt}else if has(v.title){number-text(v.title)}else{none}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes,alt:alt))<jps-art>])
      if not only{position-note(if f.kind==table{"Table"}else{"Figure"},n)}
    }

    if only{
      show heading:set heading(bookmarked:false,outlined:false)
      show figure.where(kind:table):none
      show table:none
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jps-source-note>])}
      pdf.artifact(doc)
    }else{doc}
  }
  show footnote.entry:e=>context{if not query(<jps-source-note>).any(m=>m.value==e.note.location()){e}}
  let replay(kind,caption-only:false,artwork:false)=context for (i,p) in query(<jps-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and not caption-only{pagebreak(weak:true)}
    if not artwork and p.n!=none{block(width:100%,sticky:true,strong([#p.supplement #p.n]))}
    if not artwork and p.title!=none{block(width:100%,sticky:true,p.title)}
    if not artwork and p.translated!=none{block(p.translated)}
    if artwork{{set figure(alt:p.alt,supplement:p.supplement,numbering:_=>p.n);oni-figure(p.body,kind:image,caption:none)}}
    if p.note!=none{block(p.note)};p.footnotes
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    pagebreak(weak:true);heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  if mode=="title"{set page(numbering:"1");title-page();return}
  if mode=="figure-proof"{capture(manuscript-body(),only:true);replay(image,artwork:true);return}
  if mode=="captions"{capture(manuscript-body(),only:true);heading(numbering:none)[Legend to Figures];replay(image,caption-only:true);section("Additional figure legends","figure-legends");return}
  if mode=="cover"{if named{title-page();heading(numbering:none)[Cover letter];s("cover-letter");cover-details()};return}
  if mode=="supplement"{title();heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");section("Supplementary material captions","supplementary-caption");return}
  if named and (people.len()>0 or ("contact-details","author-note","source-note","funding","conflicts","acknowledgements","author-contributions","data-availability").any(present) or ("short_title","correspondence_address","correspondence_phone","correspondence_fax").any(k=>has(meta.at(k,default:""))) or meta.at("no_conflict",default:false)){title-page();counter(page).update(0);pagebreak(weak:true)}
  set page(numbering:"1")
  title()
  if not named{section("Title note","source-note-blind")}
  abstract()
  counter(footnote).update(0)
  capture(manuscript-body())
  section("Additional notes","notes")
  if present("body") or present("abstract"){declarations()}
  refs()
  context if query(<jps-art>).any(m=>m.value.kind==image) or present("figure-legends"){pagebreak(weak:true);heading(numbering:none)[Legend to Figures];replay(image,caption-only:true);section("Additional figure legends","figure-legends")}
  section("Table legends","table-legends")
  context if query(<jps-art>).any(m=>m.value.kind==image){pagebreak(weak:true);replay(image,artwork:true)}
  section("Supplementary material captions","supplementary-caption")
  if named and (present("cover-letter") or has(meta.at("resubmission_note",default:""))){if mode=="complete"{section("Cover letter","cover-letter");cover-details()}else{block([The cover letter accompanies the submission separately.])}}
  if present("supplement"){if mode=="complete"{pagebreak(weak:true);section("Supplementary material","supplement")}else{block([Supplemental Digital Content is supplied separately.])}}
}
