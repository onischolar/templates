#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],(),[ ])
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let title=if meta.title==""{"Manuscript"}else{meta.title}
  set document(title:title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1.25in,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:18pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)")
  set figure(numbering:"1",gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure.caption:it=>context block(width:100%,sticky:it.position==top,[#if it.numbering!=none{strong([#it.supplement #it.counter.display(it.numbering). ])}#it.body])
  set table(inset:(x:4pt,y:4pt),align:left+top,stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}))
  show table:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table:t=>block(breakable:true,stroke:(bottom:.5pt),t)
  show raw.where(block:true):oni-raw-block
  set footnote.entry(separator:none)
  let end-counter=counter("ajcm-notes")
  let note-mark(f)={
    end-counter.step()
    context{
      let i=end-counter.get().first()
      [#metadata((index:i,body:f.body,origin:f.location()))<ajcm-note>#link(label("ajcm-note-"+str(i)),super(str(i)))]
    }
  }
  show footnote:f=>note-mark(f)
  show footnote.entry:e=>context {if mode not in ("tables","figures","supplement") and not query(<ajcm-note>).any(m=>m.value.origin==e.note.location()) and not query(<source-note>).any(m=>m.value==e.note.location()){e}}
  let footnotes(include-manual:true)=context{
    let entries=query(<ajcm-note>).map(m=>m.value)
    if entries.len()>0 or (include-manual and has(s("footnotes"))){
      pagebreak(weak:true);heading[Footnotes]
      for e in entries{block(width:100%,[#metadata(none)#label("ajcm-note-"+str(e.index))#super(str(e.index)) #e.body])}
      if include-manual{s("footnotes")}
    }
  }
  let sec(k,l,allowed:true)=if allowed and has(s(k)){heading(l);s(k)}
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture(f,notice:false)=context {
    let p=oni-parts(f)
    let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    let alt=graphic-alt(v.body).filter(has)
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes,alt:if alt.len()>0{alt.join("; ")}else{f.at("alt",default:none)}))<ajcm-art>])
    if notice{block(width:100%,if f.kind==table{if n==none{[Unnumbered table appears at the end.]}else{[Insert Table #n here.]}}else{if n==none{[Figure artwork supplied separately.]}else{[Figure #n supplied separately.]}})}
  }
  let bare-table(t,notice:false)={
    pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none,alt:none))<ajcm-art>])
    if notice{block([Unnumbered table appears at the end.])}
  }
  let body=s("body")
  let appendix()=if has(s("appendix")){
    set heading(numbering:"A.1",supplement:[Appendix])
    counter(heading).update(0)
    show heading.where(level:1):h=>context block(width:100%,above:16pt,below:12pt,sticky:true,strong([Appendix #counter(heading).display("A") #if h.body!=[Appendix]{h.body}]))
    let x=s("appendix")
    if not x.at("children",default:(x,)).any(n=>n.func()==heading and n.depth==1){heading[Appendix]}
    x
  }
  let source-only(x)={
    set figure(alt:"Source element")
    show image:none
    show figure:f=>if f.kind in (image,table){capture(f)}else{none}
    show table:t=>bare-table(t)
    show heading:set heading(bookmarked:false,outlined:false)
    show selector(text).or(heading,ref,math.equation,list,enum,parbreak,raw,quote,line,rect):none
    show footnote:f=>context {pdf.artifact([#metadata(f.location())<source-note>])}
    pdf.artifact(x)
  }
  let art(kind,graphics:false,labels:true)=context{
    let items=query(<ajcm-art>).map(m=>m.value).filter(x=>x.kind==kind)
    if (items.len()>0 or has(s("figure-legends"))) and labels and kind==image and not graphics{pagebreak(weak:true);heading[Figure Legends]}
    for (i,p) in items.enumerate(){
      if (kind==table or graphics) and (i>0 or mode=="manuscript"){pagebreak(weak:true)}
      if kind==table{
        if p.n!=none or p.title!=none{block(width:100%,sticky:true,[#if p.n!=none{strong([#p.supplement #p.n. ])}#if p.title!=none{p.title}])}
        {show footnote:f=>note-mark(f);p.body}
      }else if graphics{
        figure(p.body,kind:image,supplement:p.supplement,caption:p.title,numbering:if p.n==none{none}else{_=>p.n},alt:if has(p.alt){p.alt}else{"Figure"})
      }else if p.n!=none or p.title!=none{block(width:100%,[#if p.n!=none{strong([#p.supplement #p.n. ])}#if p.title!=none{p.title}])}
      if p.translated!=none{block(p.translated)}
      if p.note!=none{block(p.note)}
      if p.footnotes!=none{p.footnotes}
    }
    if kind==image and not graphics{s("figure-legends")}
  }
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let degrees=g("author_degrees").split(regex("\\s*;\\s*"))
  let front()={
    block(width:100%,below:20pt,sticky:authors.len()>0,align(center,text(size:14pt,weight:"bold",title)))
    if authors.len()>0{
      block(width:100%,authors.enumerate().map(row=>{let (i,a)=row;let marks=units(a).map(u=>str(orgs.position(x=>x==u)+1));[#a.name#if has(degrees.at(i,default:"")){[, #degrees.at(i)]}#if marks.len()>0{super(marks.join(","))}]}).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
      for a in authors{
        let em=a.at("email",default:"")
        if a.at("corresponding",default:false){
          block([Correspondence: #a.name])
          for field in (a.at("address",default:""),a.at("phone",default:""),em){if has(field){block(field)}}
        }else if has(em){block([#a.name: #em])}
        if has(a.at("present_address",default:"")){block([#a.name, Present address: #a.present_address])}
        if has(a.at("orcid",default:"")){block([#a.name, ORCID: #a.orcid])}
        if has(a.at("note",default:"")){block([#a.name: #a.note])}
      }
      if has(g("correspondence_fax")){block([Fax: #g("correspondence_fax")])}
      if has(s("contact-details")){block(width:100%,s("contact-details"))}
      if has(s("author-note")){block(width:100%,s("author-note"))}
    }
    if has(g("short_title")){block([Running title: #g("short_title")])}
    if mode=="manuscript"{
      context block([Pages: #counter(page).final().first() · Figures: #query(<ajcm-art>).filter(m=>m.value.kind==image).len() · Tables: #query(<ajcm-art>).filter(m=>m.value.kind==table).len()])
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true);heading[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let declarations()={
    sec("acknowledgements",[Acknowledgments],allowed:named)
    sec("funding",[Funding],allowed:named)
    sec(if named{"competing-interests"}else{"anonymous-competing-interests"},[Conflict of Interest])
    sec(if named{"ethics"}else{"anonymous-ethics"},[Ethics Statement])
    sec("author-contributions",[Author Contributions],allowed:named)
    sec(if named{"declaration-of-generative-ai"}else{"anonymous-declaration-of-generative-ai"},[Use of Generative AI])
  }
  let supp()=if has(s("supplementary")){
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    show figure.where(kind:image):set figure(numbering:"S1")
    show figure.where(kind:table):set figure(numbering:"S1")
    sec("supplementary",[Supplementary Information])
  }
  if mode in ("figures","tables"){
    source-only(body);source-only(s("tables"));source-only(s("figures"));source-only(appendix())
    art(if mode=="figures"{image}else{table},graphics:mode=="figures")
    footnotes(include-manual:false);return
  }
  if mode=="supplement"{supp();footnotes(include-manual:false);if has(s("supplementary")){refs()};return}
  if mode=="cover"{if named{heading[Cover Letter];front();s("cover-letter")};return}
  front()
  if has(s("abstract")) or has(body){pagebreak(weak:true)}
  sec("abstract",[Abstract])
  if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  {
    show figure:f=>if mode=="manuscript" and f.kind in (image,table){capture(f,notice:true)}else{f}
    show table:t=>if mode=="manuscript"{bare-table(t,notice:true)}else{t}
    body;s("tables");s("figures");appendix()
  }
  declarations()
  if mode=="manuscript" and has(s("supplementary")){block([Supplementary information is supplied separately.])}
  refs()
  if mode=="manuscript"{art(table);art(image)}
  if mode=="complete" and has(s("figure-legends")){pagebreak(weak:true);sec("figure-legends",[Figure Legends])}
  footnotes()
  if mode=="complete"{supp();if named{sec("cover-letter",[Cover Letter])}}
}
