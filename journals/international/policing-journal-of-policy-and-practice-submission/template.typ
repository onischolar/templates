#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(quote-inset:(left:.5in))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:25.6pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):h=>if h.numbering!=none{h}else{block(width:100%,above:25.6pt,below:15.6pt,sticky:true,upper(h.body))}
  show heading.where(level:2):set text(weight:"regular")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  show heading.where(level:6):set text(style:"italic")
  show quote.where(block:true):set par(leading:1.8pt,spacing:5pt)
  show quote.where(block:true):set quote(quotes:false)
  show quote.where(block:false):q=>[‘#q.body’]
  set math.equation(numbering:"(1)")
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,spacing:5pt)
  set figure(gap:5pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  let sect(label,k)=if available(k){heading(level:1,label);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:13.8pt,strong(meta.title))}
  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in authors{
      block(strong(a.name))
      if has(a.at("title",default:"")){block(a.title)}
      for u in a.at("affiliation_list",default:()).map(v=>v.at("name",default:"")).filter(has).dedup(){block(u)}
      for (lab,v) in (("Location",a.at("location",default:"")),("Email",a.at("email",default:"")),("Address",a.at("address",default:"")),("Phone",a.at("phone",default:"")),("ORCID",a.at("orcid",default:"")),("Present address",a.at("present_address",default:""))){if has(v){block([#lab: #v])}}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    sect("Author notes","author-note")
    sect("Acknowledgements","acknowledgements")
    sect("Funding","funding")
    sect("Competing interests","conflicts")
    sect("AI disclosure","ai-use")
  }
  let bio()={
    title()
    if named{
      for a in authors{
        block(strong(a.name))
        for u in a.at("affiliation_list",default:()).map(v=>v.at("name",default:"")).filter(has).dedup(){block(u)}
      }
      sect("Practitioner biography","practitioner-biography")
    }
    sect("Article overview","article-overview")
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true)
    heading(level:1)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let endnote-counter=counter("submission-endnote")
  set footnote.entry(separator:none)
  show footnote.entry:e=>context{if not query(<submission-endnote>).any(m=>m.value.origin==e.note.location()) and not query(<scu-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let endnotes()=context{
    let entries=query(<submission-endnote>).map(e=>e.value)
    if entries.len()>0 or available("notes"){
      pagebreak(weak:true)
      heading(level:1)[Endnotes]
      for e in entries{block(width:100%,[#metadata(none)#label("submission-endnote-"+str(e.index))#super(str(e.index)) #e.body])}
      if available("notes"){s("notes")}
    }
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture(body, source-only:false, tables:true, images:true)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let caption=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        let descriptions=graphic-alt(original).filter(v=>has(v) and v!=number-text(caption))
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},supplement:f.supplement,alt:if descriptions.len()>0{descriptions.join("; ")}else if has(f.at("alt",default:none)) and f.alt!=number-text(caption) and f.alt!="Figure"{f.alt}else{none}))<submission-art>])
        if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[\[Insert Table #n about here\]]))}
          else{block(width:100%,above:6pt,below:6pt,align(center,[Insert Figure #n about here]))}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,supplement:[Table],alt:none))<submission-art>]}
        #if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,[\[Insert table about here\]]))}
      ])
      if source-only{
        show text:none
        show raw:none
        show image:none
        set heading(bookmarked:false)
        show quote:q=>q.body
        show line:none
        show heading:none
        show ref:none
        set math.equation(alt:"Equation")
        show math.equation:none
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
        show list:none
        show enum:none
        show parbreak:none
        show pagebreak:none
        body
      }else{body}
    }else{body}
  }
  let table-body(body)=context{
    let owner=here()
    let tc=counter("scu-table-note")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let mark=numbering("a",tc.get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<scu-table-note>#super(mark)]
        }
      }
      body
    }
    context for e in query(<scu-table-note>).map(m=>m.value).filter(e=>e.owner==owner){
      block(width:100%,above:3pt,[#super(e.mark) #e.body])
    }
  }
  let deferred(kind,break-first:true)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    for (i,r) in rows.enumerate(){
      if break-first or i>0{pagebreak(weak:true)}
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      if kind==image{
        figure(r.body,kind:image,numbering:none,alt:if has(r.alt){r.alt}else if has(r.title){number-text(r.title)}else{"Figure"})
      }
      if r.n!=none{
        block(width:100%,above:4pt,below:3pt,sticky:true,strong([#r.supplement #r.n]))
        if r.title!=none{block(width:100%,below:4pt,sticky:true,emph(r.title))}
      }
      if kind==table{table-body(r.body)}
      else{block(width:100%,above:3pt,[Alt text: #if has(r.alt){r.alt}else{[Add an informative description of this figure.]}])}

      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }
  let appendix()=if available("appendix"){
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
  if mode=="title"{title();identity();return}
  if mode=="bio"{bio();return}
  if mode=="complete" and named{title();identity();pagebreak(weak:true)}
  title()
  if named and mode=="main"{
    for a in authors{block(a.name)}
  }
  sect("Abstract","abstract")
  if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join(", ")])}
  {
    show footnote:it=>context{
      endnote-counter.step()
      context{let i=endnote-counter.get().first();[#metadata((index:i,body:it.body,origin:it.location()))<submission-endnote>#link(label("submission-endnote-"+str(i)),super(str(i)))]}
    }
    capture({s("body");s("tables");s("figures");appendix()})
  }
  if named and mode=="main"{sect("Author notes","author-note");sect("Acknowledgements","acknowledgements");sect("Funding","funding");sect("Competing interests","conflicts");sect("AI disclosure","ai-use")}
  if not named{sect("AI disclosure","anonymous-ai-use")}
  endnotes()
  refs()
  deferred(table)
  deferred(image)
  if available("supplement"){pagebreak(weak:true);sect("Supplementary material","supplement")}
  if mode=="complete" and (available("practitioner-biography") or available("article-overview")){pagebreak(weak:true);bio()}
}
