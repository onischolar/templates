#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:23.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set table(align:left+top,inset:(x:4pt,y:4pt),stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}))
  show table:t=>block(breakable:true,stroke:(bottom:.5pt),t)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  show:oni-figures
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,above:0pt,below:15.6pt,sticky:true,strong(t))}
  let count()=if has(g("word_count")){block([Word count: #g("word_count")])}
  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in people{
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      block(width:100%,sticky:true,strong(a.name))
      if units.len()>0{block(units.join("; "))}
      for (lab,k) in (("Present address","present_address"),("Department","department"),("Location","location"),("Address","address"),("Telephone","phone"),("Email","email"),("ORCID","orcid"),("Author note","note")){
        if has(a.at(k,default:"")){block([#lab: #a.at(k)])}
      }
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    count()
    section("Contact details","contact-details")
    section("Author note","author-note")
    section("Acknowledgments","acknowledgements")
    section("Funding","funding")
    section("Author contributions","author-contributions")
    section("Permissions","permissions")
    section("Disclosure statement","conflicts")
    section("Authors’ biographies","biography")
  }
  let abstracts()={
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References (checking copy)]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let notes-counter=counter("eh-endnotes")
  let note-mark(f)={
    notes-counter.step()
    context{
      let i=notes-counter.get().first()
      [#metadata((index:i,body:f.body,origin:f.location()))<eh-note>#link(label("eh-note-"+str(i)),super(str(i)))]
    }
  }
  set footnote.entry(separator:none)
  show footnote.entry:e=>context if not query(<eh-note>).any(m=>m.value.origin==e.note.location()) and not query(<eh-hidden-note>).any(m=>m.value==e.note.location()){e}
  let endnotes()=context{
    let entries=query(<eh-note>).map(e=>e.value)
    if entries.len()>0 or present("notes"){
      pagebreak(weak:true);heading(numbering:none)[Endnotes]
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      for e in entries{block(width:100%,breakable:true,[#metadata(none)#label("eh-note-"+str(e.index))#super(str(e.index)) #e.body])}
      s("notes")
    }
  }
  let appendix()={
    let material=s("appendix")
    if not has(material){return}
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      if mode!="figures"{pagebreak(weak:true)}
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:23.6pt,below:15.6pt,sticky:true,strong([Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }

  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture(body,only:false)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let alts=graphic-alt(v.body).filter(has)
      pdf.artifact([#metadata((n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes,alt:if alts.len()>0{alts.join("; ")}else{f.at("alt",default:none)}))<eh-art>])
      if not only{
        block(width:100%,align(center,if n==none{[Figure artwork is supplied separately.]}else{[Insert Figure #n here.] }))
      }
    }
    if only{
      set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,table,pagebreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<eh-hidden-note>])}
      pdf.artifact(body)
    }else{body}
  }
  let captions(artwork:false)=context{
    let xs=query(<eh-art>).map(x=>x.value)
    if xs.len()>0 and not artwork{pagebreak(weak:true);heading(numbering:none)[Figure captions]}
    for (i,x) in xs.enumerate(){
      if artwork{
        if i>0{pagebreak(weak:true)}
        {set figure(numbering:_=>x.n,supplement:[Figure],alt:if has(x.alt){x.alt}else{none});oni-figure(x.body,kind:image,caption:x.title)}
      }else{
        block(width:100%,above:8pt,below:4pt,[#if x.n!=none{strong([Figure #x.n. ])}#if x.title!=none{x.title}])
      }
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if x.footnotes!=none{x.footnotes}
    }
    if present("figure-legends"){section("Additional figure captions","figure-legends")}
  }
  let article()={s("body");s("tables");s("figures");appendix()}
  let cover()=if named{
    title(t:[Cover letter]);title();identity();section("Cover letter","cover-letter")
    section("AI use disclosure","ai-declaration")
  }
  if mode=="title"{title();identity()}
  else if mode=="cover"{cover()}
  else if mode=="references"{title();refs()}
  else if mode=="supplement"{title(t:[Supplementary material]);{show footnote:note-mark;s("supplement")};endnotes()}
  else if mode=="figures"{title(t:[Separate figures]);capture(article(),only:true);captions(artwork:true)}
  else{
    title()
    if named{identity()}
    abstracts()
    {show footnote:note-mark;capture(article())}
    if not named{section("Disclosure statement","conflicts-blind")}
    section("Data availability","data-availability-blind")
    endnotes()
    if mode=="complete"{
      refs();captions(artwork:true);section("Supplementary material","supplement")
      if named and (present("cover-letter") or present("ai-declaration")){pagebreak(weak:true);cover()}
    }else{
      if present("bib_manual"){section("References","bib_manual")}
      captions()
      if present("supplement"){block([Supplementary material is supplied separately.])}
      if named and (present("cover-letter") or present("ai-declaration")){block([The cover letter accompanies the submission.])}
    }
  }
}
