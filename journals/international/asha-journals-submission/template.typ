#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(if meta.is_blind and k in ("ethics-statement","consent","data-availability"){k+"-blind"}else{k},default:[])
  let has(x)=x not in (none,"",[],(),[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  set document(title:if has(meta.title){meta.title}else{"Manuscript"},author:authors.map(x=>x.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set par.line(numbering:"1",numbering-scope:"document") if mode=="main" and g("line_numbers",d:true)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:.85em,bottom-edge:-.15em,lang:"en",hyphenate:false)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:.5in)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"normal")
  show heading.where(level:5):set text(style:"italic")
  set figure(numbering:"1",gap:5pt)
  set figure.caption(position:top,separator:linebreak())
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure.caption:it=>block(width:100%,sticky:true,{strong([#it.supplement #context numbering(it.numbering,..it.counter.get())]);if it.body!=none{parbreak();emph(it.body)}})
  set table(stroke:(_,y)=>if y==0{(top:.75pt,bottom:.5pt)}else{none},inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt)
  let sec(k,label,allow:true)=if allow and has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let units(x)=x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=authors.map(units).flatten().dedup(key:u=>u.name)
  let marks(x)=units(x).map(u=>str(orgs.position(v=>v.name==u.name)+1)).join(",")
  let title()=if has(meta.title){align(center,block(width:100%,text(weight:"bold",meta.title)))}
  let author-info()={
    set par(first-line-indent:0pt)
    if authors.len()>0{
      align(center,block(width:100%,authors.map(x=>[#x.name#if has(marks(x)){super(marks(x))}]).join(", ")))
      for (i,u) in orgs.enumerate(){align(center,block([#super(str(i+1)) #u.name]))}
      for x in authors{
        if has(x.at("present_address",default:"")){block([#x.name — Present address: #x.present_address])}
        if has(x.at("note",default:"")){block([#x.name — #x.note])}
        if has(x.at("orcid",default:"")){block([#x.name — ORCID: #x.orcid])}
      }
      if authors.any(x=>x.at("equal_contribution",default:false)){block([Equal contribution: #authors.filter(x=>x.at("equal_contribution",default:false)).map(x=>x.name).join(", ")])}
      for x in authors.filter(x=>x.at("corresponding",default:false)){block([Corresponding author: #x.name#if has(x.at("email",default:"")){[, #x.email]}#if has(x.at("address",default:"")){[, #x.address]}])}
      if has(g("correspondence")){block([Correspondence: #g("correspondence")])}
    }
  }
  let titlepage()={title();author-info()}
  let abs()={
    let parts=(("abstract-purpose",[Purpose]),("abstract-method",[Method]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
    if has(s("abstract")) or parts.any(x=>has(s(x.first()))){
      set par(first-line-indent:0pt)
      heading(numbering:none)[Abstract]
      s("abstract")
      for (k,label) in parts{if has(s(k)){block(width:100%,[#strong(label): #s(k)])}}
    }
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let body()={
    let pieces=s("body").at("children",default:(s("body"),))
    let at=pieces.position(h=>h.func()==heading and h.depth==1 and h.body in ([Method],[Methods],[Materials and Methods]))
    let cut=if at==none{pieces.len()}else{range(at+1,pieces.len()).find(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)}
    let split=if cut==none{pieces.len()}else{cut}
    pieces.slice(0,split).join()
    if has(s("ethics-statement")){block([#strong[Ethics approval:] #s("ethics-statement")])}
    if has(s("consent")){block([#strong[Consent:] #s("consent")])}
    pieces.slice(split).join()
  }
  let ack()=if named and (has(s("acknowledgements")) or has(s("funding"))){
    heading(numbering:none)[Acknowledgments]
    if has(s("acknowledgements")){s("acknowledgements");parbreak()}
    if has(s("funding")){s("funding");parbreak()}
  }
  let disclosures()={
    sec("author-contributions",[Author contributions],allow:named)
    sec("financial-disclosure",[Financial disclosures],allow:named)
    sec("nonfinancial-disclosure",[Nonfinancial disclosures],allow:named)
  }
  let bib()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    render-bib(if has(s("bibliography")){s("bibliography")}else{s("bib_manual")},size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)
  }
  let supp()={sec("supplement-description",[Supplemental material descriptions]);sec("supplementary",[Supplemental material])}
  let source-art(content, main:false, tables:true) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      if f.kind==table and not tables{f;return}
      let p=oni-parts(f)
      {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption!=none{f.caption.body}else{none}}else{p.title},note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{[]}else{p.footnotes}))<export-art>])
        if main{block(width:100%,above:6pt,below:6pt,if n==none{[An item is supplied separately.]}else{[#f.supplement #n is supplied separately.]})}
      }
    }
    show table:t=>if not tables{t}else{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>#if main{block(above:6pt,below:6pt,[An unnumbered table is supplied separately.])}])}
    if main{content}else{
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      content
    }
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let sym(n)=numbering("a",n)
  let table-body(body,after:[])=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=sym(counter("export-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    after
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body,after:{if not p.above{v(6pt,weak:true);p.captions};if p.note!=none{block(width:100%,above:4pt,[#emph[Note.] #p.note])}})
    }else{table-body(oni-figure-layout(p))}
  })
  let separate-art(kind, legends:false, items: none)=context {
    let items=if items==none{query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)}else{items}
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{block(width:100%,{if x.n!=none{block(strong([#x.supplement #x.n]))};if x.title!=none{block(emph(x.title))}})}
      if not legends and i>0{pagebreak(weak:true)}
      let captions={if caption!=none{block(width:100%,above:6pt,caption)};if x.translated!=none{block(x.translated)}}
      if not legends and kind==table{
        if caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
        if x.translated!=none{block(width:100%,below:4pt,x.translated)}
        table-body(x.body,after:if x.note!=none{block([#emph[Note.] #x.note])}else{[]})
      }else if legends{
        captions
        if x.note!=none{block(x.note)}
      }else{
        if caption!=none{caption}
        if x.translated!=none{block(x.translated)}
        table-body(align(center,x.body),after:if x.note!=none{block([#emph[Note.] #x.note])}else{[]})
      }
      x.footnotes
    }
  }
  if mode in ("figures","tables","captions"){
    set page(numbering:none)
    set footnote.entry(separator:none)
    source-art(body())
    source-art(s("tables"))
    source-art(s("figures"))
    source-art(s("appendix"))
    if mode=="captions"{sec("figure-legends",[Figure captions])}
    separate-art(if mode=="tables"{table}else{image},legends:mode=="captions")
    return
  }
  if mode=="title-page"{titlepage();return}
  if mode=="cover"{titlepage();sec("cover-letter",[Cover letter],allow:named);ack();disclosures();return}
  if mode=="response"{sec("reviewer-response",[Response to reviewers],allow:named);return}
  if mode=="disclosures"{if named{titlepage();disclosures()};return}
  if mode=="supplement"{supp();return}
  titlepage()
  let summary=has(s("abstract")) or ("abstract-purpose","abstract-method","abstract-results","abstract-conclusions").any(k=>has(s(k))) or meta.keywords_list.len()>0
  let content=has(s("body")) or has(s("tables")) or has(s("figures")) or has(s("appendix"))
  if summary{if has(meta.title) or authors.len()>0{pagebreak(weak:true)};abs()}
  if content and (summary or authors.len()>0 or not named){pagebreak(weak:true)}
  if content and (summary or authors.len()>0 or not named){title()}
  source-art(body(),main:true)
  source-art(s("tables"),main:true)
  source-art(s("figures"),main:true)
  ack()
  if mode=="complete"{disclosures()}
  else if named and ("author-contributions","financial-disclosure","nonfinancial-disclosure").any(k=>has(s(k))){block([Author contribution and disclosure information is supplied separately.])}
  sec("data-availability",[Data Availability Statement])
  if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);bib()}
  if mode=="complete"{
    context if query(<export-art>).any(x=>x.value.kind==table){pagebreak(weak:true);separate-art(table)}
    context if query(<export-art>).any(x=>x.value.kind==image){pagebreak(weak:true);separate-art(image)}
  }
  if has(s("appendix")){pagebreak(weak:true);heading(numbering:none)[Appendix];if mode=="main"{source-art(s("appendix"),main:true)}else{s("appendix")}}
  sec("supplement-description",[Supplemental material descriptions])
  if mode=="main"{
    if has(s("supplementary")){block([Supplemental material is supplied separately.])}
    context if has(s("figure-legends")) or query(<export-art>).any(x=>x.value.kind==image){pagebreak(weak:true);heading(numbering:none)[Figure captions];s("figure-legends");separate-art(image,legends:true)}
  }else{
    sec("figure-legends",[Additional figure caption information])
    sec("supplementary",[Supplemental material])
    sec("cover-letter",[Cover letter],allow:named)
    sec("reviewer-response",[Response to reviewers],allow:named)
  }
}
