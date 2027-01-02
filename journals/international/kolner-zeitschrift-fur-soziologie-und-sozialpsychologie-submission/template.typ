#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let de=meta.lang_code in ("de","de-DE","de-AT","de-CH")
  let word(de-text,en-text)=if de{de-text}else{en-text}
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
  set heading(numbering:(..n)=>if n.pos().len()<=3{numbering("1.1",..n)}else{none})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading:set align(left)
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:5):set text(size:11pt,weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:it=>block(width:100%,sticky:true,align(left,[
    #if it.numbering!=none{strong([#it.supplement #context it.counter.display(it.numbering)]);linebreak()}
    #emph(it.body)
  ]))
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt,stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}))
  show table.cell:set par(first-line-indent:0pt,leading:8.7pt,spacing:8pt)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:e=>context{
    if not query(<submission-source-footnote>).any(m=>m.value==e.note.location()) and not query(<export-table-note>).any(m=>m.value==e.note.location()){e}
  }
  let find-notes(c)={
    if c==none{return ()}
    if c.func()==footnote{return (c,)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(find-notes).flatten()
  }
  let note-mark(n)=numbering("a",n)
  let table-body(body,after:none)={
    let entries=find-notes(body)
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context [#metadata(f.location())<export-table-note>#super(note-mark(counter("export-table-note").get().first()))]
      }
      body
    }
    if after!=none{after}
    for (i,f) in entries.enumerate(){block(width:100%,above:4pt,[#super(note-mark(i+1)) #f.body])}
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let actual-alt(original,title)=graphic-alt(original).map(v=>if has(v) and v!=number-text(title){v}else{none})
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body,after:if p.above{none}else{[ #v(6pt,weak:true)#p.captions ]})
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  set math.equation(numbering:"(1)",number-align:right)
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let required(t,k)={
    heading(numbering:none,t)
    if present(k){s(k);parbreak()}
  }
  let title(t:meta.title)=if has(t){block(width:100%,below:12pt,sticky:true,align(center,strong(text(size:12pt,t))))}
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(style:"italic",t))
  let refs()=if present("bibliography") or present("bib_manual"){
    pagebreak(weak:true)
    heading(numbering:none,word([Literatur],[References]))
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:5pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let identity()=if named{
    set par(first-line-indent:0pt,leading:8.7pt,spacing:8pt)
    let aff(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
    for a in people{
      let details=("credentials","degrees","position","department","location").map(k=>a.at(k,default:"")).filter(has)+aff(a)
      let contact=("address","email","orcid","note").map(k=>a.at(k,default:"")).filter(has)
      block(width:100%,sticky:true,[
        #strong(a.name)#if a.at("corresponding",default:false){[ (#word("Korrespondierende Person","Corresponding author"))]}#if has(a.at("present_address",default:"")){footnote([#word("Derzeitige Anschrift","Present address"): #a.present_address])}
        #if (details+contact).len()>0{[ — #(details+contact).join("; ")]}
      ])
    }
  }
  let statistics()={
    if has(g("character_count")){block([#strong[#word("Zeichen einschließlich Leerzeichen","Characters including spaces"):] #g("character_count")])}
    if has(g("word_count")){block([#strong[#word("Wörter","Words"):] #g("word_count")])}
  }
  let abstracts(standalone:false)={
    let title-de=if has(g("title_de")){g("title_de")}else if de{meta.title}else{""}
    let title-en=if has(g("title_en")){g("title_en")}else if not de{meta.title}else{""}
    let keys-de=if has(g("keywords_de")){g("keywords_de")}else if de{meta.keywords_list.join("; ")}else{""}
    let keys-en=if has(g("keywords_en")){g("keywords_en")}else if not de{meta.keywords_list.join("; ")}else{""}
    if present("abstract-de") or (de and present("abstract")) or has(keys-de){
      set text(lang:"de")
      if has(title-de) and (standalone or title-de!=meta.title){block(width:100%,sticky:true,strong(title-de))}
      heading(numbering:none)[Zusammenfassung]
      if de and present("abstract"){s("abstract");parbreak()}
      if present("abstract-de"){s("abstract-de");parbreak()}
      if has(keys-de){block([#strong[Schlüsselwörter:] #keys-de])}
    }
    if present("abstract-en") or (not de and present("abstract")) or has(keys-en){
      set text(lang:"en")
      if has(title-en){block(width:100%,sticky:true,strong(title-en))}
      heading(numbering:none)[Abstract]
      if not de and present("abstract"){s("abstract");parbreak()}
      if present("abstract-en"){s("abstract-en");parbreak()}
      if has(keys-en){block([#strong[Keywords:] #keys-en])}
    }
  }
  let title-declarations()=if named{
    identity()
    section(word("Biografische Angaben","Biographical information"),"author-note")
    section(word("Danksagung","Acknowledgments"),"acknowledgements")
    section(word("Förderung","Funding"),"funding")
    section(word("Interessenkonflikt","Conflict of interest"),"conflicts")
    section(word("Datenverfügbarkeit","Data availability"),"data-availability")
    section(word("KI-Erklärung","AI declaration"),"ai-declaration")
  }
  let appendix()=if present("appendix"){
    let material=s("appendix")
    let pieces=material.at("children",default:(material,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    counter(heading).update(0)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A1",i+1,n))])
        set heading(numbering:(..n)=>if n.pos().len()==1{[#word("Anhang","Appendix") #letter]}else{numbering("A.1",i+1,..n.pos().slice(1))})
        if cuts.len()==0{heading(numbering:none)[#word("Anhang","Appendix") #letter]}
        pieces.slice(start,end).join()
      }
    }
  }
  let capture(body, source-only:false, tables:false, images:true, keep:false)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let caption-title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        let explicit=f.at("alt",default:none)
        let descriptions=actual-alt(original,caption-title)+(if has(explicit) and explicit not in ("Table","Figure",number-text(caption-title)){(explicit,)}else{()})
        let seq=counter(figure.where(kind:f.kind)).at(f.location()).first()
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,seq:seq,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:if descriptions.filter(has).len()>0{descriptions.filter(has).join("; ")}else{f.at("alt",default:none)},alt-values:descriptions))<submission-art>])
        if not source-only{
          if keep{f}
          else if f.kind==table{block(width:100%,above:6pt,below:6pt,[\[#word("Hier Tabelle","Insert Table") #n #word("einfügen","here")\]])}
          else{block(width:100%,above:6pt,below:6pt,[\[#word("Hier Abbildung","Insert Figure") #n #word("einfügen","here")\]])}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>{
        if tables{[#metadata((kind:table,n:none,seq:0,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none,alt-values:()))<submission-art>]}
        if tables and not source-only{block(width:100%,above:6pt,below:6pt,[\[#word("Hier Tabelle einfügen","Insert table here")\]])}
      }
      if source-only{
        set heading(outlined:false)
        show text:none
        show raw:none
        show quote:q=>q.body
        show line:none
        show heading:none
        show ref:none
        show math.equation:none
        show footnote.entry:none
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
        show list:none
        show enum:none
        show parbreak:none
        show pagebreak:none
        pdf.artifact(body)
      }else{body}
    }else{body}
  }
  let deferred(kind, artwork:false, first-sheet:false)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    for (i,r) in rows.enumerate(){
      if (kind==table or artwork) and (i>0 or first-sheet){pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[#strong[#if kind==image{r.supplement}else{word([Tabelle],[Table])} #r.n.] #if r.title!=none{r.title}])}
      if kind==table{if has(caption){table-body(align(center,caption))};table-body(r.body)}else if artwork{
        {
          set figure(supplement:r.supplement,numbering:_=>r.n,alt:if r.alt-values.filter(has).len()>0{r.alt-values.filter(has).join("; ")}else if has(r.title){number-text(r.title)}else{none})
          table-body(oni-figure(r.body,kind:image,caption:r.title))
        }
      }else{caption}
      if r.translated!=none{table-body(block(r.translated))}
      if r.note!=none{table-body(block(r.note))}
    }
  }
  let main-text()={if present("body"){s("body")};s("figures");s("tables")}
  if mode=="title"{title();title-declarations()}
  else if mode=="abstract"{abstracts(standalone:true)}
  else if mode=="tables"{capture(main-text(),source-only:true,tables:true,images:false);capture(appendix(),source-only:true,tables:true,images:false);deferred(table,artwork:true)}
  else if mode=="figures"{capture(main-text(),source-only:true,images:true);capture(appendix(),source-only:true,images:true);deferred(image,artwork:true)}
  else{
    if mode=="complete"{title();title-declarations();pagebreak(weak:true)}
    title()
    if named and mode!="complete"{
      identity()
      if present("acknowledgements") or present("funding") or present("author-note"){notice(word([Danksagung, Förderung und biografische Angaben sind auf dem gesonderten Titelblatt enthalten.],[Acknowledgments, funding and biographical details appear on the separate title page.]))}
    }
    abstracts()
    statistics()
    capture(main-text(),tables:true,images:true)
    capture(appendix(),tables:true,images:true)
    section(word("Anmerkungen","Notes"),"notes")
    if named and mode!="complete"{
      section(word("Interessenkonflikt","Conflict of interest"),"conflicts")
      section(word("Datenverfügbarkeit","Data availability"),"data-availability")
      section(word("KI-Erklärung","AI declaration"),"ai-declaration")
    }
    section(word("Ergänzende Materialien","Supporting information"),"supplement")
    refs()
    if mode=="complete"{deferred(table,artwork:true,first-sheet:true);deferred(image,artwork:true,first-sheet:true)}
    else{
      context if query(<submission-art>).any(m=>m.value.kind==table){notice(word([Tabellen werden in der gesonderten Tabellendatei ausgegeben.],[Tables are exported in the separate tables file.]))}
      context if query(<submission-art>).any(m=>m.value.kind==image){notice(word([Abbildungen werden in der gesonderten Abbildungsdatei ausgegeben.],[Figures are exported in the separate figures file.]))}
    }
  }
}
