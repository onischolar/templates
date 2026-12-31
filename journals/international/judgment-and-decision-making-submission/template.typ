#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let has(x)=x not in (none,"",[],(),[ ])
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(if meta.is_blind and k in ("acknowledgements","funding","ethics","data-availability","conflicts","ai-declaration","author-contributions"){k+"-blind"}else{k},default:[])
  let a=if meta.is_blind{()}else{meta.authors}
  let part=g("document_part",d:"main")
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",hyphenate:false,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false,leading:15.6pt)
  show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(weight:"regular")
  show heading.where(level:3):set text(style:"italic")
  set figure(numbering:"1",gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set table(align:left+top,stroke:none,inset:(x:5pt,y:7.15pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)",number-align:right)
  let head(t)=heading(numbering:none,t)
  let sec(k,l)=if has(s(k)){head(l);s(k)}
  let nameblock()=if a.len()>0{
    for x in a{
      block(width:100%,[#x.name#if has(x.at("present_address",default:"")){footnote([Present address: #x.present_address])}])
      let u=x.at("affiliation_list",default:()).map(y=>y.name).filter(has)
      if u.len()>0{block(u.join("; "))}
      for (label,v) in (("Address",x.at("address",default:"")),("Telephone",x.at("phone",default:"")),("Email",x.at("email",default:"")),("ORCID",x.at("orcid",default:""))){
        if has(v){block([#label: #v])}
      }
      if x.at("corresponding",default:false){block([Corresponding author])}
    }
    s("contact-details")
  }
  let title()=if has(meta.title){block(width:100%,sticky:true,strong(meta.title))}
  let keyline()=if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join("; ")])}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true);head([References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let abstract()={sec("abstract",[Abstract])}
  let titlepage()={title();nameblock()}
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
          let mark=numbering("a",counter("export-table-note").get().first())
          [#super(mark+")")#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark+")") #m.value.body])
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
  let separate-art(kind, legends:false, only-art:false)=context {
    let all=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
    let index=calc.max(0,int(calc.floor(g("display_index",d:0))))
    let items=if index==0 or legends{all}else{all.slice(calc.min(index - 1,all.len()),calc.min(index,all.len()))}
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#if kind==image{[Figure]}else{[Table]} #x.n. #if x.title!=none{x.title}]}
      if i>0 and not legends{pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none and not only-art{block(width:100%,above:if legends{15.6pt}else{6pt},caption)}
      if x.translated!=none and not only-art{block(above:if legends{15.6pt}else{6pt},x.translated)}
      if x.note!=none and not only-art{block(above:if legends{15.6pt}else{6pt},x.note)}
      if not legends and not only-art{x.footnotes}
    }
  }
  let render-appendix() = if has(s("appendix")) {
    head([Appendix]);s("appendix")
  }
  if part=="figures" {
    set footnote.entry(separator:none)
    show footnote.entry:none
    source-art({s("body");s("figures");s("tables");render-appendix();s("supplementary")})
    separate-art(image,only-art:true)
    return
  }
  titlepage()
  if has(s("abstract")){abstract()};keyline()
  if has(s("body")){
    pagebreak(weak:true);title();if a.len()>0{block(a.map(x=>x.name).join(", "))}
  }
  s("body");s("tables");s("figures");render-appendix()
  sec("ethics",[Ethics statement]);sec("author-contributions",[Author contributions])
  if has(s("acknowledgements")) or has(s("ai-declaration")){
    head([Acknowledgements]);s("acknowledgements");if has(s("ai-declaration")){parbreak();s("ai-declaration")}
  }
  let writing=has(s("body")) or has(s("abstract"))
  for (k,label) in (("conflicts",[Competing interests]),("data-availability",[Data availability statement]),("funding",[Financial support])){
    if writing or has(s(k)){head(label);s(k)}
  }
  sec("supplementary",[Supplementary materials])
  refs()
}
