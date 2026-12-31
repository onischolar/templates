#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let has(x)=x not in (none,"",[],(),[ ])
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(if meta.is_blind and k in ("ai-declaration","conflict-of-interest"){k+"-blind"}else{k},default:[])
  let a=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:.85em,bottom-edge:-.15em)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading:set block(above:15.6pt,below:8pt,sticky:true)
  set figure(numbering:"1",gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  set table(align:left+top,stroke:(x:none,y:.5pt),inset:(x:4pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set math.equation(numbering:"(1)")
  let head(t)=heading(numbering:none,outlined:false,t)
  let sec(k,l)={if has(s(k)){head(l);s(k)}}
  let units(x)=x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let title()=block(width:100%,text(size:14pt,weight:"bold",meta.title))
  let ident()=if a.len()>0{
    for (i,x) in a.enumerate(){
      let degree=g("author_degrees").split(regex("; *")).at(i,default:"")
      let position=g("author_positions").split(regex("; *")).at(i,default:"")
      block(width:100%,[#x.name#if has(degree){[, #degree]}])
      if has(position){block(width:100%,position)}
      for u in units(x){block(width:100%,u.name)}
      if has(x.at("present_address",default:"")){block(width:100%,[Present address: #x.present_address])}
      if has(x.at("orcid",default:"")){block(width:100%,[ORCID: #x.orcid])}
      if has(x.at("note",default:"")){block(width:100%,x.note)}
    }
    for x in a{
      if x.at("corresponding",default:false) or has(x.at("email",default:"")){
        block(width:100%,[#if x.at("corresponding",default:false){[Correspondence: ]}#x.name#if has(x.at("address",default:"")){[, #x.address]}#if has(x.at("email",default:"")){[, #x.email]}])
      }
    }
    if has(s("contact-details")){s("contact-details")}
    sec("funding",[Grant acknowledgment]);sec("disclaimer",[Disclaimer])
    sec("conflict-of-interest",[Financial and other disclosures])
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    head([References]);if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:18pt)}else{s("bib_manual")}
  }
  // Collect original numbered figures and raw tables only in the separate export.
  let source-art(content) = {

    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
      }
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])
    show selector(text).or(heading,ref,math.equation,list,enum,parbreak,raw,quote,line,rect,pagebreak):none
    set heading(bookmarked:false,outlined:false)
    show image:none
    show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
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
      let caption=if x.n!=none or x.title!=none{[#if kind==image{[Figure]}else{[Table]} #x.n. #if x.title!=none{x.title}]}
      if not legends and i>0 and kind==image{pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none{block(width:100%,above:6pt,caption)}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if not legends{x.footnotes}
    }
  }
  let render-appendix() = {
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
            show heading.where(level:1): h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            show figure.where(kind:table): set figure(numbering:n=>numbering("A.1",i+1,n))
            show figure.where(kind:image): set figure(numbering:n=>numbering("A.1",i+1,n))
            set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(start,stop).join()
          }
        }
      }
  }
  let part=g("document_part",d:"main")
  let place-art()={
    show selector(figure.where(kind:table)).or(figure.where(kind:image)):f=>context{
      if part=="complete" and f.kind==image{f}else{
        let p=oni-parts(f)
        if p!=none{
          let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
          pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
          if f.kind==image{block(width:100%,[Figure #n is supplied separately.])}
        }
      }
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])
    show footnote:f=>[ (#f.body)]
    s("body");s("figures");s("tables")
    if not meta.is_blind{sec("acknowledgements",[Acknowledgments])}
    sec("ai-declaration",[Use of Artificial Intelligence])
    if meta.is_blind{sec("conflict-of-interest",[Financial and other disclosures])}
    render-appendix()
  }
  if part in ("figures","tables","legends"){
    set footnote.entry(separator:none)
    show footnote.entry: none
    source-art({s("body");s("figures");s("tables");render-appendix()})
    if part=="legends"{sec("figure-legends",[Figure legends])}
    separate-art(if part=="tables"{table}else{image},legends:part=="legends")
    return
  }
  set footnote.entry(separator:none)
  show footnote.entry: none
  title()
  block(g("article_type",d:"Regular Article"))
  if not meta.is_blind{
    ident()
    if part!="title" and (has(s("body")) or has(s("abstract"))){pagebreak(weak:true)}
  }
  if part=="title"{return}
  if has(s("abstract")){head([Abstract]);s("abstract")}
  if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join("; ")])}
  place-art();refs()
  sec("figure-legends",[Figure legends])
  if part!="complete"{context if query(<export-art>).any(m=>m.value.kind==image){head([Figure legends]);separate-art(image,legends:true)}}
  context if query(<export-art>).any(m=>m.value.kind==table){head([Tables]);separate-art(table)}
}
