#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))

  let face=("Times New Roman",)+latin-serif
  let sans=("Arial",)+latin-sans
  let conf=g("conference_name",d:"European Conference on Information Systems (ECIS)")
  set page(paper:"a4",margin:(top:30mm,bottom:30mm,left:30mm,right:20mm),numbering:none,
    header:context if counter(page).get().first()>1{
      align(right,text(font:face,size:10pt,style:"italic",if calc.even(counter(page).get().first()) {g("track")}else{g("short_title")}))
    },
    footer:context {
      set text(font:face,size:9pt,style:"italic")
      set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
      conf
      linebreak()
      text(style:"normal",counter(page).display("1"))
    })
  set text(font:face,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:true,leading:2pt,spacing:5pt)
  set heading(numbering:"1.1.")
  show heading:set text(font:sans,size:11pt)
  show heading.where(level:1):set text(size:14pt,weight:"bold")
  show heading.where(level:2):set text(size:12pt,weight:"bold")
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(numbering:none):set text(size:14pt,weight:"regular")
  set figure(gap:6pt)
  set figure.caption(separator:[. #h(8pt)])
  show figure:set block(above:6pt,below:8pt)
  show figure.caption:set text(font:face,size:11pt)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:bottom)
  show table:set text(font:face,size:10pt)
  show table.header:set text(weight:"bold")
  set table(inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:9pt)
  align(center,block(width:100%,below:24pt,par(justify: false, first-line-indent: 0pt, text(size:16pt,weight:"bold",upper(meta.title)))))
  align(center,text(style:"italic",g("paper_type",d:"Completed Research Paper")))
  v(12pt)
  if named{
    for a in authors{
      block(width:100%,below:5pt,{
        text(size:12pt,weight:"bold",a.name)
        if has(a.at("affiliation",default:"")){parbreak();a.affiliation}
        if has(a.at("email",default:"")){parbreak();a.email}
      })
    }
  }else{
    rect(width:100%,height:59.3mm,stroke:.5pt)
  }
  if has(s("abstract")){
    heading(numbering:none)[Abstract]
    text(style:"italic",s("abstract"))
    parbreak()
  }
  if meta.keywords_list.len()>0{
    v(5pt)
    text(style:"italic",[Keywords: #meta.keywords_list.join(", ").])
    parbreak()
  }

  slots.body
  if named and has(s("acknowledgements")){heading(numbering:none)[Acknowledgments];s("acknowledgements")}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:3pt,entry-spacing:3pt)}
    else if has(s("bib_manual")){render-bib(s("bib_manual"),size:11pt,leading:3pt,entry-spacing:3pt)}
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    s("appendix")
  }
}

