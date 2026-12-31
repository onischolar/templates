#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let has(v)=v not in (none,"",[],[ ],())
  let s(k)=slots.at(k,default:none)
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let numbered=meta.at("line_numbers",default:"on")=="on"
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:2.5cm,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,lang:"en",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  set par.line(numbering:"1",numbering-scope:"document",number-margin:left,number-clearance:5pt) if numbered
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:10pt,below:8.7pt,sticky:true)
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading:h=>upper(h)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:6pt)
  show figure.caption:set block(width:100%,sticky:true)
  set table(align:left+top,inset:4pt)
  show table:set par.line(numbering:none)
  show table.cell:set text(size:12pt)
  show table.cell:set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:2pt,first-line-indent:0pt)
  show footnote.entry:set par.line(numbering:none)
  let section(key,label)=if has(s(key)){heading(numbering:none,label);s(key)}
  block(width:100%,align(center,strong(meta.title)))
  if named{
    for a in authors{
      block(width:100%,align(center)[
        #strong(a.name)
        #if a.affiliation_list.len()>0{linebreak();a.affiliation_list.map(u=>u.name).filter(has).join("; ")}
        #if has(a.at("orcid",default:"")){linebreak();[ORCID: #a.orcid]}
        #if has(a.at("email",default:"")){linebreak();a.email}
      ])
    }
  }
  if has(meta.at("short_title",default:"")){
    block(width:100%)[#strong[Running title:] #meta.at("short_title")]
  }
  section("abstract",[Abstract])
  if meta.keywords_list.len()>0{
    block(width:100%)[#strong[KEYWORDS:] #meta.keywords_list.join("; ")]
  }
  s("body")
  if has(s("tables")){s("tables")}
  if has(s("figures")){s("figures")}
  if has(s("appendix")){
    counter(heading).update(0)
    {
      set heading(numbering:"A.1",supplement:[Appendix])
      s("appendix")
    }
  }
  section("ethics",[Ethics approval])
  if has(s("body")) or has(s("bibliography")) or has(s("data-availability")) or has(s("anonymous-data-availability")){
    heading(numbering:none)[Data availability]
    let data=if named{s("data-availability")}else{s("anonymous-data-availability")}
    if has(data){data}else{[No data availability statement provided.]}
  }
  if named{
    section("acknowledgements",[Acknowledgments])
    section("funding",[Funding])
    section("author-contributions",[Author contributions])
    section("competing-interests",[Competing interests])
  }else{section("anonymous-competing-interests",[Competing interests])}
  section("ai-use",[Use of artificial intelligence])
  if has(s("bibliography")){
    heading(numbering:none)[References]
    render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt)
  }
}
