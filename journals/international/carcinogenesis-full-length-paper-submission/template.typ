#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(table-align:left)
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_mode",default:"main")
  let lead=3.2pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,header:context{
    set text(size:10pt)
    if has(m("short_title")){m("short_title")}
    h(1fr);counter(page).display("1")
  })
  set text(font:("Arial",)+latin-sans,size:10pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:6pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(font:("Calibri",)+latin-sans,weight:"bold",size:11pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  set table(inset:(x:5pt,y:3pt),align:left+top)
  show heading:set block(above:14pt,below:14.4pt,sticky:true)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show footnote.entry:e=>context if not query(<carcin-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<carcin-endnote>).any(m=>m.value.loc==e.note.location()) and (mode not in ("figures","tables") or not query(<carcin-source-note>).any(m=>m.value==e.note.location())){e}
  show footnote.entry:set text(size:9pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:lead,spacing:lead)
  set footnote.entry(separator:none)
  let field(label,v)=if has(v){[#strong(label) #v];parbreak()}
  let part(k,label)=if has(s(k)){
    let v=s(k)
    if not v.at("children",default:(v,)).any(e=>e.func()==heading and e.body==label){heading(numbering:none,label)}
    v;parbreak()
  }
  let safe(k)=s(if named{k}else{k+"-blind"})
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:14pt,weight:"bold",meta.title))}
  let details()={
    title()
    if named{
      authors.map(a=>[
        #a.name
        #if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}
        #if a.at("corresponding",default:false){super("*")}
        #if a.at("equal_contribution",default:false){super("‡")}
      ]).join([, ])
      parbreak()
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
      for a in c{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""))}
      field([Correspondence address:],m("correspondence_address"))
      for a in authors{
        field([ORCID (#a.name):],a.at("orcid",default:""))
        field([Present address (#a.name):],a.at("present_address",default:""))
      }
      if authors.any(a=>a.at("equal_contribution",default:false)){[‡ These authors contributed equally to this work.];parbreak()}
    }
    field([Short title:],m("short_title"))
  }
  let abstract()={
    if has(s("abstract")){part("abstract",[Abstract])}
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join(", "))}
    part("summary",[Summary])
  }
  let clean-body()={
    let doc=s("body")
    let found=false
    for e in if has(doc){doc.at("children",default:(doc,))}else{()}{ 
      e
      if not found and e.func()==heading and e.depth==1 and lower(number-text(e.body)).contains("method"){
        field([Cell line authentication:],s("cell-line-authentication"));found=true
      }
    }
    if not found{field([Cell line authentication:],s("cell-line-authentication"))}
  }
  let image-alt-values(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=number-text(title)).dedup()
  let alt-line(values)=block(width:100%,above:4pt,[*Alt text:* #if values.len()==0{[Please add a description of this figure for readers who cannot see it.]}else{values.join("; ")}])
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    set text(font:("Calibri",)+latin-sans,size:11pt,top-edge:1em,bottom-edge:0pt)
    if has(s("bib_manual")){render-bib(s("bib_manual"),size:11pt,leading:4.5pt,entry-spacing:10pt,hanging-indent:0pt)}
    if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:0pt,leading:4.5pt,entry-spacing:10pt)}
  }
  let capture(doc,only:false,markers:true)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<carcin-art>])
      if not only and markers{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==image{if mode=="complete"{[appears after References.]}else{[is supplied separately.]}}else{[appears after References.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<carcin-art> #if not only and markers{[Unnumbered table appears after References.]}])
    if only{
      set heading(outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<carcin-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<carcin-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("carcin-note").update(0)
      {
        show footnote:f=>{counter("carcin-note").step();context{let n=numbering("a",counter("carcin-note").get().first());[#super(n)#metadata((loc:f.location(),table:i,mark:n,body:f.body))<carcin-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<carcin-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(item.value.mark) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{
        if label!=none{block(width:100%,label)}
        alt-line(meaningful-alt(p.body,p.title))
      }
    }
    if not art-only{if p.translated!=none{block(p.translated)};if kind!=table and p.note!=none{block(p.note)};p.footnotes}
  }
  let supp()={
    title()
    heading(numbering:none,[Supporting Information])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if has(s("appendix")){counter(heading).update(0);set heading(numbering:"A.1",supplement:[Appendix]);show heading.where(level:1):e=>context block(sticky:true,strong([Appendix #counter(heading).display("A")#if lower(number-text(e.body))!="appendix"{[. #e.body]}]));let a=s("appendix");if not a.at("children",default:(a,)).any(e=>e.func()==heading and e.depth==1){heading(level:1,[Appendix])};a};s("supplementary")
    if mode=="supplement"{refs()}
  }
  if mode=="figures"{capture({clean-body();s("tables");s("figures")},only:true);replay(image,graphics:true,art-only:true)}
  else if mode=="tables"{capture({clean-body();s("tables");s("figures")},only:true);replay(table)}
  else if mode=="graphical"{part("graphical-abstract",[Graphical abstract])}
  else if mode=="title"{details()}
  else if mode=="supplement"{supp()}
  else if mode=="cover"{details();if named{part("cover-letter",[Cover letter])}}
  else{
    details()
    abstract()
    {set par(first-line-indent:30pt);capture(clean-body())}
    if named{
      heading(numbering:none,[Acknowledgements]);s("acknowledgements")
      heading(numbering:none,[Author Contributions]);s("author-contributions")
    }
    if has(s("supplementary")) or has(s("appendix")) {
      heading(numbering:none,[Supplementary material])
      [Supplementary material can be found at #link("https://academic.oup.com/carcin").]
    }
    heading(numbering:none,[Ethics Statement]);safe("ethics");field([Consent:],safe("consent"))
    heading(numbering:none,[Conflict of interest]);safe("competing-interests")
    if named{heading(numbering:none,[Funding]);s("funding")}
    heading(numbering:none,[Data Availability Statement]);safe("data-availability")
    if has(safe("ai-disclosure")){heading(numbering:none,[AI disclosure]);safe("ai-disclosure")}
    capture({s("tables");s("figures")},markers:false)
    refs()
    context if query(<carcin-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
    context if query(<carcin-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true);heading(numbering:none,[Figure legends]);replay(image,graphics:mode=="complete");s("figure-legends")
    }
    if mode=="complete"{
      if has(s("appendix")) or has(s("supplementary")){pagebreak(weak:true);supp()}
      if has(s("graphical-abstract")){pagebreak(weak:true);part("graphical-abstract",[Graphical abstract])}
      if named and has(s("cover-letter")){pagebreak(weak:true);part("cover-letter",[Cover letter])}
    }else{
      if has(s("appendix")) or has(s("supplementary")){[Appendices and supplementary material are supplied separately.];parbreak()}
      if has(s("graphical-abstract")){[Graphical abstract is supplied separately.];parbreak()}
    }
  }
}
