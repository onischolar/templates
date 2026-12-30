#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(if meta.is_blind and k in ("funding","declarations","ai-writing","ai-methods"){k+"-blind"}else{k},default:[])
  let has(x)=x not in (none,"",[],(),[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"manuscript")
  let accepted=g("stage",d:"initial")=="accepted"
  set document(title:if has(meta.title){meta.title}else{"Manuscript"},author:authors.map(x=>x.name))
  set page(paper:"us-letter",margin:(top:4cm,bottom:4cm,left:3cm,right:2.5cm),numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:.85em,bottom-edge:-.15em,lang:"en",hyphenate:false)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:.5in)
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,it))
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set table(stroke:(_,y)=>if y==0{(top:.75pt,bottom:.5pt)}else{none},inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show selector(figure.where(kind:"theorem")).or(figure.where(kind:"lemma")).or(figure.where(kind:"proposition")).or(figure.where(kind:"proof")).or(figure.where(kind:"corollary")):set block(inset:(x:2em))
  let title()=if has(meta.title){block(width:100%,text(size:12pt,weight:"bold",meta.title))}
  let sec(k,label,allow:true)=if allow and has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let orgs=authors.map(x=>x.at("affiliation_list",default:()).map(u=>u.name)).flatten().dedup().filter(has)
  let author-info()=if named and authors.len()>0{
    block(width:100%,authors.map(x=>[#x.name#if x.at("affiliation_list",default:()).any(u=>has(u.name)){super(x.affiliation_list.filter(u=>has(u.name)).map(u=>str(orgs.position(v=>v==u.name)+1)).join(","))}]).join(", "))
    for (i,u) in orgs.enumerate(){block([#super(str(i+1)) #u])}
    for x in authors{
      if has(x.at("email",default:"")){block([#x.name — #x.email])}
      if has(x.at("orcid",default:"")){block([#x.name — ORCID: #x.orcid])}
      if has(x.at("present_address",default:"")){block([#x.name — Present address: #x.present_address])}
      if has(x.at("note",default:"")){block([#x.name — #x.note])}
    }
    if authors.any(x=>x.at("equal_contribution",default:false)){block([Equal contribution: #authors.filter(x=>x.at("equal_contribution",default:false)).map(x=>x.name).join(", ")])}
  }
  let abs()={
    if has(s("abstract")){heading(numbering:none)[Abstract];{set par(first-line-indent:0pt);s("abstract")};parbreak()}
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let body()={
    let pieces=s("body").at("children",default:(s("body"),))
    let at=pieces.position(h=>h.func()==heading and h.depth==1 and h.body in ([Method],[Methods],[Methodology],[Materials and Methods]))
    let cut=if at==none{pieces.len()}else{range(at+1,pieces.len()).find(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)}
    let split=if cut==none{pieces.len()}else{cut}
    pieces.slice(0,split).join()
    if has(s("ai-methods")){block([#strong[AI use in methodology:] #s("ai-methods")])}
    pieces.slice(split).join()
  }
  let declarations()={
    sec("acknowledgements",[Acknowledgments],allow:named)
    if has(s("funding")) or (named and g("funding_status")=="none"){heading(numbering:none)[Funding Statement];if has(s("funding")){s("funding")}else{[None to declare.]};parbreak()}
    if has(s("declarations")) or (named and g("declaration_status")=="none"){heading(numbering:none)[Declarations];if has(s("declarations")){s("declarations")}else{[None to declare.]};parbreak()}
    sec("ai-writing",[AI use in writing])
  }
  let bib()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    render-bib(if has(s("bibliography")){s("bibliography")}else{s("bib_manual")},size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)
  }
  let appendix()=if has(s("appendix")){
    let pieces=s("appendix").at("children",default:(s("appendix"),))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      pagebreak(weak:true)
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=cuts.at(i+1,default:pieces.len())
      {
        set heading(numbering:none)
        show heading.where(level:1):h=>block(strong([Appendix #letter#if h.body!=[Appendix]{[: #h.body]}]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  let source-art(content, main:false, tables:true) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      if f.kind==table and not tables{f;return}
      let p=oni-parts(f)
      {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption!=none{f.caption.body}else{none}}else{p.title},note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{[]}else{p.footnotes}))<export-art>])
        if main{block(width:100%,above:6pt,below:6pt,if n==none{[An item is supplied separately.]}else if f.kind==table{[#f.supplement #n is supplied separately.]}else{[#f.supplement #n is supplied as a separate file.]})}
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
      table-body(p.body,after:if not p.above{v(6pt,weak:true);p.captions}else{[]})
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{table-body(oni-figure-layout(p))}
  })
  let separate-art(kind, legends:false, items: none)=context {
    let items=if items==none{query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)}else{items}
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      let captions={if caption!=none{block(width:100%,above:6pt,caption)};if x.translated!=none{block(x.translated)}}
      if not legends and kind==table{
        if caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
        if x.translated!=none{block(width:100%,below:4pt,x.translated)}
        table-body(x.body)
      }else if legends{
        captions
        if x.note!=none{block(x.note)}
      }else{
        table-body(align(center,x.body))
        captions
        if x.note!=none{block(x.note)}
      }
      if kind==table and x.note!=none{block(x.note)}
      x.footnotes
    }
  }
  if mode in ("figures","tables"){
    set page(numbering:none)
    set footnote.entry(separator:none)
    source-art(body())
    source-art(s("figures"))
    source-art(s("tables"))
    source-art(s("appendix"))
    separate-art(if mode=="figures"{image}else{table})
    return
  }
  if mode=="cover"{title();author-info();block(if g("article_type",d:"article")=="note"{[Discussion Note]}else{[Article]});sec("cover-letter",[Cover letter],allow:named);declarations();return}
  if mode=="response"{sec("reviewer-response",[Response to reviewers],allow:named);return}
  if mode=="supplement"{sec("supplementary",[Supplementary material]);return}
  title()
  author-info()
  if has(g("word_count")){block([Word count: #g("word_count")])}
  abs()
  if accepted and has(s("abstract")) and (has(s("body")) or has(s("figures")) or has(s("tables"))){pagebreak(weak:true)}
  body()
  s("figures")
  s("tables")
  appendix()
  bib()
  declarations()
  if mode=="complete"{sec("supplementary",[Supplementary material]);sec("cover-letter",[Cover letter],allow:named);sec("reviewer-response",[Response to reviewers],allow:named)}
  else if has(s("supplementary")){block([Online supplementary material is supplied separately.])}
}
