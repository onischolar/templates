#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:23.6pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic",weight:"regular")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure.caption:set text(weight:"bold")
  show figure:set block(above:12pt,below:12pt)
  set table(align:left+top,inset:(x:4pt,y:7.8pt),stroke:(x:none,y:.45pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show:oni-figures
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:15.6pt,sticky:true,align(center,strong(t)))}
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in people{
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      block(width:100%,[#strong(a.name)#if units.len()>0{[: #units.join("; ")]}])
      if a.at("corresponding",default:false){block([Correspondence to be sent to: #a.name])}
      for v in (a.at("address",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("orcid",default:""),a.at("present_address",default:"")){if has(v){block(v)}}
    }
    if has(g("correspondence_fax")){block([Fax: #g("correspondence_fax")])}
    if has(g("submission_date")){block([Date of submission: #g("submission_date")])}
    section("Contact details","contact-details")
  }
  let cover()={
    title(t:[Cover letter]);title();identity()
    if named{
      s("cover-letter")
      section("Data and documentation","data-availability")
      section("Research involving human subjects","ethics")
      section("Disclosure","prepublication-statement")
      section("Competing interests","conflicts")
      section("Funding","funding")
      section("Acknowledgments","acknowledgements")
      section("AI disclosure","ai-declaration")
    }
  }
  let appendix(material)=if has(material){
    let p=material.at("children",default:(material,))
    let cuts=range(p.len()).filter(i=>p.at(i).func()==heading and p.at(i).depth==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:p.len())}else{p.len()}
      for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
      {
        set figure(numbering:n=>letter+"."+str(n))
        set math.equation(numbering:n=>[(#(letter+"."+str(n)))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:23.6pt,below:15.6pt,sticky:true,strong([Appendix #letter#if h.body!=[Appendix]{[: #h.body]}]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        p.slice(start,end).join()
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
  let capture(body)={
    show figure:f=>context{
      if f.kind in (image,table){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let descriptions=graphic-alt(original).filter(has)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:original,title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:if descriptions.len()>0{descriptions.join("; ")}else{f.at("alt",default:none)}))<aepp-art>])
        block(width:100%,above:6pt,below:6pt,align(center,[#f.supplement #n about here]))
      }else{f}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none))<aepp-art>#block(width:100%,align(center,[Table about here]))])
    body
  }
  let tail()=context{
    let rows=query(<aepp-art>).map(m=>m.value)
    let figures=rows.filter(r=>r.kind==image)
    if figures.len()>0 or present("figure-legends"){
      pagebreak(weak:true)
      heading(numbering:none)[Figure legends]
      for r in figures{
        block(width:100%,above:6pt,below:6pt,strong([#r.supplement #r.n. #r.title]))
        if has(r.translated){block(r.translated)}
        if has(r.note){block(r.note)}
      }
      s("figure-legends")
    }
    for r in rows.filter(r=>r.kind==table){
      pagebreak(weak:true)
      if r.n!=none{block(width:100%,above:6pt,below:6pt,sticky:true,strong([#r.supplement #r.n. #r.title]))}
      if has(r.translated){block(r.translated)}
      r.body
      if has(r.note){block(r.note)}
      if has(r.footnotes){r.footnotes}
    }
    for r in figures{
      pagebreak(weak:true)
      if r.n!=none{
        set figure(supplement:r.supplement,numbering:_=>r.n,alt:if has(r.alt){r.alt}else{"Figure"})
        oni-figure(r.body,kind:image,caption:r.title)
      }else{r.body}
      if has(r.footnotes){r.footnotes}
    }
  }
  let note-counter=counter("aepp-endnote")
  set footnote.entry(separator:none)
  show footnote.entry:e=>context{if not query(<aepp-note>).any(x=>x.value.origin==e.note.location()){e}}
  let body-notes(x)={
    show footnote:n=>context{
      note-counter.step()
      context{
        let i=note-counter.get().first()
        [#metadata((n:i,body:n.body,origin:n.location()))<aepp-note>#link(label("aepp-note-"+str(i)),super(str(i)))]
      }
    }
    x
  }
  let notes()=context{
    let rows=query(<aepp-note>).map(x=>x.value)
    if rows.len()>0 or present("notes"){
      heading(numbering:none)[Endnotes]
      for r in rows{block(width:100%,[#metadata(none)#label("aepp-note-"+str(r.n))#super(str(r.n)) #r.body])}
      s("notes")
    }
  }
  let supp(include-refs:true)={
    title(t:[Supporting material]);title();identity()
    s("supplement")
    if include-refs{refs()}
  }
  if mode=="title"{title();identity()}
  else if mode=="cover"{cover()}
  else if mode=="supplement"{supp()}
  else{
    if named and (people.len()>0 or present("contact-details")){
      title();identity();pagebreak(weak:true)
    }
    title()
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
    if has(g("jel_codes")){block([*JEL classifications:* #g("jel_codes")])}
    body-notes(capture({s("body");s("figures");s("tables");appendix(s("appendix"))}))
    if named{section("Acknowledgments","acknowledgements");section("AI disclosure","ai-declaration")}
    else{section("AI disclosure","ai-declaration-blind")}
    if mode!="complete" and present("supplement"){block([Supporting material is supplied separately.])}
    notes()
    if present("bibliography") or present("bib_manual"){pagebreak(weak:true);refs()}
    tail()
    if mode=="complete"{
      if present("supplement"){pagebreak(weak:true);supp(include-refs:false)}
      if named and present("cover-letter"){pagebreak(weak:true);cover()}
    }
  }
}
