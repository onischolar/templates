#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let normalfont=("Palatino Linotype",)+latin-serif
  let titlefont=("Segoe UI Black",)+latin-sans
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:(inside:20mm,outside:15mm,top:15mm,bottom:15mm),numbering:"1",columns:2,footer:context align(if calc.odd(counter(page).get().first()){right}else{left},counter(page).display()))
  set columns(gutter:5mm)
  set text(font:normalfont,size:10pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:1pt,spacing:1pt,first-line-indent:5mm)
  set heading(numbering:"1.1")
  show heading:set text(size:10pt,weight:"regular")
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading:set block(width:100%,sticky:true,above:18pt,below:9pt)
  show heading.where(level:1):h=>upper(h)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic")
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:1pt)
  set table(align:left+top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(justify:false,first-line-indent:0pt,leading:1pt)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,above:6pt,below:6pt,align(left,c))
  set math.equation(numbering:"(1)")
  show math.equation:set text(size:10pt)
  let front()=block(width:100%,{
    set par(justify:false,first-line-indent:0pt,leading:2pt)
    block(width:100%,below:12pt,text(font:titlefont,size:18pt,weight:"bold",meta.title))
    if au.len()>0{
      block(width:100%,below:9pt,{
        set text(size:12pt)
        au.map(a=>a.name).join(", ")
        let aff=au.map(a=>a.at("affiliation",default:"")).filter(has).dedup()
        if aff.len()>0{
          parbreak()
          set text(size:10pt,style:"italic")
          for f in aff{f;parbreak()}
        }
        for a in au{
          if has(a.at("email",default:"")){text(size:10pt,[#a.name: #a.email]);parbreak()}
        }
      })
    }
    if has(s("abstract")){
      show footnote:f=>h(0.25em)+[(#f.body)]
      set text(size:10pt)
      set par(justify:true,leading:1pt,first-line-indent:0pt)
      [ABSTRACT: #s("abstract")]
    }
    if meta.keywords_list.len()>0{
      parbreak()
      [Keywords: #meta.keywords_list.join("; ")]
    }
  })
  let content-present=has(s("body")) or has(s("introduction")) or has(s("conclusion")) or has(s("appendix")) or has(s("bibliography")) or (named and (has(s("funding")) or has(s("acknowledgements"))))
  if not content-present{page(columns:1,front())}else{
    context if oni-exceeds-page(front(),columns:1,share:.55){page(columns:1,front())}
    else{place(top,scope:"parent",float:true,clearance:18pt,front())}
  }
  counter(footnote).update(0)
  if has(s("introduction")){heading([Introduction]);s("introduction")}
  s("body")
  if has(s("conclusion")){heading([Conclusion]);s("conclusion")}
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..ns)=>[Appendix #numbering("A.1",..ns.pos())])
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
    heading(numbering:none,[Acknowledgements])
    s("acknowledgements")
    s("funding")
  }
  if has(s("bibliography")){
    heading(numbering:none,[References])
    render-bib(s("bibliography"),size:9pt,leading:1pt,entry-spacing:1pt,hanging-indent:5mm)
  }
}
