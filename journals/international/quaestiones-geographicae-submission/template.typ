#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let mode=meta.at("export_part",default:"manuscript")
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(justify:false,leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(justify:false)
  show heading:set block(width:100%,sticky:true,above:20.7pt,below:8.7pt)
  show heading.where(level:2):set text(size:12pt,style:"italic")
  show heading.where(level:3):set text(size:12pt,style:"italic",weight:"regular")
  show heading.where(level:4):set text(size:12pt,style:"italic",weight:"regular")
  show table:set par(first-line-indent:0pt,leading:8.7pt)
  set table(align:left+top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(justify:false,leading:8.7pt)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,above:6pt,below:6pt,align(left,c))
  let title()=block(width:100%,below:12pt,align(left,{
    set par(justify:false)
    strong(meta.title)
  }))
  let byline()=if au.len()>0{
    let aff=au.map(a=>a.at("affiliation",default:"")).filter(has).dedup()
    block(width:100%,below:8.7pt,au.map(a=>{
      let f=a.at("affiliation",default:"")
      [#a.name#if has(f){super(str(aff.position(x=>x==f)+1))}#if a.at("corresponding",default:false){super([\*])}]
    }).join(", "))
    for (i,f) in aff.enumerate(){[#super(str(i+1)) #f];parbreak()}
    for a in au{
      if has(a.at("email",default:"")) or has(a.at("orcid",default:"")){
        [#a.name#if a.at("corresponding",default:false){[ (corresponding author)]}: #if has(a.at("email",default:"")){a.email}#if has(a.at("orcid",default:"")){[ ORCID: #a.orcid]}]
        parbreak()
      }
    }
  }
  if mode=="author-statement"{
    title()
    if named and has(s("author-contributions")){
      heading(numbering:none,[Author contributions])
      s("author-contributions")
    }
  }else{
    title()
    byline()
    if mode=="manuscript"{
      if has(s("abstract")){heading([Abstract]);s("abstract")}
      if meta.keywords_list.len()>0{parbreak();[*Keywords:* #meta.keywords_list.join(", ")]}
      if has(s("introduction")){heading([Introduction]);s("introduction")}
      s("body")
      if has(s("conclusion")){heading([Conclusions]);s("conclusion")}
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
        heading([Acknowledgments])
        s("acknowledgements")
        s("funding")
      }
      if named and has(s("author-contributions")){heading([Author contributions]);s("author-contributions")}
      if has(s("bibliography")){
        heading([References])
        render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:6mm)
      }
    }
  }
}
