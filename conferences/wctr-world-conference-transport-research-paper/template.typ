#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=authors.map(units).flatten().dedup(key:u=>u.name)
  set document(title:meta.title,author:authors.map(a=>a.name))

  let face=("Times New Roman",)+latin-serif
  set page(paper:"a4",margin:(top:17.5mm,bottom:17.5mm,left:9mm,right:9mm),numbering:none,
    footer:context align(right,text(font:face,size:10pt,counter(page).display("1"))))
  set text(font:face,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:true,leading:2pt,spacing:5pt)
  set heading(numbering:"1.1")
  show heading:set text(size:10pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading:set block(above:12pt,below:5pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  set figure(gap:4pt)
  set figure.caption(separator:[. ])
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(inset:4pt)
  show table:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:9pt)
  {
    set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:5pt)
    block(width:100%,align(center,text(size:12pt,weight:"bold",g("conference_name",d:"World Conference on Transport Research"))))
    v(12pt)
    block(width:100%,align(center,text(size:16pt,weight:"bold",meta.title)))
    if authors.len()>0{
      v(12pt)
      for a in authors{
        block(width:100%,below:5pt,{
          text(weight:"bold",size:11pt,a.name)
          if has(a.at("affiliation",default:"")){parbreak();a.affiliation}
          if has(a.at("email",default:"")){parbreak();a.email}
        })
      }
    }
    if has(s("highlights")){
      heading(numbering:none)[Highlights]
      s("highlights")
    }
    if has(s("abstract")){
      heading(numbering:none)[Abstract]
      s("abstract")
    }
    if meta.keywords_list.len()>0{
      v(5pt)
      [*Keywords:* #meta.keywords_list.join(", ")]
      parbreak()
    }
  }
  if has(s("body")){pagebreak(weak:true);slots.body}
  if named and has(s("acknowledgements")){heading(numbering:none)[Acknowledgements];s("acknowledgements")}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:2pt,entry-spacing:4pt)}
    else if has(s("bib_manual")){render-bib(s("bib_manual"),size:10pt,leading:2pt,entry-spacing:4pt)}
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    s("appendix")
  }
}

