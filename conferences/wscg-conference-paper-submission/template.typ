#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:(left:25mm,right:25mm,top:25mm,bottom:35mm),columns:2,
    numbering:if named{none}else{"1"},number-align:center+bottom)
  set columns(gutter:8mm)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:1.75pt,spacing:4pt,first-line-indent:0pt)
  set par.line(numbering:if named{none}else{n=>text(size:7pt,str(n))},
    numbering-scope:"document",number-margin:left,number-align:right,number-clearance:4pt)
  set heading(numbering:"1.1.")
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading:set block(width:100%,sticky:true,above:6pt,below:4pt)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):h=>upper(h)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:10pt,weight:"regular",style:"italic")
  set figure.caption(position:bottom,separator:[. ])
  show figure.where(kind:table):set figure.caption(position:bottom)
  show figure.caption:set text(size:10pt,weight:"regular")
  show figure.caption:set par(justify:false,first-line-indent:0pt,leading:1.75pt)
  show figure.caption:c=>block(width:100%,above:6pt,below:6pt,sticky:c.position==top,align(center,c))
  set table(align:left+top)
  show table:set par.line(numbering:none)
  show table:set text(size:10pt)
  show table:set par(justify:false,first-line-indent:0pt,leading:1.75pt)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(justify:true,leading:1.5pt,first-line-indent:0pt)
  let author-card(a)={
    set text(font:("Helvetica",)+latin-sans,size:10pt)
    set par(justify:false,first-line-indent:0pt,leading:1.75pt,spacing:1.75pt)
    align(center,{
      a.name
      if has(a.at("affiliation",default:"")){parbreak();a.affiliation}
      if has(a.at("email",default:"")){parbreak();a.email}
    })
  }
  let front()={
    block(width:100%,below:12pt,align(center,{
      set par(justify:false,first-line-indent:0pt,leading:3pt)
      text(font:("Helvetica",)+latin-sans,size:18pt,weight:"bold",hyphenate:false,meta.title)
    }))
    if au.len()>0{
      block(width:100%,below:12pt,{
        let n=calc.min(3,au.len())
        grid(columns:n,gutter:5mm,align:center+top,..au.map(author-card))
      })
    }
    if has(s("abstract")){
      show footnote:f=>h(.25em)+[(#f.body)]
      block(width:100%,above:6pt,below:4pt,align(center,text(size:12pt,weight:"bold",[ABSTRACT])))
      s("abstract")
    }
    if meta.keywords_list.len()>0{
      block(width:100%,above:6pt,below:4pt,text(size:12pt,weight:"bold",[Keywords]))
      meta.keywords_list.join(", ")
    }
  }
  let body-present=("introduction","body","conclusion","appendix","bibliography").any(k=>has(s(k)))
  // Conference's fixed permission notice, reserved at the first page's bottom left.
  let copyright-notice()=block(width:76mm,height:38mm,stroke:.5pt,inset:1.5mm,align(left+bottom,{
    set text(size:9pt)
    set par(justify:true,first-line-indent:0pt,leading:1.5pt)
    [Permission to make digital or hard copies of all or part of this work for personal or classroom use is granted without fee provided that copies are not made or distributed for profit or commercial advantage and that copies bear this notice and the full citation on the first page. To copy otherwise, or republish, to post on servers or to redistribute to lists, requires prior specific permission and/or a fee.]
  }))
  if body-present{
    context if oni-exceeds-page(front(),columns:1,share:.55){
      page(columns:1,{
        place(bottom+left,float:true,clearance:6pt,copyright-notice())
        front()
      })
    }else{
      place(top,scope:"parent",float:true,clearance:12pt,front())
      place(bottom,float:true,clearance:6pt,copyright-notice())
    }
  }else{page(columns:1,front())}
  counter(footnote).update(0)
  if has(s("introduction")){heading([Introduction]);s("introduction")}
  s("body")
  if has(s("conclusion")){heading([Conclusion]);s("conclusion")}
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1.")
    let n(i)=[#numbering("A",counter(heading).get().first())#i]
    show figure.where(kind:image):set figure(numbering:n)
    show figure.where(kind:table):set figure(numbering:n)
    set math.equation(numbering:i=>[(#n(i))])
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      h
    }
    s("appendix")
  }
  if named and (has(s("acknowledgements")) or has(s("funding"))){
    heading([Acknowledgments])
    s("acknowledgements")
    s("funding")
  }
  if has(s("bibliography")){
    heading([References])
    set par(justify:false,first-line-indent:0pt)
    render-bib(s("bibliography"),size:9pt,leading:1.5pt,entry-spacing:2pt,hanging-indent:18mm)
  }
}
