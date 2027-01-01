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
  let lead=3.8pt
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:10pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(width:100%,above:lead+8pt,below:lead,sticky:true)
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
    counter("jiim-table-note").update(0)
    {
      show footnote:f=>{
        counter("jiim-table-note").step()
        context{let mark=numbering("a",counter("jiim-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<jiim-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<jiim-table-note>).after(start).before(here()))
      for m in ns{block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<jiim-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<jiim-source-note>).any(m=>m.value==e.note.location()){e}}
  show: oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);if p.translated!=none{block(p.translated)}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{body-table(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let section(label,k)=if present(k){heading(numbering:none,label);s(k);parbreak()}
  let key(k)=if named{k}else{k+"-blind"}
  let title()={
    let labels=(research:"Original research",experience:"Experience report",technical:"Technical note / tutorial",review:"Review")
    if has(meta.title){block(labels.at(meta.at("article_type",default:"research"),default:"Original research"));block(width:100%,below:9pt,text(weight:"bold",meta.title))}
  }
  let identity()=if named{
    let corr=people.filter(a=>a.at("corresponding",default:false))
    let fallback=people.find(a=>has(a.at("email",default:"")))
    for a in people{
      let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
      let details=units+("department","location","address","email","phone","orcid").map(k=>a.at(k,default:"")).filter(has)
      if a in corr or (corr.len()==0 and a==fallback){details.push("Corresponding author")}
      block([#strong(a.name)#if details.len()>0{[: #details.join("; ")]}])
    }
    section("Contact details","contact-details")
  }
  let title-info()={
    title();identity()
    if named{
      if present("source-note"){footnote(numbering:n=>"")[#s("source-note")]}
      section("Acknowledgments","acknowledgements");section("Author note","author-note")
      heading(numbering:none)[Statements and Declarations]
      for (label,k) in (("Funding","funding"),("Competing Interests","conflicts"),("Author Contributions","author-contributions")){heading(level:2,numbering:none,label);s(k);parbreak()}
      for (label,k) in (("Ethics approval","ethics"),("Consent to participate","consent"),("Consent to publish","consent-publication"),("Data availability","data-availability")){if present(k){heading(level:2,numbering:none,label);s(k);parbreak()}}
    }else{if present("source-note-blind"){footnote(numbering:n=>"")[#s("source-note-blind")]}}
  }
  let abstract()={
    let parts=("abstract-objective","abstract-methods","abstract-results","abstract-conclusions")
    if present("abstract") or parts.any(present){heading(numbering:none)[Abstract];s("abstract");for k in parts{if present(k){s(k);parbreak()}}}
    if has(meta.at("trial_registration",default:"")){block([Trial registration: #meta.trial_registration])}
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(", ")])}
  }
  let manuscript-body()={
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    let tail()=if present(key("ai-declaration")){heading(level:2,numbering:none)[AI use declaration];s(key("ai-declaration"));parbreak()}
    oni-run-in-headings({for (i,x) in items.enumerate(){if stop!=none and i==stop{tail()};x};if stop==none{tail()}},levels:(4,5))
    s("figures");s("tables")
    if present("appendix"){{
      set heading(supplement:[Appendix],numbering:"A.1")
      counter(heading).update(0)
      show heading.where(level:1):h=>block(width:100%,above:lead+8pt,below:lead,sticky:true,strong([Appendix #counter(heading).display(h.numbering). #h.body]))
      oni-run-in-headings(s("appendix"),levels:(4,5))
    }}
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let figure-source(doc,only:false)={
    show figure:f=>context{
      if f.kind==image{
      let p=oni-parts(f)
      let body=if p==none{f.body}else{p.body}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let caption=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
      let alts=graphic-alt(body).filter(has)
      let alt=if alts.len()>0{alts.join("; ")}else if has(f.at("alt",default:none)){f.alt}else if has(caption){number-text(caption)}else{none}
      pdf.artifact([#metadata((body:body,n:n,supplement:f.supplement,alt:alt))<jiim-image>])
      if not only{
        block(width:100%,[#strong(f.supplement) #if n!=none{strong(n)} #caption])
        if p!=none{if p.translated!=none{block(p.translated)};if p.note!=none{block(p.note)};p.footnotes}
        block([The figure is supplied separately.])
      }
      }else if not only{f}
    }
    if only{
      show footnote.entry:none
      show pagebreak:none
      show table:none
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jiim-source-note>])}
      pdf.artifact(doc)
    }else{doc}
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:10pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  if mode=="title"{title-info();return}
  if mode=="figures"{figure-source(manuscript-body(),only:true);context for (i,p) in query(<jiim-image>).map(m=>m.value).enumerate(){if i>0{pagebreak(weak:true)};{set figure(alt:p.alt,supplement:p.supplement,numbering:_=>p.n);oni-figure(p.body,kind:image,caption:none)}};return}
  if mode=="supplement"{title();block([Journal of Imaging Informatics in Medicine]);identity();heading(numbering:none)[Supplementary Information];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");section("Supplementary captions","supplementary-caption");refs();return}
  if named and (people.len()>0 or ("acknowledgements","funding","conflicts","author-contributions","ethics","consent","consent-publication","data-availability","contact-details","source-note","author-note").any(present)){title-info();pagebreak(weak:true)}
  title();abstract()
  if not named and present("source-note-blind"){footnote(numbering:n=>"")[#s("source-note-blind")]}
  counter(footnote).update(0)
  if mode=="complete"{manuscript-body()}else{figure-source(manuscript-body())}
  section("Additional notes","notes")
  let tcia=meta.at(if named{"tcia_data"}else{"tcia_data_blind"},default:"")
  if has(tcia){block([TCIA data: #tcia])}
  if not named{
    for (label,k) in (("Ethics approval","ethics-blind"),("Consent to participate","consent-blind"),("Consent to publish","consent-publication-blind"),("Data availability","data-availability-blind")){section(label,k)}
  }
  refs()
  section("Additional figure legends","figure-legends");section("Table legends","table-legends")
  section("Supplementary material captions","supplementary-caption")
  if present("supplement"){if mode=="complete"{section("Supplementary Information","supplement")}else{block([Supplementary information is supplied separately.])}}
}
