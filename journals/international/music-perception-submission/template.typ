#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(quote-inset:(left:.5in))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let available(k)=has(s(k))
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let short=g("short_title")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,header:context{
    set text(size:12pt)
    grid(columns:(1fr,auto),align:(left,right),if has(short){upper(short)}else{[]},counter(page).display("1"))
  })
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=15.6pt
  set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set math.equation(numbering:"(1)")
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  set figure(gap:5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  let section(t,k)=if available(k){heading(t);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,align(center,strong(meta.title)))}
  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in authors{
      block(width:100%,align(center,a.name))
      for u in a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup(){block(width:100%,align(center,u))}
    }
  }
  set footnote.entry(separator:none)
  let notes-counter=counter("mp-endnote")
  show footnote.entry:e=>context{
    if not query(<mp-endnote>).any(m=>m.value.origin==e.note.location()) and not query(<scu-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<submission-source-footnote>).any(m=>m.value==e.note.location()){e}
  }
  let capture-notes(c)={
    show footnote:f=>context{
      notes-counter.step()
      context{let i=notes-counter.get().first();[#metadata((index:i,body:f.body,origin:f.location()))<mp-endnote>#link(label("mp-endnote-"+str(i)),super(str(i)))]}
    }
    c
  }
  let endnotes()=context{
    let entries=query(<mp-endnote>).map(e=>e.value)
    if entries.len()>0 or available("notes"){
      pagebreak(weak:true)
      set footnote.entry(separator:none)
      heading[Footnotes]
      for e in entries{block(width:100%,[#metadata(none)#label("mp-endnote-"+str(e.index))#super(str(e.index)) #e.body])}
      if available("notes"){s("notes")}
    }
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true)
    heading[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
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
  let captured(kind)=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
  let render-tables()=context {
    for r in captured(table){
      pagebreak(weak:true)
      set footnote.entry(separator:none)
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      if r.n!=none{block(width:100%,above:4pt,below:3pt,sticky:true,strong([#r.supplement #r.n]))}
      if r.title!=none{block(width:100%,below:5pt,sticky:true,emph(r.title))}
      table-body(r.body)
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }
  let render-captions()=context{
    let figs=captured(image)
    if figs.len()>0{
      pagebreak(weak:true)
      heading[Figure Captions]
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      for r in figs{
        if r.n!=none{block(width:100%,[#strong([#r.supplement #r.n.]) #if has(r.title){r.title}])}
        else if has(r.title){block(r.title)}
        block(width:100%,[Alt text: #if has(r.alt){r.alt}else{[Add an informative description of this figure.]}])
        if r.translated!=none{block(r.translated)}
        if r.note!=none{block(r.note)}
        if r.footnotes!=none{r.footnotes}
      }
    }
  }
  let render-figures()=context{
    for r in captured(image){
      pagebreak(weak:true)
      set footnote.entry(separator:none)
      if r.n!=none{block(width:100%,strong([#r.supplement #r.n]))}
      figure(r.body,kind:image,numbering:none,alt:if has(r.alt){r.alt}else if has(r.title){number-text(r.title)}else{"Figure"})
    }
  }
  let appendix()=if available("appendix"){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(supplement:[Appendix],numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())})
    show heading.where(level:1):h=>{
      for k in (image,table){counter(figure.where(kind:k)).update(0)}
      counter(math.equation).update(0)
      h
    }
    set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    let doc=s("appendix")
    let pieces=doc.at("children",default:(doc,))
    if not pieces.any(x=>x.func()==heading and x.at("depth",default:1)==1){heading[Additional material]}
    doc
  }
  let author-note()=if named{
    let corresponding=authors.filter(a=>a.at("corresponding",default:false))
    if corresponding.len()==0{let with-mail=authors.filter(a=>has(a.at("email",default:"")));if with-mail.len()>0{corresponding=(with-mail.first(),)}}
    if corresponding.len()>0 or ("author-note","acknowledgements","funding","competing-interests","data-availability","ai-use").any(available){
      pagebreak(weak:true)
      heading[Author Note]
      for a in corresponding{
        block([Correspondence: #a.name#if has(a.at("address",default:"")){[, #a.address]}#if has(a.at("email",default:"")){[, #a.email]}])
      }
      if has(g("correspondence_address")){block(g("correspondence_address"))}
      s("author-note")
      section("Acknowledgments","acknowledgements")
      section("Funding","funding")
      section("Competing Interests","competing-interests")
      section("Data Availability","data-availability")
      section("AI Use","ai-use")
    }
  }
  if mode=="title"{title();identity();return}
  if mode=="cover"{title();identity();if named{s("cover-letter")};return}
  if mode=="supplement"{title();heading[Supplementary Material];s("supplement");refs();return}
  if mode in ("figures","captions"){
    capture({s("body");s("tables");s("figures");appendix()},source-only:true)
    if mode=="captions"{render-captions()}else{render-figures()}
    return
  }
  title()
  identity()
  pagebreak(weak:true)
  {
    set par(first-line-indent:0pt)
    section("Abstract","abstract")
  }
  if meta.keywords_list.len()>0{block(width:100%,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  pagebreak(weak:true)
  title()
  capture-notes(capture({oni-run-in-headings(s("body"));s("tables");s("figures")}))
  if not named{
    section("Data Availability","anonymous-data-availability")
    section("AI Use","anonymous-ai-declaration")
  }
  refs()
  capture-notes(capture(appendix()))
  author-note()
  endnotes()
  render-tables()
  render-captions()
  render-figures()
  if mode=="complete"{
    section("Supplementary Material","supplement")
    if named{section("Cover Letter","cover-letter")}
  }else if available("supplement"){heading[Supplementary Material];[Supplementary material is provided separately.]}
}
