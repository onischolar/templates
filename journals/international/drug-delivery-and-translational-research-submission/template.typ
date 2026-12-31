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
  let venue="Drug Delivery and Translational Research"
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:10pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:3.8pt,spacing:6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(width:100%,above:13pt,below:13pt,sticky:true)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular")
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:3.8pt,spacing:6pt)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  set table(inset:4pt,align:left+top)
  show table.cell:set par(leading:3.8pt,spacing:6pt)
  show figure.caption:set par(leading:3.8pt,spacing:6pt)
  show figure.caption:set text(size:10pt)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,it))
  let body-table(body)=context{
    let start=here()
    counter("phil-table-note").update(0)
    {
      show footnote:f=>{
        counter("phil-table-note").step()
        context{let mark=numbering("a",counter("phil-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<phil-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<phil-table-note>).after(start).before(here()))
      for m in ns{block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<phil-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  show: oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);if p.translated!=none{block(p.translated)}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{body-table(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let section(title,k)=if present(k){heading(numbering:none,title);s(k);parbreak()}
  let title()=if has(meta.title){let kind=meta.at("article_format",default:"original");block(text(size:10pt,if kind=="review"{"Review Paper"}else if kind=="short"{"Short Communication"}else if kind=="technical"{"Technical Note"}else if kind=="methods"{"Methods"}else{"Research Article"}));block(width:100%,below:9pt,text(size:14pt,weight:"bold",meta.title))}
  let graphical()=if present("graphical-abstract"){
    heading(numbering:none)[Graphical abstract]
    {set figure(numbering:none);show image:set image(width:100%,height:5cm,fit:"contain");s("graphical-abstract")}
    parbreak()
  }
  let identity()=if named{
    for a in people{
      let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
      let details=units+("department","location","address","email","phone","orcid").map(k=>a.at(k,default:"")).filter(has)
      if a.at("corresponding",default:false){details.push("Corresponding author")}
      block(width:100%,[#strong(a.name)#if details.len()>0{[: #details.join("; ")]}])
    }
    section("Contact details","contact-details")
  }
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:10pt,leading:3.8pt,entry-spacing:6pt)}else{s("bib_manual")}
  }
  let declarations()={
    let pairs=(("Funding","funding"),("Competing Interests","conflicts"),("Author Contributions","author-contributions"),("Ethics approval","ethics"),("Consent to participate","consent"),("Consent to publish","consent-publication"),("Data availability","data-availability"),("AI use declaration","ai-declaration"))
    if true{
      heading(numbering:none)[Statements and Declarations]
      for (label,k) in pairs{
        if not (mode!="title" and k=="ai-declaration"){
          let key=if named{k}else{k+"-blind"}
          if k in ("funding","conflicts","data-availability","author-contributions"){heading(numbering:none,label);s(key);parbreak()}
          else{section(label,key)}
        }
      }
    }
  }
  if mode=="review-proposal"{title();if named{identity();section("Review proposal","review-proposal")}else{heading(numbering:none)[Review proposal]};return}
  if mode=="cover-letter"{title();if named{identity();section("Cover letter","cover-letter")}else{heading(numbering:none)[Cover letter]};return}
  if mode=="graphical-abstract"{title();graphical();return}
  if mode=="title"{title();identity();if named{section("Title note","source-note");section("Acknowledgements","acknowledgements");section("Author note","author-note")};section("Abstract","abstract");if present("trial-registration"){s("trial-registration");parbreak()};if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(" · ")])};graphical();declarations();return}
  if mode=="supplement"{title();block(venue);identity();heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");references();return}
  title()
  identity()
  section("Title note",if named{"source-note"}else{"source-note-blind"})
  if named{section("Acknowledgements","acknowledgements");section("Author note","author-note")}

  section("Abstract","abstract")
  if present("trial-registration"){s("trial-registration");parbreak()}
  if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(" · ")])}
  graphical()
  {
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    for (i,x) in items.enumerate(){
      if stop!=none and i==stop{section("AI use declaration",if named{"ai-declaration"}else{"ai-declaration-blind"})}
      x
    }
    if stop==none{section("AI use declaration",if named{"ai-declaration"}else{"ai-declaration-blind"})}
  }
  s("figures");s("tables")
  if present("appendix"){{set heading(supplement:[Appendix],numbering:"A.1");counter(heading).update(0);s("appendix")}}
  section("Additional notes","notes")
  references()
  declarations()
  section("Additional figure legends","figure-legends")
  section("Table legends","table-legends")
  if named{for (label,key) in (("Cover letter","cover-letter"),("Review proposal","review-proposal")){if present(key){if mode=="complete"{section(label,key)}else{block([#label is supplied separately.])}}}}
  if present("supplement"){if mode=="complete"{section("Supplementary material","supplement")}else{block([Supplementary material is supplied separately.])}}
}
