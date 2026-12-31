#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let titlepage=meta.at("export_part",default:"manuscript")=="title-page"
  let fontset=("Bookman Old Style",)+latin-serif
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1")
  set text(font:fontset,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:8.7pt,spacing:8.7pt,first-line-indent:(amount:6.3mm,all:true))
  set heading(numbering:(..ns)=>if ns.pos().len()<=2{numbering("1.1.",..ns.pos())})
  show heading:set text(weight:"bold",size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,sticky:true,above:18.7pt,below:10pt)
  show heading.where(level:3):set block(inset:(left:12.6mm),width:100%)
  show heading.where(level:4):set text(style:"italic")
  set footnote(numbering:n=>"*"*n)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:1.5pt,first-line-indent:0pt,justify:true)
  show table:set text(size:10pt)
  show table:set par(first-line-indent:0pt,leading:1.5pt)
  set table(align:left+top,stroke:.5pt)
  show table.cell.where(y:0):set align(center)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:1.8pt)
  show figure.caption:c=>context block(width:100%,sticky:c.position==top,above:10pt,below:10pt,align(center,{
    if c.numbering!=none and c.kind in (image,table){[*#c.supplement #c.counter.display(c.numbering).* #c.body]}else{c}
  }))
  show math.equation:set text(size:12pt)
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true):set block(above:10pt,below:10pt)
  let field(k,t,private:false)=if (named or not private) and has(s(k)){heading(numbering:none,t);s(k)}
  if au.len()>0{
    block(width:100%,below:30pt,align(center,{
      set par(justify:false,first-line-indent:0pt,leading:1.8pt)
      au.map(a=>{
        let info=(a.at("affiliation",default:""),a.at("email",default:""),a.at("orcid",default:"")).filter(has)
        [#a.name#if info.len()>0{footnote(info.join(", "))}]
      }).join([, ])
    }))
  }
  block(width:100%,below:50pt,align(center,{
    set par(justify:false,first-line-indent:0pt,leading:2.1pt)
    text(size:14pt,weight:"bold",meta.title)
  }))
  if has(s("abstract")){
    block(above:10pt,below:10pt,[*Abstract:*])
    s("abstract")
  }
  if meta.keywords_list.len()>0{
    block(above:10pt,below:10pt,[*Keywords:* #meta.keywords_list.join(", ")])
  }
  if not titlepage{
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
  }
  if named{field("funding",[Funding],private:true);field("author-contributions",[CRediT Author Contribution],private:true)}
  if titlepage and named{field("conflict-of-interest",[Declaration of Competing Interests],private:true)}
  if not titlepage{
    if named{field("conflict-of-interest",[Declaration of Competing Interests],private:true)}else{field("anonymous-conflict-of-interest",[Declaration of Competing Interests])}
    field("data-availability",[Data Availability])
    field("ai-declaration",[Use of Generative AI and AI-Assisted Technologies])
  }
  field("acknowledgements",[Acknowledgements],private:true)
  if not titlepage and has(s("bibliography")){
    heading(numbering:none,[References])
    render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:6.3mm)
  }
}
