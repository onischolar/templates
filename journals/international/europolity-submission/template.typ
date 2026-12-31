#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta: (:), slots: (:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=meta.at("document_part",default:"main")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:2.5cm)
  set text(font:("Book Antiqua",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  let lead=8.7pt
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:true)
  set heading(numbering:"1.1.")
  show heading:set align(left)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:36pt,below:12pt,sticky:true)
  show heading.where(level:1):set text(weight:"bold",size:14pt)
  show heading.where(level:1):h=>block(width:100%,above:36pt,below:12pt,sticky:true,if h.numbering==none{upper(h.body)}else{context [#counter(heading).display(h.numbering) #upper(h.body)]})
  show heading.where(level:2):set text(weight:"regular",size:12pt)
  show heading.where(level:3):set text(weight:"regular",size:12pt,style:"italic")
  show heading.where(level:4):set text(weight:"regular",size:11pt)
  show heading.where(level:5):set text(weight:"regular",size:11pt,style:"italic")
  set math.equation(numbering:"(1)")
  set table(inset:4pt,align:left+top)
  show table.cell:set text(font:("Times New Roman",)+latin-serif,size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:7.25pt,spacing:7.25pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  let caption(p)=block(width:100%,above:12pt,below:10pt,sticky:true,align(center,text(size:10pt)[#p.number. #p.title #if has(p.translated){linebreak();p.translated}]))
  show: oni-figures.with(layout:p=>{
    if p.kind==table or p.kind==image{
      if p.kind==table{
        p.words
        caption(p)
        align(center,p.body)
      }else{
        v(12pt,weak:true)
        align(center,p.body)
        caption(p)
      }
      block(width:100%,above:4pt,below:12pt,align(center,text(size:10pt,style:"italic")[
        #if has(p.note) and number-text(p.note).starts-with("Source:"){p.note}else{[Source: #if has(p.note){p.note}]}
      ]))
      p.footnotes
    }else{oni-figure-layout(p)}
  })
  let title()=if has(meta.title){block(width:100%,below:28pt,align(center,text(size:14pt,weight:"bold",upper(meta.title))))}
  let identity()=if named{
    set text(size:10pt)
    set par(first-line-indent:0pt,leading:7.25pt,spacing:7.25pt,justify:false)
    for a in authors{
      block(width:100%,align(center,strong(a.name)))
      for u in a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup(){block(width:100%,align(center,u))}
      if has(a.at("location",default:"")){block(width:100%,align(center,a.location))}
      if has(a.at("email",default:"")){block(width:100%,align(center,emph(a.email)))}
    }
    if present("contact-details"){block(width:100%,align(center,s("contact-details")))}
  }
  let front()={
    set text(size:10pt)
    set par(first-line-indent:0pt,leading:7.25pt,spacing:7.25pt,justify:true)
    if present("abstract"){block(width:100%,sticky:true,strong[Abstract]);s("abstract")}
    if meta.keywords_list.len()>0{
      block(width:100%,above:10pt,sticky:true,strong[Keywords])
      meta.keywords_list.sorted(key:k=>lower(k)).join("; ")
    }
  }
  let sec(l,k)=if present(k){heading(numbering:none,l);s(k)}
  let endnote-counter=counter("europolity-endnote")
  set footnote.entry(separator:none)
  show footnote.entry:e=>context{if not query(<europolity-note>).any(m=>m.value.origin==e.note.location()){e}}
  let endnotes()=context{
    let rows=query(<europolity-note>).map(m=>m.value)
    if rows.len()>0 or present("notes"){
      heading(numbering:none)[Notes]
      set text(size:10pt)
      set par(first-line-indent:0pt,leading:7.25pt,spacing:7.25pt,justify:true)
      for e in rows{block(width:100%,[#metadata(none)#label("europolity-note-"+str(e.index)) #e.index. #e.body])}
      if present("notes"){s("notes")}
    }
  }
  let appendix()=if present("appendix"){
    set heading(numbering:"A.1.",supplement:[Appendix])
    counter(heading).update(0)
    let material=s("appendix")
    let pieces=if material.has("children"){material.children}else{(material,)}
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1)
      if i==0 and starts.len()>0{pieces.slice(0,starts.first()).join()}
      if starts.len()>0{
        let h=pieces.at(starts.at(i))
        let new=heading(level:1,numbering:_=>[Appendix #letter. ],supplement:[Appendix],h.body)
        let lab=h.at("label",default:none)
        if lab==none{new}else{[#new#lab]}
      }else{heading(level:1,numbering:_=>[Appendix #letter],supplement:[Appendix],[])}
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>[#letter#n])
        set math.equation(numbering:n=>[(#letter#n)])
        let body=if starts.len()>0{pieces.slice(starts.at(i)+1,starts.at(i+1,default:pieces.len())).join()}else{material}
        body
      }
    }
  }
  if mode=="proposal"{
    set text(font:("Times New Roman",)+latin-serif,size:12pt)
    set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
    if named{
      for a in authors{
        block(a.name)
        for u in a.at("affiliation_list",default:()).map(v=>v.at("name",default:"")).filter(has).dedup(){block(u)}
        if has(a.at("email",default:"")){block(a.email)}
      }
    }
    block(meta.title)
    if present("abstract"){s("abstract")}
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.sorted(key:k=>lower(k)).join("; ")])}
    return
  }
  title()
  if named and authors.len()>0{identity();v(30pt)}
  front()
  {
    show footnote:f=>context{
      endnote-counter.step()
      context{let i=endnote-counter.get().first();[#metadata((index:i,body:f.body,origin:f.location()))<europolity-note>#link(label("europolity-note-"+str(i)),super(str(i)))]}
    }
    s("body")
    s("figures")
    s("tables")
    appendix()
  }
  endnotes()
  {
    set text(size:10pt)
    set par(first-line-indent:0pt,leading:7.25pt,spacing:7.25pt,justify:true)
    if named{
      sec("Acknowledgement","acknowledgements")
      sec("Funding","funding")
      sec("Conflict of interests","conflicts")
      sec("Author biography","biography")
      sec("Author note","author-note")
    }
    if named{sec("AI disclosure","ai-declaration")}else{sec("AI disclosure","ai-declaration-blind")}
    if present("bib_manual") or slots.bib_entries.len()>0{
      heading(numbering:none)[References]
      if present("bib_manual"){s("bib_manual")}
      oni-bib-default(mode:"hanging",entries:slots.bib_entries.map(e=>e+(label:[•],)),hanging-indent:.5in,leading:7.25pt,entry-spacing:7.25pt)
    }
    sec("Supplementary material","supplement")
  }
}
