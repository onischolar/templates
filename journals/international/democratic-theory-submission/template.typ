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
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:12pt,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:.5in,all:true),justify:false)
  set heading(numbering:none)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading:set block(above:19pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(size:12pt,weight:"bold",style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set table(inset:4pt,align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  let pair(l,v)=if has(v){block(width:100%,{set par(first-line-indent:0pt);[#strong(l): #v]})}
  let field(l,v)=if has(v){heading(numbering:none,l);v;parbreak()}
  let title()={
    set par(first-line-indent:0pt)
    block(width:100%,sticky:true,below:12pt,text(size:12pt,weight:"bold",top-edge:1em,meta.title))
    if has(g("article_type")){block(g("article_type"))}
    if named and authors.len()>0{
      block(width:100%,authors.map(a=>{
        let mark=units(a).map(u=>numbering("a",orgs.position(v=>v==u)+1)).join(",")
        [#a.name#if has(mark){super(mark)}#if a.at("corresponding",default:false){super("*")}]
      }).join(", "))
      for (i,u) in orgs.enumerate(){block([#super(numbering("a",i+1)) #u])}
      let ca=authors.filter(a=>a.at("corresponding",default:false))
      if ca.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));ca=e.slice(0,calc.min(1,e.len()))}
      for a in authors{
        if has(a.at("email",default:"")){pair(if a in ca{[Corresponding author]}else{[Email]},[#a.name — #a.email])}
        if has(a.at("present_address",default:"")){pair([Present address],[#a.name — #a.present_address])}
        if has(a.at("address",default:"")) and not units(a).any(u=>u==a.address){pair([Address],[#a.name — #a.address])}
        if has(a.at("orcid",default:"")){pair([ORCID],[#a.name — #a.orcid])}
      }
      if has(s("acknowledgements")){heading(numbering:none)[Acknowledgments];s("acknowledgements")}
      field([Author biographies],s("author-biography"))
      field([AI use disclosure],s("ai-use"))
      s("author-note")
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:18pt)}
    else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context block(width:100%,sticky:true,[Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body])
    let a=s("appendix")
    if not a.at("children",default:(a,)).any(x=>x.func()==heading and x.depth==1){heading[Additional material]}
    a
  }
  let capture(content,source-only:false,images-only:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
      if images-only and f.kind==table{f;return}
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let item=if p==none{(kind:f.kind,n:n,supplement:f.supplement,body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:())}
      else{(kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes)}
      pdf.artifact([#metadata(item)<dt-art>])
      if not source-only{block(width:100%,above:6pt,below:6pt,[Insert #item.supplement #item.n here (supplied separately).])}
    }
    show table:t=>{
      if images-only{t;return}
      pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:()))<dt-art>])
      if not source-only{block[Insert table here (supplied separately).]}
    }
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<dt-source-note>])}
      content
    }else{content}
  }
  show footnote.entry:e=>context if not query(<dt-note>).any(m=>m.value.loc==e.note.location()) and not query(<dt-inline-note>).any(m=>m.value==e.note.location()) and (mode not in ("figures","tables","captions") or not query(<dt-source-note>).any(m=>m.value==e.note.location())){e}
  let note-symbol(n)=numbering("a",n)
  let table-body(content)=context{
    let start=here()
    counter("dt-local-note").update(0)
    {
      show footnote:f=>{
        counter("dt-local-note").step()
        context{
          let k=note-symbol(counter("dt-local-note").get().first())
          [#super(k)#metadata((mark:k,loc:f.location(),body:f.body))<dt-note>]
        }
      }
      content
    }
    context{
      let notes=query(selector(<dt-note>).after(start).before(here()))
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
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<dt-inline-note>]);[ (#f.body)]}
    content
  }
  let export-art(kind:none,legends:false)=context{
    let items=query(<dt-art>).map(x=>x.value).filter(x=>kind==none or x.kind==kind)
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
  let body(include-appendix:false)={
    let doc=s("body")
    let items=if has(doc){doc.at("children",default:(doc,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and lower(number-text(x.body)) in ("methods","method","materials and methods","methodology"))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    if stop!=none{oni-run-in-headings(items.slice(0,stop).join());field([AI disclosure],safe("ai-declaration"));oni-run-in-headings(items.slice(stop).join())}else{oni-run-in-headings(doc);if has(safe("ai-declaration")){field([AI disclosure],safe("ai-declaration"))}}
    s("tables");s("figures");if include-appendix and has(s("appendix")){appendix()}
  }
  let endnote-counter=counter("dt-endnote")
  set footnote.entry(separator:none)
  show footnote.entry:e=>context if not query(<dt-body-note>).any(m=>m.value.loc==e.note.location()){e}
  let prose-notes(content)={
    show footnote:f=>context{
      endnote-counter.step()
      context{let n=endnote-counter.get().first();[#metadata((n:n,loc:f.location(),body:f.body))<dt-body-note>#link(label("dt-note-"+str(n)),super(str(n)))]}
    }
    content
  }
  let endnotes(include-slot:true)=context{
    let entries=query(<dt-body-note>).map(e=>e.value)
    if entries.len()>0 or (include-slot and has(s("notes"))){
      heading(numbering:none)[Notes]
      for e in entries{block(width:100%,[#metadata(none)#label("dt-note-"+str(e.n))#super(str(e.n)) #e.body])}
      if include-slot and has(s("notes")){s("notes")}
    }
  }
  if mode in ("figures","tables","captions"){
    set footnote.entry(separator:none)
    capture(body(),source-only:true)
    export-art(kind:if mode in ("figures","captions"){image}else if mode=="tables"{table}else{none},legends:mode=="captions")
    if mode=="captions"{s("figure-legends")}
    return
  }
  if mode=="cover"{title();if named{field([Cover letter],s("cover-letter"))};return}
  let declarations(extra-data:false)={
    field([Financial Support],safe("funding"))
    field([Competing interests],safe("competing-interests"))
    field([Ethics approval],safe("ethics"))
    field([Consent],safe("consent"))
    field([Permission],safe("permission"))
    field([Author contributions],safe("author-contributions"))
    field([Materials availability],safe("materials-availability"))
    field([Code availability],safe("code-availability"))
    if extra-data{field([Data availability],safe("data-availability"))}
  }
  if mode=="declarations"{title();declarations(extra-data:true);return}
  if mode=="title"{title();declarations(extra-data:true);return}
  if mode=="appendix"{prose-notes(appendix());endnotes(include-slot:false);refs();return}
  let supplement()={
    block(width:100%,sticky:true,below:8pt,text(size:12pt,weight:"bold",meta.title))
    block([Democratic Theory])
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
  if named{declarations()}
  if named and authors.len()>0{pagebreak(weak:true);block(width:100%,below:12pt,strong(meta.title))}
  counter(footnote).update(0)
  field([Abstract],s("abstract"))
  if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join(", "))}
  if mode=="complete"{prose-notes(body(include-appendix:true))}else{prose-notes(capture(body()))}
  if not named{declarations();field([AI use disclosure],safe("ai-use"))}
  field([Data availability],safe("data-availability"))
  endnotes()
  refs()
  if mode!="complete"{
    if has(s("appendix")){block[Appendices are supplied in the separate appendix file.]}
  }
  field([Additional figure legends],s("figure-legends"))
  field([Online Resource captions],s("supplementary-caption"))
  if mode=="complete"{
    if has(s("supplementary")){pagebreak(weak:true);supplement()}
    if named and has(s("cover-letter")){pagebreak(weak:true);field([Cover letter],s("cover-letter"))}
  }else{
    if has(s("supplementary")){block[Supporting information is supplied separately.]}
    if named and has(s("cover-letter")){block[Cover letter is supplied separately.]}
  }
}
