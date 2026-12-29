#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1")
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:1.8pt,spacing:1.8pt,first-line-indent:(amount:12.5mm,all:true))
  set heading(numbering:"1.1.")
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading:set block(width:100%,sticky:true,above:12pt,below:6pt)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(size:12pt,style:"italic")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:11pt,weight:"regular",style:"italic")
  show table:set text(size:12pt)
  show table:set par(justify:false,first-line-indent:0pt)
  set table(align:left+top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(justify:false,first-line-indent:0pt)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,above:6pt,below:6pt,align(left,c))
  show footnote.entry:set text(size:10pt)
  block(width:100%,below:12pt,align(center,{
    set par(justify:false,first-line-indent:0pt,leading:2.4pt)
    text(size:14pt,weight:"bold",hyphenate:false,meta.title)
  }))
  if au.len()>0{
    block(width:100%,below:12pt,align(left,{
      set par(justify:false,first-line-indent:0pt,leading:1.8pt)
      let academic-titles=meta.at("author_titles",default:"").split(regex("\\s*;\\s*"))
      for (i,a) in au.enumerate(){
        strong(a.name)
        let degree=a.at("degree",default:academic-titles.at(i,default:""))
        if has(degree){[, #degree]}
        if a.at("corresponding",default:false){[ (Corresponding author)]}
        parbreak()
        if has(a.at("affiliation",default:"")){emph(a.affiliation);parbreak()}
        if has(a.at("email",default:"")){a.email;parbreak()}
        if has(a.at("orcid",default:"")){[ORCID: #a.orcid];parbreak()}
      }
    }))
  }
  if has(s("abstract")){
    block(width:100%,above:6pt,below:6pt,{
      set par(first-line-indent:0pt)
      [#strong([ABSTRACT.]) #s("abstract")]
    })
  }
  if meta.keywords_list.len()>0{
    block(width:100%,above:6pt,below:6pt,{
      set par(first-line-indent:0pt,justify:false)
      [#strong([Keywords:]) #meta.keywords_list.join(", ")]
    })
  }
  if has(meta.at("jel_codes",default:"")){
    block(width:100%,below:6pt,{
      set par(first-line-indent:0pt,justify:false)
      [#strong([JEL Classification:]) #meta.jel_codes]
    })
  }
  if has(s("introduction")){heading(numbering:none,[Introduction]);s("introduction")}
  s("body")
  if has(s("conclusion")){heading(numbering:none,[Conclusions]);s("conclusion")}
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
    heading(numbering:none,[Acknowledgments])
    s("acknowledgements")
    s("funding")
  }
  if has(s("bibliography")){
    heading(numbering:none,[References])
    render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:1.8pt,hanging-indent:10mm)
  }
}
