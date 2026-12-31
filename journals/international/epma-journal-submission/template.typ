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
  let venue="EPMA Journal"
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
  let title()=if has(meta.title){block(width:100%,below:9pt,text(size:14pt,weight:"bold",meta.title))}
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
          if k in ("funding","conflicts","data-availability"){heading(numbering:none,label);s(key);parbreak()}
          else{section(label,key)}
        }
      }
    }
  }
  let pppm-fields=("pppm-hypothesis","pppm-prediction","pppm-prevention","pppm-personalisation","pppm-advance")
  let pppm()={
    heading(numbering:none)[PPPM Innovation Highlights]
    block(above:8pt,below:3pt,strong("A. Working hypothesis in the framework of PPPM"))
    s("pppm-hypothesis");parbreak()
    block(above:8pt,below:3pt,strong("B. Innovation towards"))
    block(above:4pt,below:3pt,strong("B.1 Predictive approach"))
    s("pppm-prediction");parbreak()
    block(above:8pt,below:3pt,strong("B.2 Targeted prevention"))
    s("pppm-prevention");parbreak()
    block(above:8pt,below:3pt,strong("B.3 Personalisation of medical services"))
    s("pppm-personalisation");parbreak()
    block(above:8pt,below:3pt,strong("C. Innovation beyond the state of the art and contribution to the paradigm shift to PPPM"))
    s("pppm-advance");parbreak()
  }
  if mode=="pppm-highlights"{title();pppm();return}
  if mode=="title"{title();identity();if named{section("Title note","source-note");section("Acknowledgements","acknowledgements");section("Author note","author-note")};section("Abstract","abstract");if present("trial-registration"){s("trial-registration");parbreak()};if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(" · ")])};declarations();return}
  if mode=="supplement"{title();block(venue);identity();heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");references();return}
  let separate=named and (people.len()>0 or ("source-note","acknowledgements","author-note","funding","contact-details","conflicts","data-availability","ethics","consent","author-contributions").any(present))
  if separate{title();identity();section("Title note","source-note");section("Acknowledgements","acknowledgements");section("Author note","author-note");pagebreak(weak:true)}
  title()
  if not separate{identity();section("Title note",if named{"source-note"}else{"source-note-blind"});if named{section("Acknowledgements","acknowledgements");section("Author note","author-note")}}

  section("Abstract","abstract")
  if present("trial-registration"){s("trial-registration");parbreak()}
  if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(" · ")])}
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
  if pppm-fields.any(present){if mode=="complete"{pagebreak(weak:true);pppm()}else{block([PPPM Innovation Highlights are supplied separately.])}}
  if present("supplement"){if mode=="complete"{section("Supplementary material","supplement")}else{block([Supplementary material is supplied separately.])}}
}
