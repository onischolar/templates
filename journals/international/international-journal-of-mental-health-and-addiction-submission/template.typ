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
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"regular")
  show heading:set block(width:100%,above:lead+6pt,below:lead,sticky:true)
  show heading.where(level:1):set text(weight:"bold")
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"bold",style:"italic")
  show heading.where(level:5):set text(style:"italic")
  set table(inset:4pt,align:left+top)
  show table.cell:set text(size:12pt)
  show table.cell:set par(leading:lead,spacing:lead)
  show figure.where(kind:table):set figure(numbering:"I")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:5pt)
  set figure.caption(separator:[ ])
  set footnote(numbering:"1")
  show footnote.entry:set text(size:12pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:lead,spacing:lead)
  let section(label,k)=if present(k){heading(numbering:none,label);s(k);parbreak()}
  let key(k)=if named{k}else{k+"-blind"}
  let title()=if has(meta.title){block(width:100%,below:lead,align(center,strong(meta.title)))}
  let declaration-fields=(("Funding","funding"),("Conflict of Interest","conflicts"),("Author contributions","author-contributions"),("Ethical approval","ethics"),("Informed consent","consent"),("Data availability","data-availability"))
  let has-declarations=declaration-fields.any(x=>present(key(x.at(1))))
  let declarations()=if has-declarations or present("body"){
    heading(numbering:none)[Declarations]
    for (label,k) in declaration-fields{
      if present(key(k)) or k=="conflicts" or (k=="data-availability" and typ=="research" and present("body")){
        heading(level:2,numbering:none,label);s(key(k));parbreak()
      }
    }
  }
  let title-page()={
    title()
    if named{
      let corr=people.filter(a=>a.at("corresponding",default:false))
      let fallback=people.find(a=>has(a.at("email",default:"")))
      for a in people{
        let affiliations=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
        let details=affiliations+("department","location","address").map(k=>a.at(k,default:"")).filter(has)
        block([#a.name#if details.len()>0{footnote[#details.join("; ")]}])
        if a in corr or (corr.len()==0 and a==fallback){block([Corresponding author: #a.name#if has(a.at("email",default:"")){[, #a.email] }])}
      }
      for (label,k) in (("Suggested running head","running_title"),("Correspondence address","correspondence_address"),("Telephone","correspondence_phone")){if has(meta.at(k,default:"")){block([#strong(label): #meta.at(k)])}}
      section("Contact details","contact-details");section("Author note","author-note");section("Title note","source-note")
    }
    declarations()
  }
  let abstract()={
    let parts=("abstract-background","abstract-objective","abstract-methods","abstract-results","abstract-conclusions")
    if present("abstract") or parts.any(present){heading(numbering:none)[Abstract];s("abstract");for k in parts{if present(k){s(k);parbreak()}}}
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(", ")])}
  }
  let manuscript-body()={
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    let methods-tail()={if present(key("ai-declaration")){heading(level:2,numbering:none)[AI use declaration];s(key("ai-declaration"));parbreak()}}
    for (i,x) in items.enumerate(){if stop!=none and i==stop{methods-tail()};x}
    if stop==none{methods-tail()}
    s("figures");s("tables")
    if present("appendix"){{
      set heading(supplement:[Appendix],numbering:"A.1")
      counter(heading).update(0)
      show heading.where(level:1):h=>block(width:100%,above:lead+6pt,below:lead,sticky:true,[*Appendix #counter(heading).display(h.numbering) #h.body*])
      s("appendix")
    }}
  }
  let position-note(kind,n)=block(width:100%,align(center,[#kind #if n!=none{n} #if kind=="Figure"{[is supplied separately; caption follows the tables.]}else{[appears on a separate page after the references.]}]))
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture(doc,only:false)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let alts=if f.kind==image{graphic-alt(v.body).filter(has)}else{()}
      let alt=if alts.len()>0{alts.join("; ")}else if has(f.at("alt",default:none)){f.alt}else if has(v.title){number-text(v.title)}else{none}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes,alt:alt))<jps-art>])
      if not only{position-note(if f.kind==table{"Table"}else{"Figure"},n)}
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none,alt:none))<jps-art>]);if not only{position-note("unnumbered table",none)}}
    if only{
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jps-source-note>])}
      pdf.artifact(doc)
    }else{doc}
  }
  show footnote.entry:e=>context{if not query(<jps-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<jps-source-note>).any(m=>m.value==e.note.location()){e}}
  let replay(kind,caption-only:false,artwork:false)=context for (i,p) in query(<jps-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and not caption-only{pagebreak(weak:true)}
    if not artwork{
      if p.n!=none{block(width:100%,sticky:true,if kind==table{align(center,strong([#p.supplement #p.n]))}else{strong([#p.supplement #p.n])})}
      if p.title!=none{block(width:100%,sticky:true,if kind==table{align(center,emph(p.title))}else{p.title})}
      if p.translated!=none{block(p.translated)}
    }
    if kind==table{
      counter("jps-table-note").update(0)
      {
        show footnote:f=>{counter("jps-table-note").step();context{let n=counter("jps-table-note").get().first();[#super(numbering("a",n))#metadata((loc:f.location(),table:i,mark:n,body:f.body))<jps-table-note>]}}
        p.body
      }
      context{let ns=query(<jps-table-note>).filter(m=>m.value.table==i);for item in ns{block(width:100%,[#super(numbering("a",item.value.mark)) #item.value.body])};if ns.len()>0{counter(footnote).update(n=>n - ns.len())}}
    }else if artwork{{set figure(alt:p.alt,supplement:p.supplement,numbering:_=>p.n);oni-figure(p.body,kind:image,caption:none)}}
    if not artwork{if p.note!=none{block(p.note)};p.footnotes}
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    pagebreak(weak:true);heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  if mode=="title"{title-page();return}
  if mode=="figure-proof"{capture(manuscript-body(),only:true);replay(image,artwork:true);return}
  if mode=="captions"{capture(manuscript-body(),only:true);heading(numbering:none)[Figure captions];replay(image,caption-only:true);section("Additional figure captions","figure-legends");return}
  if mode=="tables"{capture(manuscript-body(),only:true);replay(table);section("Additional table legends","table-legends");return}
  if mode=="supplement"{title();heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");section("Supplementary material captions","supplementary-caption");return}
  if named and (people.len()>0 or has-declarations or ("contact-details","author-note","source-note").any(present) or ("running_title","correspondence_address","correspondence_phone").any(k=>has(meta.at(k,default:"")))){title-page();pagebreak(weak:true)}
  title()
  if not named{section("Title note","source-note-blind")}
  abstract()
  counter(footnote).update(0)
  capture(manuscript-body())
  section("Additional notes","notes")
  if named{section("Acknowledgments","acknowledgements")}
  if not named and mode=="complete"{declarations()}
  else if not named and has-declarations{block([Declarations are provided on the separate title page.])}
  refs()
  context if query(<jps-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
  section("Table legends","table-legends")
  context if query(<jps-art>).any(m=>m.value.kind==image){pagebreak(weak:true);heading(numbering:none)[Figure captions];replay(image,caption-only:true)}
  section("Additional figure captions","figure-legends")
  if mode=="complete"{context if query(<jps-art>).any(m=>m.value.kind==image){pagebreak(weak:true);replay(image,artwork:true)}}
  section("Supplementary material captions","supplementary-caption")
  if present("supplement"){if mode=="complete"{pagebreak(weak:true);section("Supplementary material","supplement")}else{block([Supplementary material is supplied separately.])}}
}
