#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(if meta.is_blind and k in ("data-availability","ethics-statement","scientific-field-permission","competing-interests","ai-disclosure"){k+"-blind"}else{k},default:[])
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],(),[ ])
  let part=g("document_part",d:"main")
  let a=if meta.is_blind{()}else{meta.authors}
  let title=if has(meta.title){meta.title}else{[Manuscript]}
  set document(title:title,author:if part in ("main","preview","title-page","cover-letter"){a.map(x=>x.name)}else{()})
  let units(x)=x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=a.map(units).flatten().dedup(key:u=>u.name)
  let equal=a.filter(x=>x.at("equal_contribution",default:false))
  let marks(x)=(units(x).map(u=>str(orgs.position(v=>v.name==u.name)+1))+(if x in equal{("#",)}else{()})+(if x.at("corresponding",default:false){("*",)}else{()})).join(",")
  let sec(k,label,required:false)=if required or has(s(k)){heading(numbering:none,outlined:false,level:1,label);s(k)}
  let bib(label,size,lead)=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false,level:1,label)
    if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:12pt)}
    else{s("bib_manual")}
  }
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:right+bottom)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"en",hyphenate:false)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if g("line_numbers",d:false) and part in ("main","preview")
  show selector(raw).or(figure).or(footnote.entry):set par.line(numbering:none) if g("line_numbers",d:false) and part in ("main","preview")
  set heading(numbering:none)
  show heading.where(level:1):h=>block(width:100%,above:15.6pt,below:15.6pt,sticky:true,strong(upper(h.body)))
  show heading.where(level:2):set text(size:12pt,weight:"bold")
  show heading.where(level:3):h=>strong[#h.body: ]
  show heading.where(level:4):h=>strong(emph[#h.body: ])
  show heading.where(level:5).or(heading.where(level:6)):set text(size:12pt,style:"italic",weight:"bold")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show table:set text(size:12pt)
  show table.cell:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set table(stroke:(_,y)=>if y==0{(top:.9pt,bottom:.5pt)},align:top+left,inset:4pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt)
  let author-front()={
    block(width:100%,align(center,strong(title)))
    if has(g("running_title")){block(width:100%,[*Running Title:* #strong(g("running_title"))])}
    if not meta.is_blind{
      if a.len()>0{
        block(width:100%,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}]).join(", "))
        for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1))#u.name])}
        if equal.len()>0{block(width:100%,[\# These authors contributed equally to this work.])}
      }
      for x in a{
        if has(x.at("address",default:"")) and not units(x).any(u=>x.address in (u.name,u.at("name_en",default:""))){block(width:100%,[#x.name: #x.address])}
        if has(x.at("email",default:"")) or x.at("corresponding",default:false){block(width:100%,[#if x.at("corresponding",default:false){strong([Correspondence: ])}#x.name#if has(x.at("email",default:"")){[, #x.email]}])}
        if has(x.at("orcid",default:"")){block(width:100%,[#x.name — ORCID #x.orcid])}
        if has(x.at("present_address",default:"")){block(width:100%,[#x.name — Present address: #x.present_address])}
        if has(x.at("note",default:"")){block(width:100%,[#x.name — #x.note])}
      }
      if has(g("correspondence")){block(width:100%,[*Correspondence address:* #g("correspondence")])}
      if has(g("correspondence_phone")){block(width:100%,[*Phone:* #g("correspondence_phone")])}
      if has(g("correspondence_fax")){block(width:100%,[*Fax:* #g("correspondence_fax")])}
      s("contact-details")
      if has(s("funding")){block(width:100%,[*Funds:* #s("funding")])}
    }
  }
  let record-art(f)=context {
    let p=oni-parts(f)
    let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:data.body,title:data.title,note:data.note,translated:data.translated,footnotes:data.footnotes))<export-art>])
  }
  let raw-art(t)=pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])
  let source-art(content) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):record-art
    show table:raw-art
    show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
    show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
    show footnote.entry: _=>none
    content
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=str(counter("export-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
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
      table-body(p.body)
      if not p.above{v(6pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  let separate-art(kind, legends:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none{block(width:100%,above:6pt,caption)}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      x.footnotes
    }
  }
  let render-appendix() = context {
      let regular=here()
      if has(s("appendix")) {
        let ap=s("appendix")
        let pieces=if ap.has("children"){ap.children}else{(ap,)}
        let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
        for i in range(calc.max(1,starts.len())) {
          let letter=numbering("A",i+1)
          let start=if i==0{0}else{starts.at(i)}
          let stop=starts.at(i+1,default:pieces.len())
          counter(heading).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(figure.where(kind:image)).update(0)
          counter(math.equation).update(0)
          {
            set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
            show heading.where(level:1): h=>block(width:100%,above:15.6pt,below:15.6pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            show figure.where(kind:table): set figure(numbering:n=>numbering("A.1",i+1,n))
            show figure.where(kind:image): set figure(numbering:n=>numbering("A.1",i+1,n))
            set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(start,stop).join()
          }
        }
        for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)){context{c.update(c.at(regular))}}
      }
  }
  let ordered-body()={
    let b=s("body")
    let nodes=if has(b){b.fields().at("children",default:(b,))}else{()}
    let methods(h)=h.func()==heading and h.fields().at("depth",default:0)==1 and lower(number-text(h.body)) in ("methods","materials and methods","material and methods","experimental methods")
    let result(h)=h.func()==heading and h.fields().at("depth",default:0)==1 and lower(number-text(h.body)) in ("results","results and discussion","discussion","conclusion","conclusions")
    let pos=nodes.position(methods)
    let insert-at=nodes.position(result)
    if insert-at==none{insert-at=nodes.len()}
    let method-content()={
      s("methods")
      if has(s("ethics-statement")){block(width:100%,[*Ethical approval:* #s("ethics-statement")])}
    }
    for (i,node) in nodes.enumerate(){
      if pos==none and i==insert-at and (has(s("methods")) or has(s("ethics-statement"))){heading(level:1)[Materials and methods];method-content()}
      node
      if pos==i{method-content()}
    }
    if pos==none and insert-at==nodes.len() and (has(s("methods")) or has(s("ethics-statement"))){heading(level:1)[Materials and methods];method-content()}
  }
  let chinese-summary()=if has(g("title_zh")) or has(s("abstract-zh")) or has(s("chinese-author-details")) or has(g("keywords_zh")){
    pagebreak(weak:true)
    set text(font:zh-kai,lang:"zh",size:12pt)
    if has(g("title_zh")){block(width:100%,align(center,strong(g("title_zh"))))}
    if not meta.is_blind{s("chinese-author-details")}
    if has(s("abstract-zh")){block(width:100%,[*摘要：* #s("abstract-zh")])}
    if has(g("keywords_zh")){block(width:100%,[*关键词：* #g("keywords_zh")])}
  }
  if part in ("figures","tables","captions"){
    set page(numbering:none)
    set footnote.entry(separator:none)
    source-art(oni-run-in-headings(ordered-body(),levels:(3,4)))
    source-art(s("tables"))
    source-art(s("figures"))
    source-art(render-appendix())
    if part=="captions"{sec("figure-legends",[Figure captions])}
    separate-art(if part=="tables"{table}else{image},legends:part=="captions")
    return
  }
  let cover()=if not meta.is_blind{author-front();sec("cover-letter",[Cover letter])}
  if part=="cover-letter"{cover();return}
  if part=="title-page"{author-front();return}
  if part in ("main","preview"){
    author-front()
    pagebreak(weak:true)
    sec("abstract",[Abstract])
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.map(k=>if k==""{k}else{upper(k.first())+k.slice(k.first().len())}).join("; ")])}
    {
      show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
        record-art(f)
        let n=if f.numbering==none{[]}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        block(width:100%,above:6pt,below:6pt,emph([#f.supplement #n follows the references.]))
      }
      show table:t=>pdf.artifact([#raw-art(t)#block(above:6pt)[Unnumbered table follows the references.]])
      oni-run-in-headings(ordered-body(),levels:(3,4))
      render-appendix()
    }
    sec("nomenclatural-acts-registration",[Nomenclatural acts registration])
    sec("scientific-field-permission",[Scientific field survey permission information])
    sec("data-availability",[Data availability])
    if has(s("supplementary-statement")) or has(s("supplementary")){heading(numbering:none)[Supplementary data];s("supplementary-statement");if has(s("supplementary")){[Supplementary data are supplied separately.]}}
    sec("competing-interests",[Competing interests],required:true)
    if not meta.is_blind{sec("author-contributions",[Authors’ contributions],required:true);sec("acknowledgements",[Acknowledgements])}
    sec("ai-disclosure",[Declaration of AI assistance])
    bib([References],12pt,15.6pt)
    {
      show selector(figure.where(kind:image)).or(figure.where(kind:table)):record-art
      show table:raw-art
      s("tables");s("figures")
    }
    context if query(<export-art>).any(m=>m.value.kind==table){pagebreak(weak:true);heading(numbering:none)[Tables];separate-art(table)}
    context if query(<export-art>).any(m=>m.value.kind==image){pagebreak(weak:true);heading(numbering:none)[Figures];separate-art(image)}
    sec("figure-legends",[Additional figure captions])
    chinese-summary()
    if part=="main" and not meta.is_blind and has(s("cover-letter")){block(width:100%,emph([The cover letter is supplied separately.]))}
  }
  if part=="preview" and not meta.is_blind and has(s("cover-letter")){pagebreak(weak:true);cover()}
  if part=="supplement" or (part=="preview" and has(s("supplementary"))){
    if part=="preview"{pagebreak(weak:true)}
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    {set figure(numbering:"S1");set math.equation(numbering:"(S1)");sec("supplementary",[Supplementary material])}
    if part=="supplement"{bib([References],12pt,15.6pt)}
  }
}
