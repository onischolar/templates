#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=g("document_part",d:"initial")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:12pt,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:4pt,spacing:4pt)
  show quote.where(block:true):set quote(quotes:false)
  show quote.where(block:true):set text(size:11pt)
  show selector(heading.where(level:4)).or(heading.where(level:5),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,weight:"bold",style:"italic")
  show heading.where(level:3):set text(style:"normal",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set table(inset:4pt,align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  let pair(l,v)=if has(v){block(width:100%,[#strong(l): #v])}
  let field(l,v)=if has(v){heading(numbering:none,l);v;parbreak()}
  let title()={
    block(width:100%,sticky:true,below:15.6pt,align(center,text(size:14pt,weight:"bold",meta.title)))
    if named and authors.len()>0{
      let ca=authors.filter(a=>a.at("corresponding",default:false))
      if ca.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));ca=e.slice(0,calc.min(1,e.len()))}
      block(width:100%,sticky:true,align(center,authors.map(a=>[#a.name#if a in ca and has(a.at("email",default:"")){footnote(numbering:n=>"*",[Corresponding author. Email: #a.email])}]).join(", ",last:" and ")))
      if orgs.len()>0{block(width:100%,below:12pt,align(center,emph(orgs.join("; "))))}
    }
  }
  let author-end()=if named{
    if authors.len()>0 or has(s("author-bios")){heading(numbering:none)[Notes on contributors]}
    for a in authors{
      block(width:100%,sticky:true,strong(a.name))
      if units(a).len()>0{block(units(a).join("; "))}
      if has(a.at("address",default:"")){block(a.address)}
      if has(a.at("email",default:"")){block(a.email)}
      if has(a.at("phone",default:"")){pair([Phone],a.phone)}
      if has(a.at("orcid",default:"")){pair([ORCID],a.orcid)}
      if has(a.at("bio",default:"")){block(a.bio)}
    }
    s("author-bios")
    s("author-note")
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References proof]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:18pt)}
    else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    set math.equation(numbering:n=>numbering("(A1)",calc.max(1,counter(heading).get().first(default:0)),n))
    show heading.where(level:1):h=>{counter(math.equation).update(0);context block(width:100%,sticky:true,[Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body])}
    let a=s("appendix")
    if not a.at("children",default:(a,)).any(x=>x.func()==heading and x.depth==1){heading[Additional material]}
    a
  }
  let capture(content,source-only:false,images-only:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
      if images-only and f.kind==table{f;return}
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let item=if p==none{(kind:f.kind,n:n,supplement:f.supplement,body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:none)}
      else{(kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes)}
      pdf.artifact([#metadata(item)<sajia-art>])
      if not source-only{block(width:100%,above:6pt,below:6pt,if f.kind==table{[#item.supplement #item.n near here]}else{[#item.supplement #item.n and its caption are supplied separately.]})}
    }
    show table:t=>{
      if images-only{t;return}
      pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:none))<sajia-art>])
      if not source-only{block[Uncaptioned table is supplied separately.]}
    }
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<sajia-source-note>])}
      content
    }else{content}
  }
  let nc=counter("sajia-endnote")
  show footnote.entry:e=>context if not query(<sajia-endnote>).any(m=>m.value.origin==e.note.location()) and not query(<sajia-note>).any(m=>m.value.loc==e.note.location()) and not query(<sajia-inline-note>).any(m=>m.value==e.note.location()) and (mode not in ("figures","tables","captions") or not query(<sajia-source-note>).any(m=>m.value==e.note.location())){e}
  let note-symbol(n)=numbering("a",n)
  let table-body(content)=context{
    let start=here()
    counter("sajia-local-note").update(0)
    {
      show footnote:f=>{
        counter("sajia-local-note").step()
        context{
          let k=note-symbol(counter("sajia-local-note").get().first())
          [#super(k)#metadata((mark:k,loc:f.location(),body:f.body))<sajia-note>]
        }
      }
      content
    }
    context{
      let notes=query(selector(<sajia-note>).after(start).before(here()))
      for m in notes{block(width:100%,above:3pt,[#super(m.value.mark) #m.value.body])}
      if notes.len()>0{counter(footnote).update(n=>n - notes.len())}
    }
  }
  show:oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{if p.number!=none{block(width:100%,sticky:true,[#strong(p.number) #p.title]);if p.translated!=none{p.translated}}else{p.captions};v(5pt,weak:true)}
      table-body(p.body)
      if not p.above{v(5pt,weak:true);if p.number!=none{block(width:100%,[#strong(p.number) #p.title])}else{p.captions}}
      if p.note!=none{block(width:100%,above:3pt,p.note)}
    }else if p.kind==image{p.words;p.body;v(5pt,weak:true);if p.number!=none{block(width:100%,[#strong(p.number) #p.title])}else{p.captions};if p.translated!=none{p.translated};if p.note!=none{p.note};p.footnotes}else{oni-figure-layout(p)}
  })
  let inline-notes(content)={
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<sajia-inline-note>]);[ (#f.body)]}
    content
  }
  let notes-flow(content)={
    show footnote:f=>context{
      nc.step()
      context{let n=nc.get().first();[#metadata((n:n,body:f.body,origin:f.location()))<sajia-endnote>#link(label("sajia-endnote-"+str(n)),super(str(n)))]}
    }
    content
  }
  let endnotes()=context{
    let entries=query(<sajia-endnote>).map(x=>x.value)
    if entries.len()>0 or has(s("endnotes")) or has(s("notes")){
      heading(numbering:none)[Notes]
      set text(size:12pt)
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      for e in entries{block(width:100%,[#metadata(none)#label("sajia-endnote-"+str(e.n))#str(e.n). #e.body])}
      s("endnotes")
      s("notes")
    }
  }
  let export-art(kind:none,legends:false)=context{
    let items=query(<sajia-art>).map(x=>x.value).filter(x=>kind==none or x.kind==kind)
    for (i,p) in items.enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      if not legends and p.kind==table and has(p.title){block(width:100%,sticky:true,[#strong([#p.supplement #p.n]) #p.title])}
      if not legends{if p.kind==table{table-body(p.body)}else{align(center,p.body)}}
      if (legends or p.kind==image) and has(p.title){block(width:100%,above:5pt,[#strong([#p.supplement #p.n]) #p.title])}
      if has(p.translated){block(p.translated)}
      if has(p.note){block(p.note)}
      if not legends and p.kind!=table{p.footnotes}
    }
  }
  let body()={
    let doc=s("body")
    let items=if has(doc){doc.at("children",default:(doc,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and lower(number-text(x.body)) in ("methods","method","materials and methods","methodology"))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    if stop!=none{oni-run-in-headings(items.slice(0,stop).join());field([AI disclosure],safe("ai-declaration"));oni-run-in-headings(items.slice(stop).join())}else{oni-run-in-headings(doc);if has(safe("ai-declaration")){field([AI disclosure],safe("ai-declaration"))}}
    s("tables");s("figures");if has(s("appendix")){appendix()}
  }
  if mode in ("figures","tables","captions"){
    set footnote.entry(separator:none)
    capture(body(),source-only:true)
    export-art(kind:if mode=="figures"{image}else if mode=="tables"{table}else{none},legends:mode=="captions")
    if mode=="captions"{s("figure-legends")}
    return
  }
  if mode=="cover"{title();if named{field([Cover letter],s("cover-letter"))};return}
  if mode=="references"{refs();return}
  let abstract-fields()=block(width:100%,inset:(left:18pt,right:18pt),{
    set text(size:11pt,top-edge:11pt)
    set par(leading:14.3pt,spacing:14.3pt,first-line-indent:0pt)
    if has(s("abstract")){[#strong[Abstract] #inline-notes(s("abstract"))];parbreak()}
    if meta.keywords_list.len()>0{[#strong[Keywords:] #meta.keywords_list.join("; ")]}
  })
  if mode=="title"{title();abstract-fields();return}
  if mode=="appendix"{appendix();refs();return}
  let supplement()={
    block(width:100%,sticky:true,below:8pt,text(size:14pt,style:"italic",meta.title))
    block([South African Journal of International Affairs])
    if named and authors.len()>0{
      block(authors.map(a=>a.name).join(", "))
      let ca=authors.filter(a=>a.at("corresponding",default:false))
      if ca.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));ca=e.slice(0,calc.min(1,e.len()))}
      for a in ca{pair([Corresponding author],[#a.name — #units(a).join(", ") #if has(a.at("email",default:"")){a.email}])}
    }
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    field([Supporting information],s("supplementary"))
  }
  if mode=="supplement"{supplement();refs();return}
  title()
  counter(footnote).update(0)
  abstract-fields()
  if mode=="separate-artwork"{notes-flow(capture(body()))}else{notes-flow(body())}
  notes-flow({
    for (k,l) in (("competing-interests",[Competing interests]),("author-contributions",[Author contributions]),("data-availability",[Data availability])){field(l,safe(k))}
    if named{field([Funding],s("funding"));field([Acknowledgements],s("acknowledgements"))}
    author-end()
  })
  endnotes()
  if mode=="separate-artwork"{context{if query(<sajia-art>).len()>0{block[Figures and tables are supplied as separate files.]}}}
  if mode=="complete"{field([Additional figure captions],s("figure-legends"));refs()}
  else if has(s("bib_manual")){field([Manually entered references],s("bib_manual"))}
  if mode=="complete"{
    set par.line(numbering:none)
    if has(s("supplementary")){pagebreak(weak:true);supplement()}
    if named and has(s("cover-letter")){pagebreak(weak:true);field([Cover letter],s("cover-letter"))}
  }else{
    if has(s("supplementary")){block[Supporting information is supplied separately.]}
    if named and has(s("cover-letter")){block[Cover letter is supplied separately.]}
  }
}
