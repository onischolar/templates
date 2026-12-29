#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("export_mode",d:"complete")
  let main=mode=="main"
  let complete=mode=="complete"
  let branch(k)=if named{s(k)}else{s(k+"-blind")}
  let aff(a)=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
  let units=authors.map(aff).flatten().dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  let primary=if contacts.len()>0{contacts}else if authors.len()>0{(authors.first(),)}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  show:oni-academic-defaults
  show:oni-figures
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:("Arial",)+latin-sans,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"en",region:"GB")
  set par(justify:true,first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:27.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):h=>context block(width:100%,sticky:true,{set par(justify:false,first-line-indent:0pt);align(left,[#if h.numbering!=none{[#counter(heading).display(h.numbering) ]}#upper(h.body)])})
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(weight:"bold")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set text(size:12pt,weight:"regular",style:"italic")
  set figure(numbering:"1",gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:1.5pt,spacing:1.5pt)
  show figure.caption:set block(width:100%,sticky:true,below:6pt)
  show figure.caption:set align(left)
  set table(align:center,inset:4pt)
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:1.35pt,spacing:1.35pt)
  set footnote(numbering:"1")
  set footnote.entry(separator:none)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,justify:true,leading:13pt,spacing:13pt)
  set math.equation(numbering:"(1)",number-align:right)
  let section(t,c)=if has(c){heading(numbering:none,t);c;parbreak()}
  let titlepart(details:true)={
    block(width:100%,sticky:true,below:20pt,{set par(justify:false,first-line-indent:0pt,leading:15.6pt,spacing:15.6pt);align(center,text(size:12pt,weight:"bold",meta.title))})
    if named and details{
      block(width:100%,below:12pt,{
        set par(first-line-indent:0pt,justify:false)
        align(center,authors.map(a=>[
          #a.name#if aff(a).len()>0{super(aff(a).map(u=>str(units.position(x=>x==u)+1)).join(","))}
          #if a in primary{super[\*]}
        ]).join([, ]))
      })
      for (i,u) in units.enumerate(){block(width:100%,align(center,[#super(str(i+1)) #u]))}
      for a in primary{
        if has(a.at("email",default:"")){block(width:100%,[Correspondence: #a.name, #link("mailto:"+a.email,a.email)])}
      }
      
      if has(s("correspondence")){block(width:100%,s("correspondence"))}
      if has(s("author-note")){block(width:100%,s("author-note"))}
      if has(g("postal_address")){block(width:100%,[Postal address: #g("postal_address")])}
      if has(g("present_address")){
        if mode=="title-page"{block(width:100%,[Current address#footnote(numbering:"*",[Present address: #g("present_address")])])}
        else{block(width:100%,[Present address: #g("present_address")])}
      }
      if has(s("author-contributions")){section([Author contributions],s("author-contributions"))}
      if mode in ("title-page","cover-letter") and has(s("acknowledgements")){section([Acknowledgements],s("acknowledgements"))}
      if mode in ("title-page","cover-letter") and has(s("funding")){section([Funding],s("funding"))}
    }
    if has(g("short_title")){block([Running title: #g("short_title")])}
  }
  let appendices()=if has(s("appendix")){
    set par(spacing:27.6pt)
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    set figure(numbering:n=>numbering("A1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>[(#numbering("A1",calc.max(1,counter(heading).get().first()),n))])
    show heading.where(level:1):h=>{
      for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)){c.update(0)}
      block(width:100%,sticky:true,above:24pt,below:12pt,context strong([Appendix #counter(heading).display("A") #h.body]))
    }
    s("appendix")
  }
  let fnum(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let record(f)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=numbering(f.numbering,fnum(f))
    pdf.artifact([#metadata((origin:f.location(),kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<journal-deferred>])
    if main {block(width:100%,above:6pt,below:6pt,text(style:"italic",if f.kind==image{[#f.supplement #n is available in the Separate figures export.]}else{[#f.supplement #n is available in the Separate tables export.]}))}
  }
  let record-table(t)=pdf.artifact([#metadata((kind:table,body:t,n:none))<journal-deferred>])
  show footnote.entry:f=>context{if not query(<source-note>).any(m=>m.value==f.note.location()){f}}
  let source(content)={
    show figure:f=>record(f)
    show table:t=>record-table(t)
    show selector(text).or(raw).or(quote).or(heading).or(ref).or(math.equation):none
    show selector(list).or(enum).or(parbreak):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
    pdf.artifact(content)
  }
  let deferred(k,images:true)=context{
    let items=query(<journal-deferred>).map(m=>m.value).filter(m=>m.kind==k)
    for (i,x) in items.enumerate(){
      if images and (i>0 or main){pagebreak(weak:true)}
      if x.n==none{x.body;continue}
      let cap=[#strong[#x.supplement #x.n.] #if x.title!=none{x.title}]
      if k==table{
        set footnote(numbering:"a")
        counter(footnote).update(0)
        block(width:100%,below:6pt,sticky:true,align(left,text(size:10pt,cap)))
        x.body
      }else{
        if images{align(center,x.body)}
        block(width:100%,above:6pt,align(left,text(size:10pt,cap)))
      }
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      x.footnotes
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:13.8pt,hanging-indent:1cm)}else{s("bib_manual")}
  }
  let tail()={
    if named{section([Acknowledgements],s("acknowledgements"));section([Funding],s("funding"))}
    section([Competing interests],branch("competing-interests"))
    section([Ethics approval],branch("ethics-statement"))
    section([Data availability],branch("data-availability"))
  }
  let abstractpart()={
    if has(s("abstract")){heading(numbering:none)[Abstract];s("abstract");parbreak()}
    if meta.keywords_list.len()>0{block(width:100%,below:14pt,[#strong[Keywords:] #meta.keywords_list.join(", ")])}
    if has(s("abstract-ms")){heading(numbering:none)[Abstrak];s("abstract-ms");parbreak()}
    if has(g("keywords_ms")){block(width:100%,below:14pt,[#strong[Kata kunci:] #g("keywords_ms")])}
  }
  let manuscript-body()={
    set par(spacing:27.6pt)
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>]);text(style:"italic",[ (#strong[Footnote not accepted in this manuscript:] #f.body)])}
    s("body");s("tables");s("figures")
  }
  if mode=="title-page"{titlepart()}
  else if mode=="cover-letter"{
    titlepart(details:named)
    if named{section([Cover letter],s("cover-letter"));section([Competing interests],s("competing-interests"))}
  }else if mode in ("figures-file","tables-file"){
    source({s("body");s("tables");s("figures");appendices()})
    if mode=="figures-file"{deferred(image);section([Figure captions],s("figure-legends"))}
    else{deferred(table)}
  }else{
    titlepart(details:named)
    abstractpart()
    if complete{{set par(spacing:27.6pt);s("body");s("tables");s("figures")};tail();refs();appendices();section([Figure captions],s("figure-legends"));if named{section([Cover letter],s("cover-letter"))}}
    else{
      {
        show figure:f=>record(f)
        show table:t=>record-table(t)
        manuscript-body()
      }
      tail()
      refs()
      {
        show figure:f=>record(f)
        show table:t=>record-table(t)
        appendices()
      }
      context{if query(<journal-deferred>).any(m=>m.value.kind==table and m.value.n==none){block(width:100%,[Uncaptioned tables are also included in the Separate tables export.])}}
      deferred(image,images:false)
      section([Figure captions],s("figure-legends"))
      if has(s("cover-letter")){block(width:100%,[The cover letter is available in the Cover letter export.])}
    }
  }
}
