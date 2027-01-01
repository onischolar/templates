#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],(),[ ])
  let safe=("acknowledgements","funding","ethics","consent","conflicts","author-contributions","data-availability","ai-declaration")
  let s(k)=slots.at(if meta.is_blind and k in safe{k+"-blind"}else{k},default:[])
  let part=g("document_part",d:"main")
  let a=if meta.is_blind{()}else{meta.authors}
  let units(x)=x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=a.map(units).flatten().dedup(key:u=>u.name)
  let marks(x)=units(x).map(u=>numbering("a",orgs.position(v=>v.name==u.name)+1)).join(",")
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let double-spaced=g("double_spacing",d:false)
  set par(leading:if double-spaced{15.6pt}else{6pt},spacing:if double-spaced{13pt}else{6pt},first-line-indent:0pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set par(first-line-indent:0pt)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:12pt,below:5pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.caption:set text(size:9pt)
  show table:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set table(stroke:(x:none,y:.45pt),inset:(x:4pt,y:4pt))
  show footnote.entry:set text(size:9pt)
  let title()=block(width:100%,sticky:true,below:8pt,text(size:16pt,weight:"bold",meta.title))
  let sec(k,t)=if has(s(k)){heading(level:1,numbering:none,outlined:false,t);s(k)}
  let bib()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(level:1,numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:5pt,entry-spacing:5pt,hanging-indent:10pt)}else{s("bib_manual")}
  }
  let author-front(full:false)={
    if a.len()>0{
      block(width:100%,below:6pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if has(x.at("note",default:"")) or has(x.at("present_address",default:"")){footnote([#x.at("note",default:"")#if has(x.at("present_address",default:"")){[ Present address: #x.present_address]} ],numbering:"1")}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(numbering("a",i+1)) #u.name])}
      if full{
        for x in a{
          let address=x.at("address",default:"")
          if has(address) and not units(x).any(v=>address in (v.name,v.at("name_en",default:""))){block(width:100%,[#x.name: #address])}
          if has(x.at("email",default:"")) or x.at("corresponding",default:false){block(width:100%,[#if x.at("corresponding",default:false){[Corresponding author: ]}#x.name#if has(x.at("email",default:"")){[, #x.email]}])}
          if has(x.at("orcid",default:"")){block(width:100%,[#x.name — ORCID: #x.orcid])}
        }
      }
    }
  }
  let title-page()={
    title()
    if not meta.is_blind{
      author-front(full:true)
      if has(g("correspondence")){block(g("correspondence"))}
      sec("contact-details",[Correspondence])
    }
  }
  let abstract-block()={
    let fields=(("Background","abstract-background"),("Purpose","abstract-purpose"),("Methods","abstract-methods"),("Results","abstract-results"),("Conclusions","abstract-conclusions"))
    if has(s("abstract")) or fields.any(v=>has(s(v.last()))){
      heading(level:1,numbering:none,outlined:false)[Abstract]
      s("abstract")
      for (label,key) in fields{if has(s(key)){block(width:100%,[#strong(label+":") #s(key)])}}
    }
  }
  let highlights()={
    let items=range(1,6).map(i=>g("highlight_"+str(i))).filter(has)
    if items.len()>0 or has(s("highlights")){
      heading(level:1,numbering:none,outlined:false)[Highlights]
      if items.len()>0{list(..items.map(v=>[ #v ]))}
      s("highlights")
    }
  }
  let declarations()={
    sec("ethics",[Ethics statement])
    sec("consent",[Consent])
    sec("conflicts",[Declaration of competing interests])
    sec("author-contributions",[CRediT author contributions])
    sec("data-availability",[Data availability])
    if has(s("acknowledgements")) or has(s("funding")){
      heading(level:1,numbering:none,outlined:false)[Acknowledgements]
      s("acknowledgements")
      if has(s("funding")){block(width:100%,[*Funding:* #s("funding")])}
    }
    sec("ai-declaration",[Declaration of AI use])
  }
  let author-art(k)={
    show figure.where(kind:image):f=>{
      let p=oni-parts(f)
      if p==none{f.body;if f.caption!=none{f.caption.body}}
      else{p.body;if p.title!=none{block(p.title)};if p.translated!=none{block(p.translated)};if p.note!=none{block(p.note)};p.footnotes}
    }
    s(k)
  }
  let biographies()=if not meta.is_blind and (has(s("author-biographies")) or has(s("author-photos"))){
    heading(level:1,numbering:none,outlined:false)[Author biographies]
    s("author-biographies");author-art("author-photos")
  }
  let graph-abstract()=if has(s("graphical-abstract")){
    heading(level:1,numbering:none,outlined:false)[Graphical abstract]
    author-art("graphical-abstract")
  }
  let capture-figure(f)=context {
    let p=oni-parts(f)
    if p==none{p=(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}
    if p!=none {
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
    }
  }
  let source-art(content) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): capture-figure
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])
    show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
    show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
    pdf.artifact(content)
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body,after:[])=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=numbering("a",counter("export-table-note").get().first())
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
      table-body(p.body,after:if not p.above{block(width:100%,above:6pt,p.captions)}else{[]})
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{
      p.body
      if p.number!=none or p.title!=none{
        block(width:100%,above:6pt,text(size:9pt,[#if p.number!=none{p.number}#if p.number!=none and p.title!=none{[ ]}#if p.title!=none{p.title}]))
      }
      if p.translated!=none{block(width:100%,p.translated)}
      if p.note!=none{block(width:100%,above:4pt,p.note)}
      p.footnotes
    }
  })
  let separate-art(kind, legends:false, main-captions:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
    if main-captions and (items.len()>0 or has(s("figure-legends"))){heading(numbering:none)[Figure captions]}
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#strong([#x.supplement #x.n]) #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
            if not legends{if kind==table{table-body(x.body,after:if caption!=none{block(width:100%,above:6pt,caption)}else{[]})}else{align(center,x.body)}}
      if kind!=table and caption!=none{block(width:100%,above:6pt,caption)}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      x.footnotes
    }
    if main-captions{s("figure-legends")}
  }
  let render-appendix()=if has(s("appendix")){
    let ap=s("appendix")
    let pieces=if ap.has("children"){ap.children}else{(ap,)}
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{starts.at(i)}
      let stop=starts.at(i+1,default:pieces.len())
      counter(heading).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{[Appendix #letter.]}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if starts.len()==0{heading(level:1,numbering:none)[Appendix #letter]}
        pieces.slice(start,stop).join()
      }
    }
  }
  if part=="title-page"{title-page();return}
  if part=="highlights"{title();highlights();return}
  if part=="graphical-abstract"{title();graph-abstract();return}
  if part=="biographies"{title();biographies();return}
  if part=="declarations"{title();declarations();return}
  if part in ("figures","captions","tables"){
    set page(numbering:none);set footnote.entry(separator:none)
    source-art(s("body"));source-art(s("figures"));source-art(s("tables"));source-art(render-appendix())
    if part=="figures"{
      context for (i,x) in query(<export-art>).map(m=>m.value).filter(x=>x.kind==image).enumerate(){if i>0{pagebreak(weak:true)};align(center,x.body)}
    }else{separate-art(if part=="tables"{table}else{image},legends:part=="captions");if part=="captions"{sec("figure-legends",[Additional figure captions])}}
    return
  }
  if part=="supplement"{title();sec("supplement",[Supplementary material]);if has(s("supplement")){bib()};return}
  if part=="complete"{title-page();pagebreak(weak:true);counter(footnote).update(0);title()}
  else{title-page()}
  abstract-block()
  if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
  s("body");s("figures");s("tables");render-appendix()
  declarations();bib();sec("figure-legends",[Additional figure captions])
  if part=="complete"{
    if has(s("highlights")) or range(1,6).any(i=>has(g("highlight_"+str(i)))){pagebreak(weak:true);highlights()}
    if has(s("graphical-abstract")){pagebreak(weak:true);graph-abstract()}
    if not meta.is_blind and (has(s("author-biographies")) or has(s("author-photos"))){pagebreak(weak:true);biographies()}
    if has(s("supplement")){pagebreak(weak:true);sec("supplement",[Supplementary material])}
  }else{
    if has(s("highlights")) or range(1,6).any(i=>has(g("highlight_"+str(i)))){block([Highlights are supplied separately.])}
    if has(s("graphical-abstract")){block([Graphical abstract is supplied separately.])}
    if not meta.is_blind and (has(s("author-biographies")) or has(s("author-photos"))){block([Author biographies and photographs are supplied separately.])}
    if has(s("supplement")){block([Supplementary material is supplied separately.])}
  }
}
