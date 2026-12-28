#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults.with(table-align:center)
  let has(x)=x not in (none,"",[],[ ])
  let m(k,default:"")={
    let x=meta.at(k,default:default)
    if x==none{default}else{x}
  }
  let s(k)=slots.at(k,default:none)
  let blind=m("is_blind",default:false)
  let identification=m("file_type",default:"manuscript")=="title-page" and not blind
  let authors=if identification{m("authors",default:())}else{()}
  set document(title:m("title"),author:authors.map(a=>a.at("name",default:"")))
  set page(paper:"a4", margin:if identification{(x:20mm,y:20mm)}else{(x:25mm,y:35mm)},
    header:none,footer:if identification{none}else{context align(right,counter(page).display("1"))},numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:1em,all:false),leading:13.7pt,spacing:13.7pt,justify:false)
  if identification {
    set par(first-line-indent:0pt,leading:2pt,spacing:5pt)
    align(center,text(size:14pt,weight:"bold",[“ISIJ International” Application Form (Title Page of Manuscripts)]))
    v(10pt)
    let unit(a)={
      let list=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
      if list.len()>0{list.join("; ")}else{a.at("affiliation",default:"")}
    }
    set table(stroke:.6pt,inset:(x:5pt,top:4pt,bottom:6pt),align:left+top)
    table(columns:(36mm,1fr),
      strong[Title of submitted manuscript],m("title"),
      strong[Manuscript type],m("article_type",default:"Regular Article")
    )
    v(10pt)
    if authors.len()>0 {
      table(columns:(10mm,1fr,39mm,1.35fr,1.1fr),
        table.header(..([No.],[Full name of every author],[ORCID iD],[Affiliation],[Address and E-Mail]).map(strong)),
        ..authors.enumerate().map(((i,a))=>(
          "A"+str(i+1),a.at("name",default:""),text(size:10pt,a.at("orcid",default:"")),unit(a),text(size:10pt,a.at("email",default:""))
        )).flatten()
      )
    }
  } else {
    set par.line(numbering:"1",number-clearance:18pt,numbering-scope:"document")
    set heading(numbering:"1.1.")
    show heading:set text(size:11pt,weight:"bold")
    show heading:set par(first-line-indent:0pt,leading:13.7pt)
    show heading:set block(above:13.7pt,below:13.7pt,sticky:true)
    show table:set par.line(numbering:none)
    show figure.caption:set par.line(numbering:none)
    show footnote.entry:set par.line(numbering:none)
    show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    set footnote.entry(clearance:6pt,gap:3pt)
    show footnote.entry:set text(size:9pt)
    set figure(gap:7pt)
    set figure.caption(separator:[  ])
    show figure.where(kind:image):set figure(supplement:[Fig.])
    show figure.caption:set text(size:11pt,weight:"regular")
    show figure.caption:set par(first-line-indent:0pt,leading:3pt,justify:false)
    show figure.caption:set align(center)
    show figure:set block(above:12pt,below:12pt)
    set math.equation(numbering:"(1)")
    let abs=s("abstract")
    let words=m("keywords_list",default:())
    let front=has(abs) or words.len()>0
    if front {
      if has(abs){block(sticky:true,strong[Synopsis:]);abs}
      if words.len()>0{block(sticky:true,strong[Keywords:]);words.join("; ")}
      if has(s("body")){pagebreak(weak:true)}
    } else if not has(s("body")) and has(m("title")) {
      m("title")
    }
    if has(s("body")){s("body")}
    if has(s("supporting-info")){heading(numbering:none,[Supporting Information]);s("supporting-info")}
    if has(m("conflict")){heading(numbering:none,[Statement for conflict of interest]);m("conflict")}
    if not blind and has(s("acknowledgements")){heading(numbering:none,[Acknowledgment(s)]);s("acknowledgements")}
    if has(s("nomenclature")){heading(numbering:none,[NOMENCLATURE]);s("nomenclature")}
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1", supplement: [Appendix])
      s("appendix")
    }
    if has(s("bibliography")){
      heading(numbering:none,[REFERENCES])
      render-bib(s("bibliography"),size:11pt,leading:13.7pt,entry-spacing:13.7pt,hanging-indent:17pt)
    }
    if has(s("graphical-abstract")){
      pagebreak(weak:true)
      heading(numbering:none,[Graphical Abstract])
      s("graphical-abstract")
    }
    {
      show figure.where(kind:table): f=>{pagebreak(weak:true);f}
      show figure.where(kind:image): f=>{pagebreak(weak:true);f}
      if has(s("tables")) {pagebreak(weak:true);s("tables")}
      if has(s("figures")) {pagebreak(weak:true);s("figures")}
    }
  }
}
