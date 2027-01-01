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
  let venue="Translational Stroke Research"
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
    counter("tsr-table-note").update(0)
    {
      show footnote:f=>{
        counter("tsr-table-note").step()
        context{let mark=numbering("a",counter("tsr-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<tsr-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<tsr-table-note>).after(start).before(here()))
      for m in ns{block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<tsr-table-note>).any(m=>m.value.loc==e.note.location()){e}}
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
    let kinds=(research:"Research article",review:"Review",brief:"Brief communication",protocol:"Methods and Protocols",correspondence:"Correspondence",comment:"Comment",perspective:"Perspective")
    block(width:100%,below:5pt,text(size:10pt,kinds.at(meta.at("article_type",default:"research"),default:"Original Article")))
    block(width:100%,below:9pt,text(size:10pt,weight:"bold",meta.title))
  }
  let identity()=if named{
    let corresponding=people.filter(a=>a.at("corresponding",default:false))
    let fallback=people.find(a=>has(a.at("email",default:"")))
    for a in people{
      let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
      let details=units+("department","location","address","email","phone","orcid").map(k=>a.at(k,default:"")).filter(has)
      if has(a.at("present_address",default:"")){details.push("Present address: "+a.present_address)}
      if a in corresponding or (corresponding.len()==0 and a==fallback){details.push("Corresponding author")}
      block(width:100%,[#strong(a.name)#if details.len()>0{[: #details.join("; ")]}])
    }
    for (k,l) in (("correspondence_address",[Postal address]),("correspondence_phone",[Telephone]),("correspondence_fax",[Fax])){if has(meta.at(k,default:"")){block([#l: #meta.at(k)])}}
    section("Contact details","contact-details")
  }
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:10pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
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
    let parts=(([Purpose],(s("abstract-background"),s("abstract-objectives")).filter(has).join([ ])),([Methods],(s("abstract-study-design"),s("abstract-methods")).filter(has).join([ ])),([Results],s("abstract-results")),([Conclusion],(s("abstract-discussion"),s("abstract-conclusions"),s("abstract-case-presentation")).filter(has).join([ ])))
    if present("abstract") or parts.any(x=>has(x.last())){
      heading(numbering:none,if meta.at("article_type",default:"research")=="protocol"{[Summary / Abstract]}else{[Abstract]})
      (s("abstract"),..parts.map(x=>x.last())).filter(has).join([ ])
    }
    if present(safe("trial-registration")){block([Trial registration: #s(safe("trial-registration"))])}
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(" · ")])}
  }
  if mode=="title"{title();identity();if named{section("Title note","source-note");section("Acknowledgements","acknowledgements");section("Author note","author-note")};return}
  if mode=="cover"{title();identity();if named{s("cover-letter")};return}
  if mode=="supplement"{title();block(venue);identity();heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");section("Supplementary material captions","supplementary-caption");section("Supplemental legends","supplement-legends");references();return}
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
  section("Abbreviations","abbreviations")
  oni-run-in-headings({
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)<=2 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods],[Methodology]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)<=items.at(mi).at("depth",default:1))}
    let fixed=(("protocol-introduction",[Introduction]),("protocol-materials",[Materials]),("protocol-methods",[Methods]))
    let idx(x)=if x.func()==heading and x.depth<=2{fixed.position(y=>lower(number-text(y.last()))==lower(number-text(x.body)) or (y.first()=="protocol-methods" and lower(number-text(x.body)) in ("method","methods","materials and methods","methodology")))}else{none}
    let explicit=items.map(idx).filter(x=>x!=none)
    let done=()
    let emit(k,head:false,level:1)=if present(fixed.at(k).first()){if head{heading(level:level,numbering:none,fixed.at(k).last())};s(fixed.at(k).first());parbreak()}
    for (i,x) in items.enumerate(){
      if stop!=none and i==stop and present(safe("ai-declaration")){heading(level:calc.min(3,items.at(mi).depth+1),numbering:none)[AI use declaration];s(safe("ai-declaration"));parbreak()}
      let k=idx(x)
      if k!=none{
        for j in range(k){if j not in done and j not in explicit{emit(j,head:true,level:x.depth);done.push(j)}}
        x
        if k not in done{emit(k);done.push(k)}
      }else{x}
    }
    for k in range(fixed.len()){if k not in done{emit(k,head:true)}}
    if stop==none and present(safe("ai-declaration")){if mi==none{if present("protocol-methods"){heading(level:2,numbering:none)[AI use declaration];s(safe("ai-declaration"));parbreak()}else{section("AI use declaration",safe("ai-declaration"))}}else{heading(level:calc.min(3,items.at(mi).depth+1),numbering:none)[AI use declaration];s(safe("ai-declaration"));parbreak()}}
  },levels:(4,5))
  s("figures");s("tables")
  if present("appendix"){{set heading(supplement:[Appendix],numbering:"A.1");counter(heading).update(0);show heading.where(level:1):h=>block(width:100%,above:lead+8pt,below:lead,sticky:true,strong([Appendix #counter(heading).display(h.numbering). #h.body]));oni-run-in-headings(s("appendix"),levels:(4,5))}}
  section("Additional notes","notes")
  section("Animal care",safe("animal-care"));section("Reporting guidelines","reporting-guidelines");section("Reporting checklist","reporting-checklist")
  if named{section("Preprint","preprint");section("Prior presentation","prior-presentation")}
  section("Notes","protocol-notes")
  if present("body") or present("abstract") or ("funding","conflicts","data-availability","materials-availability","code-availability","author-contributions","ethics","consent").any(k=>present(if named{k}else{k+"-blind"})){declarations()}
  references()
  section("Additional figure legends","figure-legends")
  section("Table legends","table-legends")
  section("Supplementary material captions","supplementary-caption");section("Supplemental legends","supplement-legends")
  if named and present("cover-letter"){if mode=="complete"{section("Cover letter","cover-letter")}else{block([Cover letter is supplied separately.])}}
  if present("supplement"){if mode=="complete"{section("Supplementary material","supplement")}else{block([Supplementary material is supplied separately.])}}
}
