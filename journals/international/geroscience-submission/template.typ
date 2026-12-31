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
  let revised=meta.at("submission_stage",default:"initial")=="revision"
  let venue="GeroScience"
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,footer:context{if here().page()>1 or mode in ("figures","visual-abstract","supplement"){align(right,counter(page).display("1"))}})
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
  show footnote.entry:e=>context{if not query(<phil-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<gero-source-note>).any(m=>m.value==e.note.location()){e}}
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
      heading(numbering:none)[Declarations]
      for (label,k) in pairs{
        if not (mode!="title" and k=="ai-declaration"){
          let key=if named{k}else{k+"-blind"}
          if k in ("funding","conflicts","data-availability"){heading(numbering:none,label);s(key);parbreak()}
          else{section(label,key)}
        }
      }
    }
  }

  let visual()=if present("graphical-abstract"){
    heading(numbering:none)[Visual abstract]
    {set figure(numbering:none);s("graphical-abstract")}
    parbreak()
  }
  let appendix-content()=if present("appendix"){{
    set heading(supplement:[Appendix],numbering:"A.1")
    counter(heading).update(0)
    s("appendix")
  }}
  let body-content()={
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    for (i,x) in items.enumerate(){
      if stop!=none and i==stop{section("AI use declaration",if named{"ai-declaration"}else{"ai-declaration-blind"})}
      x
    }
    if stop==none{section("AI use declaration",if named{"ai-declaration"}else{"ai-declaration-blind"})}
    s("figures");s("tables")
    appendix-content()
  }
  let capture(content,source-only:false)={
    let one(f)=context{
      if f.kind==table and not revised{if not source-only{f};return}
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},caption:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes}))<gero-art>])
      if not source-only{
        block(width:100%,above:6pt,below:6pt,align(center,[#(if f.kind==table{[Table]}else{[Figure]})#if n!=none{[ #n]} #if f.kind==image and mode!="complete"{[is supplied separately.]}else{[appears in the end matter.]}]))
      }
    }
    show figure.where(kind:image).or(figure.where(kind:table)):f=>if source-only{pdf.artifact(one(f))}else{one(f)}
    if revised or source-only{
      show table:t=>pdf.artifact([
        #if revised and not source-only{[#metadata((kind:table,n:none,body:t,caption:none,translated:none,note:none,footnotes:none))<gero-art>]}
        #if revised and not source-only{block(width:100%,above:6pt,below:6pt,align(center,[Table appears in the end matter.]))}
      ])
      if source-only{
        show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none
        set heading(bookmarked:false,outlined:false)
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<gero-source-note>])}
        show image:none
        content
      }else{content}
    }else{content}
  }
  let cap(kind,n,caption)=if caption!=none{block(width:100%,[#strong(if kind==image{[Fig.]}else{[Table]})#if n!=none{[ #strong(n)]} #caption])}
  let replay(kind,graphics:false)=context{
    let items=query(<gero-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      if graphics and kind==image{
        if i>0{pagebreak(weak:true)}
        align(center,x.body)
        if x.n!=none{block(width:100%,strong([Figure #x.n]))}
        if mode=="figures"{if x.footnotes!=none{x.footnotes}}
      }else if kind==table{
        cap(table,x.n,x.caption)
        align(left,body-table(x.body))
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
        if x.footnotes!=none{x.footnotes}
      }else{
        cap(image,x.n,x.caption)
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
        if x.footnotes!=none{x.footnotes}
      }
    }
  }
  if mode=="title"{title();identity();if named{section("Title note","source-note");section("Acknowledgements","acknowledgements");section("Author note","author-note")};declarations();return}
  if mode=="visual-abstract"{title();visual();return}
  if mode=="supplement"{title();block(venue);identity();heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");references();return}
  if mode=="figures"{title();capture({s("body");s("figures");s("tables");appendix-content()},source-only:true);replay(image,graphics:true);return}
  title()
  identity()
  if named{section("Title note","source-note");section("Author note","author-note")}
  pagebreak(weak:true)
  section("Abstract","abstract")
  if present("trial-registration"){s("trial-registration");parbreak()}
  if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(" · ")])}
  visual()
  capture(body-content())
  if named{section("Acknowledgements","acknowledgements")}
  declarations()
  section("Additional notes","notes")
  references()
  context if query(<gero-art>).any(m=>m.value.kind==image) or present("figure-legends"){heading(numbering:none)[Figure legends];replay(image);s("figure-legends")}
  if revised{context if query(<gero-art>).any(m=>m.value.kind==table){heading(numbering:none)[Tables];replay(table)}}
  section("Table legends","table-legends")
  if mode=="complete"{
    context if query(<gero-art>).any(m=>m.value.kind==image){pagebreak(weak:true);heading(numbering:none)[Figures];replay(image,graphics:true)}
    section("Supplementary material","supplement")
  }else if present("supplement"){block([Supplementary material is supplied separately.])}
}
