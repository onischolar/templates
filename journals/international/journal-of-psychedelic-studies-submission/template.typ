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
  set page(paper:"a4",margin:1.25in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"regular")
  show heading:set block(width:100%,above:lead+6pt,below:lead,sticky:true)
  show heading.where(level:1):h=>block(width:100%,above:lead+6pt,below:lead,sticky:true,upper(h.body))
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"bold",style:"italic")
  show heading.where(level:5):set text(style:"italic")
  set table(inset:4pt,align:left+top)
  show table.cell:set text(size:12pt)
  show table.cell:set par(leading:lead,spacing:lead)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:5pt)
  set figure.caption(separator:[ ])
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:13pt,spacing:13pt)
  let section(label,k)=if present(k){heading(numbering:none,label);s(k);parbreak()}
  let key(k)=if named{k}else{k+"-blind"}
  let title()=if has(meta.title){block(width:100%,below:lead,align(center,strong(meta.title)))}
  let title-page()={
    title()
    if named{
      let corr=people.filter(a=>a.at("corresponding",default:false))
      let fallback=people.find(a=>has(a.at("email",default:"")))
      for a in people{
        let affiliations=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
        let details=affiliations+("department","location","address","email","orcid").map(k=>a.at(k,default:"")).filter(has)
        if a in corr or (corr.len()==0 and a==fallback){details.push("Corresponding author")}
        block([#a.name#if details.len()>0{[: #details.join("; ")]}])
      }
      for (label,k) in (("Short running title","running_title"),("Submission date","submission_date"),("Correspondence address","correspondence_address"),("Telephone","correspondence_phone")){if has(meta.at(k,default:"")){block([#strong(label): #meta.at(k)])}}
      section("Contact details","contact-details")
      for (label,k) in (("Funding sources","funding"),("Authors’ contribution","author-contributions"),("Conflict of interest","conflicts")){
        block([#strong(label): #s(k)])
      }
      section("Acknowledgments","acknowledgements");section("Author note","author-note")
      section("Title note","source-note")
    }
  }
  let abstract()={
    let pairs=(("Background and aims","abstract-objective"),("Methods","abstract-methods"),("Results","abstract-results"),("Conclusions","abstract-conclusions"))
    if present("abstract") or pairs.any(((_,k))=>present(k)){
      heading(numbering:none)[Abstract];s("abstract")
      for (label,k) in pairs{block([#strong(label): #s(k)])}
    }
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(", ")])}
  }
  let manuscript-body()={
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    let methods-tail()={
      if present(key("ai-declaration")){heading(level:2,numbering:none)[AI use declaration];s(key("ai-declaration"));parbreak()}
      if (typ=="research" and present("body")) or present(key("ethics")) or present(key("consent")){
        heading(level:2,numbering:none)[Ethics];s(key("ethics"));if present(key("consent")){parbreak();s(key("consent"))};parbreak()
      }
    }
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
  let position-note(kind,n)=block(width:100%,height:32pt)[#place(right+top,dx:63pt,block(width:60pt,text(size:9pt,top-edge:1em,bottom-edge:0pt,[Insert #kind #if n!=none{n} here])))]
  let capture(doc,only:false)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<jps-art>])
      if not only{position-note(if f.kind==table{"Table"}else{"Figure"},n)}
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<jps-art>]);if not only{position-note("unnumbered table",none)}}
    if only{
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jps-source-note>])}
      doc
    }else{doc}
  }
  show footnote.entry:e=>context{if not query(<jps-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<jps-source-note>).any(m=>m.value==e.note.location()){e}}
  let replay(kind)=context for (i,p) in query(<jps-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0{pagebreak(weak:true)}
    if p.n!=none{block(width:100%,sticky:true,strong([#p.supplement #p.n]))}
    if p.title!=none{block(width:100%,sticky:true,emph(p.title))}
    if p.translated!=none{block(p.translated)}
    if kind==table{
      counter("jps-table-note").update(0)
      {
        show footnote:f=>{counter("jps-table-note").step();context{let n=counter("jps-table-note").get().first();[#super(numbering("a",n))#metadata((loc:f.location(),table:i,mark:n,body:f.body))<jps-table-note>]}}
        p.body
      }
      context{let ns=query(<jps-table-note>).filter(m=>m.value.table==i);for item in ns{block(width:100%,[#super(numbering("a",item.value.mark)) #item.value.body])};if ns.len()>0{counter(footnote).update(n=>n - ns.len())}}
    }else{align(center,p.body)}
    if p.note!=none{block(p.note)}
    p.footnotes
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    pagebreak(weak:true);heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  if mode=="title"{title-page();return}
  if mode=="figure-proof"{capture(manuscript-body(),only:true);replay(image);section("Additional figure legends","figure-legends");return}
  if mode=="tables"{capture(manuscript-body(),only:true);replay(table);section("Table legends","table-legends");return}
  if mode=="supplement"{title();heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");section("Supplementary material captions","supplementary-caption");return}
  if named and (people.len()>0 or ("funding","author-contributions","conflicts","acknowledgements","contact-details","author-note","source-note").any(present) or ("running_title","submission_date","correspondence_address","correspondence_phone").any(k=>has(meta.at(k,default:"")))){title-page();pagebreak(weak:true)}
  title()
  if not named{section("Title note","source-note-blind")}
  abstract()
  if present("body"){pagebreak(weak:true)}
  capture(manuscript-body())
  section("Additional notes","notes")
  section("Data availability",key("data-availability"))
  // The official submission uses these statements only on the separate named title page.
  refs()
  context if query(<jps-art>).any(m=>m.value.kind==image){pagebreak(weak:true);replay(image)}
  section("Additional figure legends","figure-legends")
  context if query(<jps-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
  section("Table legends","table-legends")
  section("Supplementary material captions","supplementary-caption")
  if present("supplement"){if mode=="complete"{pagebreak(weak:true);section("Supplementary material","supplement")}else{block([Supplementary material is supplied separately.])}}
}
