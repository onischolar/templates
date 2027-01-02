#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let safe(k)=s(if named{k}else{k+"-blind"})
  let part=g("document_part",d:"main")
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let contact=(authors.filter(a=>a.at("corresponding",default:false))+authors.filter(a=>has(a.at("email",default:"")))).first(default:none)
  set document(title:meta.title,author:if part!="main" and named{authors.map(a=>a.name)}else{()})
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading:set block(above:15.6pt,below:10pt,sticky:true)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption:set text(font:("Arial Narrow",)+latin-sans,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  set table(align:left+top,inset:4pt,stroke:(x:none,y:.5pt),fill:none)
  show table.cell:set text(font:("Arial Narrow",)+latin-sans,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right)
  let section(l,v,required:false)=if required or has(v){heading(numbering:none,outlined:false,l);if has(v){v;parbreak()}}
  let pair(l,v)=if has(v){block(width:100%,[#strong(l): #v])}
  let title()={
    if has(meta.title){block(width:100%,sticky:true,below:12pt,text(size:16pt,weight:"bold",meta.title))}
    pair([Running title],g("running_title"))
  }
  let title-info()=if named{
    title()
    for a in authors{
      block(width:100%,[#strong(a.name) #if a==contact{super("*")}])
      for u in units(a){block(u)}
      pair([Postal address],a.at("address",default:""))
      pair([Email],a.at("email",default:""))
      pair([ORCID],a.at("orcid",default:""))
      pair([Present address],a.at("present_address",default:""))
      pair([Author note],a.at("note",default:""))
    }
    if contact!=none{pair([Corresponding author],[#contact.name #contact.at("email",default:"")])}
    s("author-note")
    s("contact-details")
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:6pt)}
    else{s("bib_manual")}
  }
  let note-ethics=safe("ethics-statement")
  let manuscript-body()={
    let b=s("body")
    let ns=if has(b){b.at("children",default:(b,))}else{()}
    let hit=ns.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Material and Methods],[Materials and Methods],[Methods]))
    if hit!=none and has(note-ethics) and not has(s("methods")){
      ns.slice(0,hit+1).join()
      note-ethics
      parbreak()
      ns.slice(hit+1).join()
    }else{
      if has(note-ethics) and not has(s("methods")){section([Ethics statement],note-ethics)}
      b
    }
    for (k,l) in (("introduction","Introduction"),("methods","Material and Methods"),("results","Results"),("discussion","Discussion"),("conclusions","Conclusions")){
      if has(s(k)){
        heading(numbering:none,l)
        if k=="methods" and has(note-ethics){note-ethics;parbreak()}
        s(k)
        parbreak()
      }
    }
    s("figures")
    s("tables")
    if has(s("appendix")){section([Appendix],s("appendix"))}
  }
  let capture-figure(f)=context{
    let p=oni-parts(f)
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    let d=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{(body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes)}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,..d))<jafs-art>])
  }
  let capture-table(t)=pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<jafs-art>])
  let capture-image(i)=pdf.artifact([#metadata((kind:image,n:none,supplement:[Figure],body:i,title:none,note:none,translated:none,footnotes:[]))<jafs-art>])
  let capture(content,source-only:false)={
    show figure.where(kind:table):capture-figure
    show table:capture-table
    show figure.where(kind:image):f=>if source-only{capture-figure(f)}else{f}
    show image:i=>if source-only{capture-image(i)}else{i}
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jafs-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context{if not query(<jafs-hidden-note>).any(m=>m.value==e.note.location()){e}}
  let art(kind,standalone:false,legends:false)=context{
    let items=query(<jafs-art>).map(m=>m.value).filter(p=>p.kind==kind)
    for (i,p) in items.enumerate(){
      if not legends and (i > 0 or not standalone){pagebreak(weak:true)}
      let cap=if p.n!=none or has(p.title){text(font:("Arial Narrow",)+latin-sans,size:9pt,[#p.supplement #p.n. #p.title])}
      if kind==table and not legends and has(cap){block(width:100%,sticky:true,cap)}
      if not legends{if kind==table{p.body}else{align(center,p.body)}}
      if (legends or kind==image) and has(cap){block(width:100%,cap)}
      if has(p.translated){block(p.translated)}
      if has(p.note){block(width:100%,text(font:("Arial Narrow",)+latin-sans,size:9pt,p.note))}
      p.footnotes
    }
  }
  if part=="author-info"{title-info();return}
  if part=="figures-file"{capture(manuscript-body(),source-only:true);art(image,standalone:true);return}
  if part=="tables-file"{capture(manuscript-body(),source-only:true);art(table,standalone:true);return}
  if part=="captions"{capture(manuscript-body(),source-only:true);art(image,standalone:true,legends:true);return}
  if part=="graphical-abstract"{
    set page(numbering:none)
    show figure:f=>f.body
    align(center+horizon,s("graphical-abstract"))
    return
  }
  if part=="response"{title();section([Response to reviewers],safe("reviewer-response"));return}
  if part=="supplement"{title();section([Additional material],s("supporting-information"));refs();return}
  if part=="complete" and named and authors.len()>0{title-info();pagebreak(weak:true)}
  title()
  if has(safe("prior-report")){block(width:100%,footnote(numbering:_=>[],safe("prior-report")));counter(footnote).update(0)}
  section([Abstract],s("abstract"))
  if meta.keywords_list.len()>0{pair([Key words],meta.keywords_list.sorted(key:lower).join("; "))}
  capture(manuscript-body())
  if named{section([Acknowledgements],s("acknowledgements"))}
  section([Funding],safe("funding"))
  let coi=safe("competing-interests")
  section([Conflict of interest],if has(coi){coi}else if g("no_conflicts",d:false){[The authors declare that there is no conflict of interest.]}else{none},required:true)
  section([AI declaration],safe("ai-declaration"))
  refs()
  art(table)
  if part=="complete"{
    section([Additional material],s("supporting-information"))
    section([Article image],s("graphical-abstract"))
    section([Response to reviewers],safe("reviewer-response"))
  }else{
    if has(s("supporting-information")){section([Additional material],s("supporting-information"))}
    if has(s("graphical-abstract")){block[Article image is supplied separately after acceptance.]}
  }
}
