#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],(),[ ])
  let s(k)=slots.at(if meta.is_blind and k in ("data-availability","ai-declaration","funding","conflicts"){k+"-blind"}else{k},default:[])
  let part=g("document_part",d:"initial")
  let a=if meta.is_blind{()}else{meta.authors}
  let units(x)=x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=a.map(units).flatten().dedup(key:u=>u.name)
  let marks(x)=units(x).map(u=>str(orgs.position(v=>v.name==u.name)+1)).join(",")
  set document(title:meta.title,author:a.map(v=>v.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:24pt,all:true),justify:false)
  set heading(numbering:"1.1")
  show heading:set par(first-line-indent:0pt)
  show heading:set text(weight:"bold",size:12pt)
  show heading:set block(sticky:true,above:16pt,below:8pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.caption:set text(size:10pt)
  show table:set text(size:7.5pt,top-edge:1em,bottom-edge:0pt)
  show table.cell:set par(first-line-indent:0pt,leading:7.5pt * .15,spacing:7.5pt * .15)
  set table(stroke:(x:none,y:.45pt),inset:(x:4pt,y:2pt))
  show footnote.entry:set text(size:10pt)
  let title()=block(width:100%,sticky:true,below:10pt,text(size:16pt,weight:"bold",meta.title))
  let sec(k,t)=if has(s(k)){heading(level:1,numbering:none,outlined:false,t);s(k)}
  let bib()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(level:1,numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:12pt)}else{s("bib_manual")}
  }
  let author-front()={
    title()
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if has(x.at("note",default:"")) or has(x.at("present_address",default:"")){footnote([#x.at("note",default:"")#if has(x.at("present_address",default:"")){[ Present address: #x.present_address]}])}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u.name])}
      for x in a{
        let address=x.at("address",default:"")
        if has(address) and not units(x).any(u=>address in (u.name,u.at("name_en",default:""))){block(width:100%,[#x.name: #address])}
        if has(x.at("email",default:"")) or x.at("corresponding",default:false){block(width:100%,[#if x.at("corresponding",default:false){[Corresponding author: ]}#x.name#if has(x.at("email",default:"")){[, #x.email]}])}
      }
    }
    if has(g("running_title")){block(width:100%,[#strong[Running title:] #g("running_title")])}
    if not meta.is_blind{sec("contact-details",[Correspondence])}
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
  let table-body(body)=context {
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
  let separate-art(kind, legends:false, main-captions:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
    if main-captions and (items.len()>0 or has(s("figure-legends"))){heading(numbering:none)[Figure captions]}
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#strong([#x.supplement #x.n]) #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none{block(width:100%,above:6pt,caption)}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      x.footnotes
    }
    if main-captions{s("figure-legends")}
  }
  let capture-content()={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):capture-figure
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])
    s("body");s("figures");s("tables")
    if has(s("appendix")){heading(level:1,numbering:none)[Appendix];s("appendix")}
  }
  let inline-content()={
    s("body");s("figures");s("tables")
    if has(s("appendix")){heading(level:1,numbering:none)[Appendix];s("appendix")}
  }
  let biographies(photos:true)=if not meta.is_blind{sec("author-biographies",[Author biographies]);if photos{show figure.where(kind:image):set figure(numbering:none);sec("author-photos",[Author photos])}}
  let graphical()={
    show figure.where(kind:image):set figure(numbering:none)
    sec("graphical-abstract",[Graphical abstract]);sec("graphical-abstract-text",[Graphical abstract text])
  }
  if part=="title-page"{author-front();return}
  if part in ("figures","tables"){
    set page(numbering:none)
    set footnote.entry(separator:none)
    source-art(s("body"));source-art(s("figures"));source-art(s("tables"));source-art(s("appendix"))
    separate-art(if part=="figures"{image}else{table})
    if part=="figures"{sec("figure-legends",[Figure legends])}
    return
  }
  if part=="graphical-abstract"{graphical();return}
  if part=="biographies"{biographies();return}
  if part=="supplement"{title();sec("supplement",[Supplementary material]);if has(s("supplement")){bib()};return}
  if part in ("initial","revised","complete"){
    author-front()
    sec("abstract",[Abstract])
    if meta.keywords_list.len()>0{block(width:100%,[#strong[Key words:] #meta.keywords_list.join("; ")])}
    if part=="revised"{capture-content()}else{inline-content()}
    if not meta.is_blind{sec("acknowledgements",[Acknowledgments])}
    sec("funding",[Funding]);sec("conflicts",[Competing interests]);sec("data-availability",[Data accessibility]);sec("ai-declaration",[Declaration of AI use])
    bib()
    if part=="revised"{separate-art(image,legends:true,main-captions:true);separate-art(table,legends:true)}else{sec("figure-legends",[Figure legends])}
    biographies(photos:part!="revised")
    if part=="complete"{
      if has(s("graphical-abstract")) or has(s("graphical-abstract-text")){pagebreak(weak:true);graphical()}
      if has(s("supplement")){pagebreak(weak:true);sec("supplement",[Supplementary material])}
    }
  }
}
