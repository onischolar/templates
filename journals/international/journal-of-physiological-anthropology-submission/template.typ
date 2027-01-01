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
  let venue="Journal of Physiological Anthropology"
  let lead=15.6pt
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:18pt,justify:false)
  set par.line(numbering:"1",numbering-scope:"document",number-margin:left,number-clearance:8pt) if mode in ("main","complete") and meta.at("line_numbers",default:true)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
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
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:image):set figure(alt:"Figure supplied separately; the caption is included in the manuscript.") if mode in ("main","complete")
  show figure.where(kind:table):set figure(alt:"Table")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  set table(inset:4pt,align:left+top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(leading:lead,spacing:lead)
  show table.cell:set par(leading:lead,spacing:lead)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,it))
  let body-table(body)=context{
    let start=here()
    counter("jpa-table-note").update(0)
    {
      show footnote:f=>{
        counter("jpa-table-note").step()
        context{let mark=numbering("a",counter("jpa-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<jpa-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<jpa-table-note>).after(start).before(here()))
      for m in ns{block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  let nc=counter("jpa-endnote")
  show footnote.entry:e=>context{if not query(<jpa-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<jpa-endnote>).any(m=>m.value.origin==e.note.location()) and not query(<jpa-source-note>).any(m=>m.value==e.note.location()){e}}
  let endnotes()=context{
    let notes=query(<jpa-endnote>).map(m=>m.value)
    if notes.len()>0 or present("notes"){
      heading(numbering:none)[Notes]
      for n in notes{block(width:100%,[#metadata(none)#label("jpa-endnote-"+str(n.index))#super(str(n.index)) #n.body])}
      s("notes")
    }
  }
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
    let kinds=(research:"Original article",review:"Review",methodology:"Methodology article",short:"Short report",comment:"Commentary")
    block(width:100%,below:5pt,text(size:12pt,kinds.at(meta.at("article_type",default:"research"),default:"Original Article")))
    block(width:100%,below:9pt,text(size:12pt,weight:"bold",meta.title))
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
    if present("bibliography"){render-bib(slots.bibliography,size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let safe(k)=if named{k}else{k+"-blind"}
  let declarations()={
    heading(numbering:none)[Declarations]
    let pairs=(("Ethics approval and consent to participate",("ethics","consent","animal-care")),("Consent for publication",("consent-publication",)),("Availability of data and materials",("data-availability","materials-availability","code-availability")),("Competing interests",("conflicts",)),("Funding",("funding",)),("Authors' contributions",("author-contributions",)),("Acknowledgements",("acknowledgements",)))
    for (l,keys) in pairs{
      if named or l!="Acknowledgements"{
        heading(level:2,numbering:none,l)
        let vals=keys.map(k=>if k=="acknowledgements"{if named{s(k)}}else{s(safe(k))}).filter(has)
        if vals.len()>0{for v in vals{v;parbreak()}}
        else if named and l=="Ethics approval and consent to participate" and meta.at("no_clinical_data",default:false){[Not applicable]}
        else if named and l=="Competing interests" and meta.at("no_conflict",default:false){[The authors declare that they have no competing interests.]}
        else if named{[Not applicable]}
        parbreak()
      }
    }
    if named{section("Authors' information","author-biographies")}
  }
  let abstract()={
    let kind=meta.at("article_type",default:"research")
    let bg=(s("abstract-background"),s("abstract-objectives")).filter(has).join([ ])
    let methods=(s("abstract-study-design"),s("abstract-methods")).filter(has).join([ ])
    let results=s("abstract-results")
    let end=(s("abstract-conclusions"),s("abstract-discussion")).filter(has).join([ ])
    let labels=if kind=="methodology"{(([Background],bg),([Results],(methods,results).filter(has).join([ ])),([Conclusions],end))}else{(([Background],bg),([Methods],methods),([Results],results),([Conclusions],end))}
    if present("abstract") or labels.any(x=>has(x.last())){
      heading(numbering:none)[Abstract]
      if kind in ("research","methodology"){
        if present("abstract"){s("abstract");parbreak()}
        for (l,v) in labels{if has(v){[*#l:* #v];parbreak()}}
      }else{(s("abstract"),..labels.map(x=>x.last())).filter(has).join([ ])}
      if present(safe("trial-registration")){block([*Trial registration:* #s(safe("trial-registration"))])}
    }else if present(safe("trial-registration")){block([Trial registration: #s(safe("trial-registration"))])}
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(", ")])}
  }
  let capture(content,only:false)={
    let one(f)=context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<jpa-art>])
      if not only{block(width:100%,[#f.supplement #if n!=none{n} is supplied separately.])}
    }
    show figure.where(kind:image):f=>if only{pdf.artifact(one(f))}else{one(f)}
    show figure.where(kind:table):f=>if only{pdf.artifact([])}else{f}
    if only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak,table):none
      set heading(bookmarked:false,outlined:false)
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jpa-source-note>])}
      show image:none
      content
    }else{content}
  }
  let art(display:false)=context{
    set par.line(numbering:none)
    let xs=query(<jpa-art>).map(m=>m.value).filter(x=>x.kind==image)
    if xs.len()>0 and not display{heading(numbering:none)[Figure legends]}
    for (i,x) in xs.enumerate(){
      if display{
        if i>0{pagebreak(weak:true)}
        if x.n!=none{block([Figure #x.n])}
        align(center,x.body)
      }else{
        if x.n!=none or has(x.title){block(width:100%,[#strong[Figure #x.n] #x.title])}
        if has(x.translated){block(x.translated)}
        if has(x.note){block(x.note)}
        if has(x.footnotes){x.footnotes}
      }
    }
    if not display{section("Additional figure legends","figure-legends")}
  }
  if mode=="title"{title();identity();if named{section("Title note","source-note");section("Author note","author-note")};return}
  if mode=="cover"{title();identity();if named{s("cover-letter")};return}
  if mode=="supplement"{title();block(venue);identity();heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");section("Supplementary material captions","supplementary-caption");section("Supplemental legends","supplement-legends");references();return}
  if mode=="figures"{title();capture({s("body");s("appendix");s("figures")},only:true);art(display:true);return}
  title();identity()
  section("Title note",safe("source-note"))
  if named{section("Author note","author-note")}
  abstract()
  if mode=="main" and present("body"){context if query(table).any(t=>oni-exceeds-page(t)){block([Tables longer than one page should be placed at the end of the submission manuscript. Long tables are retained here for review.])}}
  let body-content()=oni-run-in-headings({
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)<=2 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods],[Methodology]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)<=items.at(mi).at("depth",default:1))}
    let ai()=if present(safe("ai-declaration")){if mi==none{section("AI use declaration",safe("ai-declaration"))}else{heading(level:calc.min(3,items.at(mi).depth+1),numbering:none)[AI use declaration];s(safe("ai-declaration"));parbreak()}}
    for (i,x) in items.enumerate(){if stop!=none and i==stop{ai()};x}
    if stop==none{ai()}
  },levels:(4,5))
  capture({
    show footnote:f=>context{nc.step();context{let n=nc.get().first();[#metadata((index:n,body:f.body,origin:f.location()))<jpa-endnote>#link(label("jpa-endnote-"+str(n)),super(str(n)))]}}
    body-content()
  s("figures")
  if present("appendix"){{set heading(supplement:[Appendix],numbering:"A.1");counter(heading).update(0);show heading.where(level:1):h=>block(width:100%,above:lead+8pt,below:lead,sticky:true,strong([Appendix #counter(heading).display(h.numbering). #h.body]));oni-run-in-headings(s("appendix"),levels:(4,5))}}
  })
  section("List of abbreviations","abbreviations")
  endnotes()
  section("Reporting guidelines","reporting-guidelines");section("Reporting checklist","reporting-checklist")
  if named{section("Preprint","preprint");section("Prior presentation","prior-presentation")}
  if present("body") or present("abstract") or ("funding","conflicts","data-availability","materials-availability","code-availability","author-contributions","ethics","consent").any(k=>present(if named{k}else{k+"-blind"})){declarations()}
  references()
  art(display:false)
  s("tables")
  if mode=="complete"{art(display:true)}
  section("Table legends","table-legends")
  section("Supplementary material captions","supplementary-caption");section("Supplemental legends","supplement-legends")
  if named and present("cover-letter"){if mode=="complete"{section("Cover letter","cover-letter")}else{block([Cover letter is supplied separately.])}}
  if present("supplement"){if mode=="complete"{section("Supplementary material","supplement")}else{block([Supplementary material is supplied separately.])}}
}
