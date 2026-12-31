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
  let venue="Liverpool Law Review"
  let revised=meta.at("submission_stage",default:"initial")=="revision"
  let ai-use=meta.at("ai_use",default:"unspecified")
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:10pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:3.8pt,spacing:6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(width:100%,above:11pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular")
  set footnote(numbering:"1")
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:3pt,spacing:4pt)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  set table(inset:4pt,align:left+top)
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
  set footnote.entry(separator:none,clearance:0pt,gap:0pt) if mode=="figures"
  show footnote.entry:e=>context{if mode!="figures" and not query(<phil-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  show: oni-figures.with(layout:p=>{
    if p.kind==image and mode in ("main","complete"){
      context{
        let n=str(counter(figure.where(kind:image)).get().first())
        pdf.artifact([#metadata((n:n,title:p.title,translated:p.translated,note:p.note))<llr-legend>])
        if revised and mode=="main"{block(width:100%,align(center,[Fig. #n supplied separately.]))}else{p.body}
      }
      p.footnotes
      return
    }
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
  let legends()=context{
    let rows=query(<llr-legend>).map(q=>q.value)
    if rows.len()>0 or present("figure-legends"){
      heading(numbering:none)[Figure legends]
      for r in rows{
        block(width:100%,above:6pt,sticky:true,[#strong[Fig. #r.n] #r.title])
        if has(r.translated){block(r.translated)}
        if has(r.note){block(r.note)}
      }
      if present("figure-legends"){s("figure-legends")}
    }
  }
  let image-preview()={
    {
      show figure:f=>context if f.kind==image{
        let p=oni-parts(f)
        if p!=none{pdf.artifact([#metadata((body:p.body,alt:f.at("alt",default:none)))<llr-image>])}
      }
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,table):none
      show footnote:none
      pdf.artifact([#s("body") #s("figures") #s("appendix")])
    }
    context for (i,r) in query(<llr-image>).map(q=>q.value).enumerate(){
      if i>0{pagebreak(weak:true)}
      set figure(alt:r.alt,numbering:none)
      oni-figure(r.body,kind:image,caption:none)
    }
  }
  let ai-disclosure()={
    heading(numbering:none)[AI Use Disclosure]
    let key=if named{"ai-declaration"}else{"ai-declaration-blind"}
    if present(key){s(key)}else if ai-use=="none"{[No AI tools were used in the research or preparation of this manuscript.]}
    parbreak()
  }
  let declarations()={
    let pairs=(("Competing interests","conflicts"),("Author contributions","author-contributions"),("Ethics approval","ethics"),("Consent","consent"),("Data availability","data-availability"))
    if true{
      heading(numbering:none)[Statements and Declarations]
      for (label,k) in pairs{
        {
          let key=if named{k}else{k+"-blind"}
          if k=="conflicts" and named or k=="data-availability"{heading(numbering:none,label);s(key);parbreak()}
          else{section(label,key)}
        }
      }
    }
  }
  if mode=="figures"{title();image-preview();return}
  if mode=="title"{title();identity();if named{section("Title note","source-note");section("Acknowledgements","acknowledgements");section("Funding","funding");section("Author note","author-note")};section("Abstract","abstract");if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(" · ")])};declarations();return}
  if mode=="supplement"{title();block(venue);identity();heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");references();return}
  title()
  identity()
  section("Title note",if named{"source-note"}else{"source-note-blind"})
  if named{section("Acknowledgements","acknowledgements");section("Funding","funding");section("Author note","author-note")}
  section("Abstract","abstract")
  if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(" · ")])}
  s("body")
  ai-disclosure()
  s("figures");s("tables")
  if present("appendix"){{set heading(supplement:[Appendix],numbering:"A.1");counter(heading).update(0);s("appendix")}}
  if not named and mode=="complete"{section("Funding","funding-blind")}
  if named or mode=="complete"{declarations()}
  section("Additional notes","notes")
  references()
  legends()
  section("Table legends","table-legends")
  if present("supplement"){if mode=="complete"{section("Supplementary material","supplement")}else{block([Supplementary material is supplied separately.])}}
}
